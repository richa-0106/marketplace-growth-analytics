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



# Day 2 findings (funnel, delivery and reviews, sellers)

1. **Funnel:** of 99,441 placed orders, 99.8% were approved, 98.2% reached the carrier, 97.0% were delivered and 96.4% were delivered and reviewed. Losses are small, so the main issue is the experience of delivered orders.
2. **Delivery vs reviews:** on-time orders average 4.29 stars, orders late up to 3 days average 3.77, 3 to 7 days late average 2.32, and more than 7 days late average 1.73. Low scores (1-2 stars) rise from 9.2% to 78.4%. Satisfaction drops sharply after about 3 days of delay.
3. **Monthly pattern:** the late rate peaked in Nov 2017 (14.3%), Feb 2018 (16.0%) and Mar 2018 (21.4%), the same months with lower average review scores. Aug 2018 (10.4% late, 4.26 average score) does not follow the pattern and needs follow-up.
4. **Sellers:** among 623 sellers with at least 30 orders, average review falls from 4.28 (under 5% late) to 3.58 (20% or more late, only 19 sellers). The seller link is weaker than the order-level link because delays also come from carriers and distance.
5. **Caveat:** these are associations from observational data. Delivery distance, product type and price may also affect both lateness and satisfaction (tested next with a controlled regression).