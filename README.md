# Marketplace Growth Analytics: Funnel, Cohorts & Experiment Design
SQL and Python analysis of 100K marketplace orders: where customers drop off,
why they don't return, and what to test next.

## Questions
1. Where do orders drop off between purchase, delivery and review?
2. Do late deliveries cause bad reviews?
3. Do customers come back after their first order?
4. Which customer segments matter most?
5. What should we test next, and how?

## Stack
SQLite, Python (pandas, statsmodels), Streamlit

## Data
Olist Brazilian E-Commerce Public Dataset (Kaggle, CC BY-NC-SA 4.0).
Raw data is not included in this repo.

## How to run
1. Download the dataset from Kaggle into data/raw
2. pip install -r requirements.txt
3. python src/load_data.py
4. python src/run_query.py sql/queries/01_basics.sql

## Status
Day 1: database loaded, 12 baseline queries, data-quality checks, metric definitions.