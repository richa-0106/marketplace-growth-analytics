# Marketplace Growth Analytics: Funnel, Cohorts & Experiment Design
SQL and Python analysis of 100K marketplace orders: where customers drop off,
whether they return, and what to test next.

## Questions
1. Where do orders drop off between purchase, delivery and review?
2. How are late deliveries linked to review scores?
3. Do customers come back after their first order?
4. Which customer segments matter most?
5. What should we test next, and how?

## Key finding so far
Missing the promised delivery date is associated with much lower review scores.
Compared with on-time orders (4.29 stars on average):

| Delivery outcome | Orders | Avg score | 1-2 star reviews |
|---|---|---|---|
| On time or early | 89,443 | 4.29 | 9.3% |
| 1 to 3 days late | 1,852 | 3.29 | 32.1% |
| 4 to 7 days late | 1,748 | 2.10 | 67.6% |
| 8 or more days late | 2,781 | 1.70 | 79.3% |

The overall gap is -2.02 stars (95% bootstrap CI -2.06 to -1.98, 95,824 orders).
A regression controlling for destination state, product category, price, freight
and basket size leaves the effect large. This is an association in observational
data, not proof of cause.

"Late" means delivered on a later calendar date than the estimated date.

![Review score by delivery outcome](outputs/review_by_delay.png)
![Late deliveries and review score by month](outputs/late_vs_score_by_month.png)

## Stack
SQLite, Python (pandas, statsmodels, matplotlib)

## Data
Olist Brazilian E-Commerce Public Dataset (Kaggle, CC BY-NC-SA 4.0).
Raw data is not included in this repo.

## How to run
1. Download the dataset from Kaggle into data/raw
2. pip install -r requirements.txt
3. python src/load_data.py
4. python src/build_views.py (creates indexes and views; rerun after every load_data.py)
5. python src/run_query.py sql/queries/01_basics.sql
6. python src/run_query.py sql/queries/04_funnel_and_delivery.sql
7. python src/analysis_delivery.py

## Repo guide
- sql/queries: analysis queries (baseline, data checks, funnel, delivery vs reviews)
- sql/views: indexes and reusable views (one review per order, delivered orders)
- src: loading, view-building and analysis scripts
- docs: metric definitions (METRICS.md) and findings log (FINDINGS.md)
- outputs: query outputs, charts and regression results

## Status
Done: database, baseline queries, data-quality checks, funnel, delivery vs
reviews, seller view, bootstrap CI, controlled regression, charts.

Next: cohort retention, experiment design, decision memo.