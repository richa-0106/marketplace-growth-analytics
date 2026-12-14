-- 17. Order funnel (stage counts, share of placed orders)
SELECT stage, orders,
       ROUND(100.0 * orders / (SELECT COUNT(*) FROM orders), 1) AS pct_of_placed
FROM (
    SELECT 1 AS ord, '1 placed' AS stage, COUNT(*) AS orders FROM orders
    UNION ALL SELECT 2, '2 approved', COUNT(order_approved_at) FROM orders
    UNION ALL SELECT 3, '3 handed to carrier', COUNT(order_delivered_carrier_date) FROM orders
    UNION ALL SELECT 4, '4 delivered to customer', COUNT(order_delivered_customer_date) FROM orders
    UNION ALL SELECT 5, '5 delivered and reviewed', COUNT(*)
        FROM orders o JOIN v_order_review r ON r.order_id = o.order_id
        WHERE o.order_delivered_customer_date IS NOT NULL
)
ORDER BY ord;

-- 18. Review score by delivery outcome
SELECT bucket, COUNT(*) AS orders,
       ROUND(AVG(review_score), 2) AS avg_score,
       ROUND(100.0 * SUM(review_score <= 2) / COUNT(*), 1) AS pct_low_scores
FROM (
    SELECT CASE WHEN d.is_late = 0 THEN '1 on time or early'
                WHEN d.days_vs_estimate <= 3 THEN '2 late up to 3 days'
                WHEN d.days_vs_estimate <= 7 THEN '3 late 3 to 7 days'
                ELSE '4 late more than 7 days' END AS bucket,
           r.review_score
    FROM v_delivered d JOIN v_order_review r ON r.order_id = d.order_id
)
GROUP BY bucket ORDER BY bucket;

-- 19. Late share by purchase month (months with at least 100 delivered orders)
SELECT substr(order_purchase_timestamp, 1, 7) AS month,
       COUNT(*) AS delivered, ROUND(100.0 * AVG(is_late), 1) AS late_pct
FROM v_delivered
GROUP BY month HAVING COUNT(*) >= 100 ORDER BY month;

-- 20. Sellers grouped by late rate (sellers with at least 30 delivered and reviewed orders)
WITH seller_orders AS (
    SELECT DISTINCT seller_id, order_id FROM order_items
),
seller_stats AS (
    SELECT so.seller_id, COUNT(*) AS orders,
           100.0 * AVG(d.is_late) AS late_pct,
           AVG(r.review_score) AS avg_score
    FROM seller_orders so
    JOIN v_delivered d ON d.order_id = so.order_id
    JOIN v_order_review r ON r.order_id = so.order_id
    GROUP BY so.seller_id HAVING COUNT(*) >= 30
)
SELECT CASE WHEN late_pct < 5 THEN '1 under 5% late'
            WHEN late_pct < 10 THEN '2 5 to 10% late'
            WHEN late_pct < 20 THEN '3 10 to 20% late'
            ELSE '4 20% or more late' END AS seller_late_band,
       COUNT(*) AS sellers, ROUND(AVG(avg_score), 2) AS avg_review
FROM seller_stats
GROUP BY seller_late_band ORDER BY seller_late_band;