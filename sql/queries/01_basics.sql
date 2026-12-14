-- 1. Orders by status
SELECT order_status, COUNT(*) AS orders
FROM orders GROUP BY order_status ORDER BY orders DESC;

-- 2. Orders per month
SELECT substr(order_purchase_timestamp,1,7) AS month, COUNT(*) AS orders
FROM orders GROUP BY month ORDER BY month;

-- 3. Average delivery time in days
SELECT ROUND(AVG(julianday(order_delivered_customer_date)
              - julianday(order_purchase_timestamp)), 1) AS avg_days
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

-- 4. Top 10 categories by revenue (item price only)
SELECT COALESCE(t.product_category_name_english, p.product_category_name) AS category,
       ROUND(SUM(oi.price), 0) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name
GROUP BY category ORDER BY revenue DESC LIMIT 10;

-- 5. Payment type mix
SELECT payment_type, COUNT(*) AS payments,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM order_payments), 1) AS pct
FROM order_payments GROUP BY payment_type ORDER BY payments DESC;

-- 6. Average review score by purchase month
SELECT substr(o.order_purchase_timestamp,1,7) AS month,
       ROUND(AVG(r.review_score), 2) AS avg_score, COUNT(*) AS reviews
FROM orders o JOIN order_reviews r ON r.order_id = o.order_id
GROUP BY month ORDER BY month;

-- 7. Top 10 states by unique customers
SELECT customer_state, COUNT(DISTINCT customer_unique_id) AS customers
FROM customers GROUP BY customer_state ORDER BY customers DESC LIMIT 10;

-- 8. Share of delivered orders that arrived after the promised date
SELECT ROUND(100.0 * SUM(date(order_delivered_customer_date) > date(order_estimated_delivery_date))
             / COUNT(*), 1) AS late_pct
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;


-- 9. Average order value (item price only, excludes freight)
SELECT ROUND(AVG(order_value), 2) AS aov
FROM (SELECT order_id, SUM(price) AS order_value FROM order_items GROUP BY order_id);

-- 10. customer_id vs customer_unique_id
SELECT COUNT(DISTINCT customer_id) AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;

-- 11. Data quality: missing delivery date by order status
SELECT order_status, COUNT(*) AS n,
       SUM(order_delivered_customer_date IS NULL) AS null_delivery_date
FROM orders GROUP BY order_status ORDER BY n DESC;

-- 12. Data quality: orders with no review
SELECT COUNT(*) AS orders_without_review
FROM orders o LEFT JOIN order_reviews r ON r.order_id = o.order_id
WHERE r.order_id IS NULL;