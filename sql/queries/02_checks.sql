-- 13. Review rows vs distinct reviewed orders
SELECT COUNT(*) AS review_rows, COUNT(DISTINCT order_id) AS reviewed_orders
FROM order_reviews;

-- 14. Orders with more than one review
SELECT COUNT(*) AS orders_with_multiple_reviews
FROM (SELECT order_id FROM order_reviews GROUP BY order_id HAVING COUNT(*) > 1);