# Day 1 findings (baseline SQL)

1. **Order status:** 97.0% of orders are delivered (96,478 of 99,441). 625 were canceled and 609 marked unavailable.
2. **Growth:** monthly orders rose from 800 in Jan 2017 to a peak of 7,544 in Nov 2017, then held at about 6,000-7,300 through Aug 2018. Sep-Dec 2016 and Sep-Oct 2018 are sparse and excluded from trend analysis.
3. **Delivery time:** 12.6 days on average (delivered orders with a delivery date).
4. **Revenue by category (item price):** health_beauty (1.26M), watches_gifts (1.21M) and bed_bath_table (1.04M) lead.
5. **Payments:** credit card is 73.9% of payment rows, boleto 19.0%.
6. **Reviews:** average score is about 4.0-4.3 in most months, with dips in Nov 2017 (3.91) and Feb-Mar 2018 (3.83, 3.75). Hypothesis for Day 2: these months had more late deliveries.
7. **Geography:** Sao Paulo (SP) has 40,302 of 96,096 unique customers (about 42%).
8. **Late delivery:** 8.1% of delivered orders arrived after the estimated date.
9. **Order value:** average order value is 137.75 (item price, excluding freight).
10. **Customers:** 99,441 customer_ids but 96,096 unique people, so at most about 3.5% of customers ordered again.

## Data quality notes
- 8 orders are marked delivered but have no delivery date, and 6 canceled orders do have one. Delivery metrics use delivered orders with a date (96,470).
- 768 orders have no review.
- `order_reviews` has 99,224 rows but only 98,673 distinct reviewed orders. 547 orders have more than one review, so joining reviews to orders double-counts them. Review analysis keeps one review (the most recent) per order.