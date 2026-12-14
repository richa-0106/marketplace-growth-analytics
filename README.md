# Marketplace Growth Analytics: Funnel, Cohorts & Experiment Design
SQL and Python analysis of 100K marketplace orders: where customers drop off,
why they don't return, and what to test next.

## Questions
1. Where do orders drop off between purchase, delivery and review?
2. Do late deliveries cause bad reviews?
3. Do customers come back after their first order?
4. Which customer segments matter most?
5. What should we test next, and how?

## Key finding so far
Late delivery is associated with much lower review scores. Compared with on-time orders (4.29 stars on average):
- late up to 3 days: about 0.5 stars lower
- late 3 to 7 days: about 2.0 stars lower
- late more than 7 days: about 2.5 stars lower

The overall gap is -1.73 stars (95% bootstrap CI -1.77 to -1.69, 95,824 orders). A regression controlling for destination state, product category, price, freight and basket size leaves these effects almost unchanged. This is an association in observational data, not proof of cause.

![Review score by delivery outcome](outputs/review_by_delay.png)
![Late deliveries and review score by month](outputs/late_vs_score_by_month.png)

## Stack
SQLite, Python (pandas, statsmodels, matplotlib), Streamlit (planned)

## Data
Olist Brazilian E-Commerce Public Dataset (Kaggle, CC BY-NC-SA 4.0).
Raw data is not included in this repo.

## How to run
1. Download the dataset from Kaggle into data/raw
2. pip install -r requirements.txt
3. python src/load_data.py
4. python src/build_views.py   (creates views; rerun after every load_data.py)
5. python src/run_query.py sql/queries/01_basics.sql
6. python src/analysis_delivery.py

## Repo guide
- sql/queries: analysis queries (baseline, data checks, funnel, delivery vs reviews)
- sql/views: reusable views (one review per order, delivered orders)
- src: loading, views and analysis scripts
- docs: metric definitions (METRICS.md) and findings log (FINDINGS.md)
- outputs: query outputs, charts and regression results

## Status
Day 1: database, baseline queries, data-quality checks, metric definitions.
Day 2: funnel, delivery vs reviews, seller view, bootstrap CI, controlled regression, charts.
Next: cohort retention, RFM segments, experiment design, decision memo, dashboard.