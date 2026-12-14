DROP VIEW IF EXISTS v_order_review;
CREATE VIEW v_order_review AS
SELECT order_id, review_score
FROM (
    SELECT order_id, review_score,
           ROW_NUMBER() OVER (
               PARTITION BY order_id
               ORDER BY review_creation_date DESC, review_answer_timestamp DESC, review_id
           ) AS rn
    FROM order_reviews
)
WHERE rn = 1;

DROP VIEW IF EXISTS v_delivered;
CREATE VIEW v_delivered AS
SELECT order_id, customer_id, order_purchase_timestamp,
       julianday(order_delivered_customer_date) - julianday(order_purchase_timestamp) AS delivery_days,
       julianday(date(order_delivered_customer_date)) - julianday(date(order_estimated_delivery_date)) AS days_vs_estimate,
       CASE WHEN date(order_delivered_customer_date) > date(order_estimated_delivery_date) THEN 1 ELSE 0 END AS is_late
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;