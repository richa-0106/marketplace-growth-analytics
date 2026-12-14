# Metric definitions
- **Delivered order**: order_status = 'delivered' and delivered date is not null
- **Delivery time**: delivered date minus purchase timestamp, in days
- **Late order**: delivered on a later calendar date than the estimated delivery date
- **AOV**: average of per-order sum of item price (freight excluded)
- **Customer**: a unique person, identified by customer_unique_id (not customer_id)
- **Repeat customer**: customer_unique_id with more than one order
- **Order review score**: one review per order (the most recent), because some orders have several