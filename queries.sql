-- ============================================================
-- Olist E-commerce Delivery Analysis: SQL queries (SQLite)
-- Author: Imanathul Reyyan
-- Business question: Where do deliveries and reviews go wrong?
-- Delivered order = order_status 'delivered' with a delivered date.
-- Late order = delivered after the estimated delivery date.
-- ============================================================


-- Query 1: Data check. How many rows are in each table?
SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation;


-- Query 2: Orders by status. How many orders reach the customer?
SELECT order_status,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 2) AS pct_of_orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;


-- Query 3: Delivery overview. How long does delivery take, and how many orders are late?
SELECT COUNT(*) AS delivered_orders,
       ROUND(AVG(JULIANDAY(order_delivered_customer_date) - JULIANDAY(order_purchase_timestamp)), 1) AS avg_days_to_deliver,
       ROUND(AVG(JULIANDAY(order_estimated_delivery_date) - JULIANDAY(order_purchase_timestamp)), 1) AS avg_days_promised,
       SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
       ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_late
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;


-- Query 4: Where does the time go? Average days in each delivery stage.
SELECT ROUND(AVG(JULIANDAY(order_approved_at) - JULIANDAY(order_purchase_timestamp)), 2) AS days_to_approve_payment,
       ROUND(AVG(JULIANDAY(order_delivered_carrier_date) - JULIANDAY(order_approved_at)), 1) AS days_seller_to_carrier,
       ROUND(AVG(JULIANDAY(order_delivered_customer_date) - JULIANDAY(order_delivered_carrier_date)), 1) AS days_carrier_to_customer
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_approved_at IS NOT NULL
  AND order_delivered_carrier_date IS NOT NULL;


-- Query 5: Late-delivery rate by customer state (10 worst states with at least 500 delivered orders).
SELECT c.customer_state,
       COUNT(*) AS delivered_orders,
       ROUND(AVG(JULIANDAY(o.order_delivered_customer_date) - JULIANDAY(o.order_purchase_timestamp)), 1) AS avg_days_to_deliver,
       ROUND(100.0 * AVG(o.order_delivered_customer_date > o.order_estimated_delivery_date), 1) AS pct_late
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(*) >= 500
ORDER BY pct_late DESC
LIMIT 10;


-- Query 6: Monthly late rate with month-over-month change (CTE and LAG window function).
-- Months with fewer than 100 delivered orders are left out.
WITH monthly AS (
    SELECT STRFTIME('%Y-%m', order_purchase_timestamp) AS month,
           COUNT(*) AS delivered_orders,
           ROUND(100.0 * AVG(order_delivered_customer_date > order_estimated_delivery_date), 1) AS pct_late
    FROM orders
    WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
    GROUP BY month
    HAVING COUNT(*) >= 100
)
SELECT month,
       delivered_orders,
       pct_late,
       ROUND(pct_late - LAG(pct_late) OVER (ORDER BY month), 1) AS change_in_points
FROM monthly
ORDER BY month;


-- Query 7: Review score distribution.
SELECT review_score,
       COUNT(*) AS reviews,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM order_reviews), 1) AS pct_of_reviews
FROM order_reviews
GROUP BY review_score
ORDER BY review_score;


-- Query 8: Do late deliveries get worse reviews? Average score for late and on-time orders.
SELECT CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Late' ELSE 'On time' END AS delivery,
       COUNT(*) AS reviews,
       ROUND(AVG(r.review_score), 2) AS avg_review_score,
       ROUND(100.0 * AVG(r.review_score = 1), 1) AS pct_one_star
FROM orders o
JOIN order_reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery;


-- Query 9: How much does lateness hurt? Average review score by days late (CASE WHEN buckets).
SELECT CASE WHEN days_late <= 0 THEN '1. On time or early'
            WHEN days_late <= 3 THEN '2. 1 to 3 days late'
            WHEN days_late <= 7 THEN '3. 4 to 7 days late'
            WHEN days_late <= 14 THEN '4. 8 to 14 days late'
            ELSE '5. More than 14 days late' END AS delivery_bucket,
       COUNT(*) AS reviews,
       ROUND(AVG(review_score), 2) AS avg_review_score,
       ROUND(100.0 * AVG(review_score = 1), 1) AS pct_one_star
