# Day 1 findings (baseline SQL)

1. **Order status:** 97.0% of orders are delivered (96,478 of 99,441). 625 were canceled and 609 marked unavailable.
2. **Growth:** monthly orders rose from 800 in Jan 2017 to a peak of 7,544 in Nov 2017, then held at about 6,000-7,300 through Aug 2018. Sep-Dec 2016 and Sep-Oct 2018 are sparse and excluded from trend analysis.
3. **Delivery time:** 12.6 days on average (delivered orders with a delivery date).
4. **Revenue by category (item price):** health_beauty (1.26M), watches_gifts (1.21M) and bed_bath_table (1.04M) lead.
5. **Payments:** credit card is 73.9% of payment rows, boleto 19.0%.
6. **Reviews:** average score is about 4.0-4.3 in most months, with dips in Nov 2017 (3.91) and Feb-Mar 2018 (3.83, 3.75). Hypothesis for Day 2: these months had more late deliveries.
7. **Geography:** Sao Paulo (SP) has 40,302 of 96,096 unique customers (about 42%).
8. **Late delivery:** 6.8% of delivered orders arrived after the estimated date.
9. **Order value:** average order value is 137.75 (item price, excluding freight).
10. **Customers:** 99,441 customer_ids but 96,096 unique people, so at most about 3.5% of customers ordered again.

## Data quality notes
- 8 orders are marked delivered but have no delivery date, and 6 canceled orders do have one. Delivery metrics use delivered orders with a date (96,470).
- 768 orders have no review.
- `order_reviews` has 99,224 rows but only 98,673 distinct reviewed orders. 547 orders have more than one review, so joining reviews to orders double-counts them. Review analysis keeps one review (the most recent) per order.



# Day 2 findings (funnel, delivery and reviews, sellers)

"Late" means delivered on a later calendar date than the estimated date.

1. **Funnel:** of 99,441 placed orders, 99.8% were approved, 98.2% reached the carrier, 97.0% were delivered and 96.4% were delivered and reviewed.
2. **Delivery vs reviews:** average score is 4.29 on time, 3.29 at 1-3 days late, 2.10 at 4-7 days and 1.70 at 8+ days. The share of 1-2 star reviews rises from 9.3% to 79.3%.
3. **Monthly pattern:** the late rate peaked in Nov 2017 (12.4%), Feb 2018 (14.1%) and Mar 2018 (19.0%), months with lower review scores. Correlation across 21 months is -0.80.
4. **Sellers:** among 623 sellers with at least 30 orders, average review falls from 4.28 (under 5% late) to 3.54 (20% or more late, only 11 sellers).
5. **Statistical check:** late orders average 2.27 stars vs 4.29 on time, a difference of -2.02 (95% bootstrap CI -2.06 to -1.98).
6. **Controlled regression (OLS, robust SE):** vs on time, 1-3 days late is 0.99 lower, 4-7 days 2.18 lower and 8+ days 2.57 lower (all p < 0.001). R-squared is 0.196.
7. **Limitations:** observational data. Product quality, wrong or damaged items and seller behaviour are not controlled for.