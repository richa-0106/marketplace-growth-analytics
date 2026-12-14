import sqlite3
import time
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import statsmodels.formula.api as smf

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "outputs"
OUT.mkdir(exist_ok=True)
con = sqlite3.connect(ROOT / "olist.db")
t0 = time.time()


def log(msg):
    print(f"[{time.time() - t0:5.1f}s] {msg}", flush=True)


# ---------------------------------------------------------------
# 0. Load data (category is computed once per order, not once per row lookup)
# ---------------------------------------------------------------
query = """
WITH item_totals AS (
    SELECT order_id,
           SUM(price) AS price_sum,
           SUM(freight_value) AS freight_sum,
           COUNT(*) AS n_items
    FROM order_items
    GROUP BY order_id
),
first_item_category AS (
    SELECT oi.order_id,
           COALESCE(t.product_category_name_english, pr.product_category_name) AS category
    FROM order_items oi
    JOIN products pr ON pr.product_id = oi.product_id
    LEFT JOIN product_category_name_translation t
           ON t.product_category_name = pr.product_category_name
    WHERE oi.order_item_id = 1
)
SELECT d.order_id,
       d.days_vs_estimate,
       d.is_late,
       substr(d.order_purchase_timestamp, 1, 7) AS month,
       r.review_score,
       c.customer_state,
       p.price_sum,
       p.freight_sum,
       p.n_items,
       fc.category
FROM v_delivered d
JOIN v_order_review r ON r.order_id = d.order_id
JOIN customers c ON c.customer_id = d.customer_id
JOIN item_totals p ON p.order_id = d.order_id
LEFT JOIN first_item_category fc ON fc.order_id = d.order_id
"""
log("Loading data from SQLite...")
df = pd.read_sql(query, con)
con.close()
df["category"] = df["category"].fillna("unknown")
log(f"Orders in analysis: {len(df)}")

df["late_bucket"] = pd.cut(
    df["days_vs_estimate"],
    bins=[-np.inf, 0, 3, 7, np.inf],
    labels=["on_time", "late_0_3", "late_3_7", "late_7_plus"],
)
print("\nOrders per delivery bucket:")
print(df["late_bucket"].value_counts().reindex(
    ["on_time", "late_0_3", "late_3_7", "late_7_plus"]).to_string())

# ---------------------------------------------------------------
# 1. Bootstrap confidence interval: late vs on-time average score
# ---------------------------------------------------------------
log("Running bootstrap (2000 resamples)...")
rng = np.random.default_rng(42)
on = df.loc[df["is_late"] == 0, "review_score"].to_numpy()
late = df.loc[df["is_late"] == 1, "review_score"].to_numpy()
diffs = np.empty(2000)
for i in range(2000):
    diffs[i] = rng.choice(late, late.size).mean() - rng.choice(on, on.size).mean()
lo, hi = np.percentile(diffs, [2.5, 97.5])
print(f"\nMean score on time: {on.mean():.3f} | late: {late.mean():.3f}")
print(f"Difference (late - on time): {late.mean() - on.mean():.3f}"
      f"  95% bootstrap CI [{lo:.3f}, {hi:.3f}]")

# ---------------------------------------------------------------
# 2. Regression with controls
# ---------------------------------------------------------------
log("Fitting regression with controls (this can take a minute)...")
formula = (
    "review_score ~ C(late_bucket, Treatment(reference='on_time'))"
    " + price_sum + freight_sum + n_items + C(customer_state) + C(category)"
)
res = smf.ols(formula, data=df).fit(cov_type="HC1")
ci = res.conf_int()
rows = [k for k in res.params.index if "late_bucket" in k]
table = pd.DataFrame({
    "coef": res.params[rows],
    "ci_low": ci.loc[rows, 0],
    "ci_high": ci.loc[rows, 1],
    "p_value": res.pvalues[rows],
})
table.index = [r.split("T.")[-1].rstrip("]") for r in table.index]
print("\nRegression: effect on review score vs on-time delivery, controlling for")
print("destination state, product category, price, freight and number of items:")
print(table.round(3).to_string())
print(f"Observations used: {int(res.nobs)}   R-squared: {res.rsquared:.3f}")
table.round(4).to_csv(OUT / "regression_late_effect.csv")
log("Regression done.")

# ---------------------------------------------------------------
# 3. Chart: average review score by delivery outcome
# ---------------------------------------------------------------
g = df.groupby("late_bucket", observed=True)["review_score"].mean()
fig, ax = plt.subplots(figsize=(7, 4))
ax.bar(g.index.astype(str), g.values)
ax.set_ylim(0, 5)
ax.set_ylabel("Average review score")
ax.set_title("Review score by delivery outcome")
for i, v in enumerate(g.values):
    ax.text(i, v + 0.06, f"{v:.2f}", ha="center")
fig.tight_layout()
fig.savefig(OUT / "review_by_delay.png", dpi=150)
plt.close(fig)

# ---------------------------------------------------------------
# 4. Chart: late share and average score by month
# ---------------------------------------------------------------
m = df.groupby("month").agg(
    orders=("order_id", "count"),
    late_pct=("is_late", lambda s: 100 * s.mean()),
    avg_score=("review_score", "mean"),
)
m = m[m["orders"] >= 100]
print(f"\nCorrelation across months (late % vs average score): "
      f"{m['late_pct'].corr(m['avg_score']):.2f}")
fig, ax1 = plt.subplots(figsize=(10, 4))
ax1.plot(m.index, m["late_pct"], marker="o")
ax1.set_ylabel("Late deliveries (%)")
ax1.tick_params(axis="x", rotation=60)
ax2 = ax1.twinx()
ax2.plot(m.index, m["avg_score"], marker="s", color="tab:red")
ax2.set_ylabel("Average review score (red)")
ax1.set_title("Late deliveries and review score by purchase month")
fig.tight_layout()
fig.savefig(OUT / "late_vs_score_by_month.png", dpi=150)
plt.close(fig)

log("Saved charts and regression table to outputs/")