FROM (
    SELECT r.review_score,
           JULIANDAY(o.order_delivered_customer_date) - JULIANDAY(o.order_estimated_delivery_date) AS days_late
    FROM orders o
    JOIN order_reviews r ON r.order_id = o.order_id
    WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
GROUP BY delivery_bucket
ORDER BY delivery_bucket;


-- Query 10: 10 worst-reviewed product categories (CTE, at least 300 reviewed orders, unnamed categories left out).
WITH category_reviews AS (
    SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
           COUNT(DISTINCT o.order_id) AS orders,
           ROUND(AVG(r.review_score), 2) AS avg_review_score,
           ROUND(100.0 * AVG(r.review_score <= 2), 1) AS pct_low_scores
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    JOIN order_reviews r ON r.order_id = o.order_id
    LEFT JOIN products p ON p.product_id = i.product_id
    LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
    GROUP BY category
)
SELECT category, orders, avg_review_score, pct_low_scores
FROM category_reviews
WHERE orders >= 300 AND category <> 'unknown'
ORDER BY avg_review_score
LIMIT 10;


-- Query 11: 10 sellers with the highest late rate (at least 50 delivered orders).
WITH seller_orders AS (
    SELECT DISTINCT i.seller_id, o.order_id,
           o.order_delivered_customer_date > o.order_estimated_delivery_date AS is_late
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT so.seller_id,
       s.seller_state,
       COUNT(*) AS delivered_orders,
       SUM(so.is_late) AS late_orders,
       ROUND(100.0 * AVG(so.is_late), 1) AS pct_late
FROM seller_orders so
JOIN sellers s ON s.seller_id = so.seller_id
GROUP BY so.seller_id
HAVING COUNT(*) >= 50
ORDER BY pct_late DESC
LIMIT 10;


-- Query 12: Freight cost as a share of product price, by customer state (10 highest, at least 500 items).
SELECT c.customer_state,
       COUNT(*) AS items_sold,
       ROUND(AVG(i.price), 2) AS avg_price,
       ROUND(AVG(i.freight_value), 2) AS avg_freight,
       ROUND(100.0 * SUM(i.freight_value) / SUM(i.price), 1) AS freight_pct_of_price
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_state
HAVING COUNT(*) >= 500
ORDER BY freight_pct_of_price DESC
LIMIT 10;


-- Query 13: Are 1-star reviews linked to late delivery? Share of late orders among 1-star and all reviews (CTE).
WITH reviewed AS (
    SELECT r.review_score,
           o.order_delivered_customer_date > o.order_estimated_delivery_date AS is_late
    FROM orders o
    JOIN order_reviews r ON r.order_id = o.order_id
    WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN review_score = 1 THEN '1-star reviews' ELSE 'All other reviews' END AS review_group,
       COUNT(*) AS reviews,
       SUM(is_late) AS late_orders,
       ROUND(100.0 * AVG(is_late), 1) AS pct_late
FROM reviewed
GROUP BY review_group
ORDER BY review_group DESC;


-- Query 14: Top 10 customer states by orders and revenue (RANK window function).
-- Revenue = product price + freight on delivered orders.
SELECT customer_state,
       orders,
       ROUND(revenue, 2) AS revenue,
       RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM (
    SELECT c.customer_state,
           COUNT(DISTINCT o.order_id) AS orders,
           SUM(i.price + i.freight_value) AS revenue
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    JOIN order_items i ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_state
)
ORDER BY revenue_rank
LIMIT 10;


-- Query 15: Payment methods. How do customers pay?
SELECT payment_type,
       COUNT(*) AS payments,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM order_payments), 1) AS pct_of_payments,
       ROUND(SUM(payment_value), 2) AS total_value,
       ROUND(AVG(payment_installments), 1) AS avg_installments
FROM order_payments
GROUP BY payment_type
ORDER BY payments DESC;
