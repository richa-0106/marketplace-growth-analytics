-- 15. Rows in the clean review view
SELECT COUNT(*) AS rows_in_view, COUNT(DISTINCT order_id) AS distinct_orders
FROM v_order_review;

-- 16. Rows in the delivered view
SELECT COUNT(*) AS delivered_orders FROM v_delivered;
