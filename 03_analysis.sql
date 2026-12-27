-- E-commerce sales analysis queries (MySQL 8.0)
-- Revenue counts Delivered orders only.
USE sales_analysis;

-- Sales overview

-- 1. Delivered orders, active buyers, total revenue, and average order value
WITH order_totals AS (
    SELECT o.order_id,
           o.customer_id,
           SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY o.order_id, o.customer_id
)
SELECT COUNT(*)                    AS delivered_orders,
       COUNT(DISTINCT customer_id) AS buying_customers,
       SUM(order_total)            AS revenue,
       ROUND(AVG(order_total), 2)  AS avg_order_value
FROM order_totals;

-- 2. Order counts and share by status
SELECT status,
       COUNT(*) AS total_orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_orders
FROM orders
GROUP BY status
ORDER BY total_orders DESC;

-- 3. Revenue, units sold, and revenue share by category
WITH category_sales AS (
    SELECT p.category,
           SUM(oi.quantity)                 AS units_sold,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status = 'Delivered'
    GROUP BY p.category
)
SELECT category,
       units_sold,
       revenue,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 1) AS pct_of_revenue
FROM category_sales
ORDER BY revenue DESC;

-- 4. Top 5 products by revenue
SELECT p.product_name,
       p.category,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Delivered'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY revenue DESC, p.product_name
LIMIT 5;

-- 5. Revenue and order count by city
SELECT c.city,
       COUNT(DISTINCT o.order_id)       AS total_orders,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY c.city
ORDER BY revenue DESC, c.city;

-- 6. Payment methods for delivered orders
SELECT p.payment_method,
       COUNT(*)      AS payments,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_orders,
       SUM(p.amount) AS total_amount
FROM payments p
JOIN orders o ON o.order_id = p.order_id
WHERE o.status = 'Delivered'
GROUP BY p.payment_method
ORDER BY payments DESC, p.payment_method;

-- Customers

-- 7. Top 10 customers by total spend
SELECT c.customer_id,
       c.customer_name,
       c.city,
       COUNT(DISTINCT o.order_id)       AS total_orders,
       SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY total_spent DESC, c.customer_id
LIMIT 10;

-- 8. Customers who have never placed an order
SELECT c.customer_id,
       c.customer_name,
       c.signup_date
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- 9. Share of delivered-order buyers who ordered more than once
WITH buyer_orders AS (
    SELECT customer_id,
           COUNT(*) AS order_count
    FROM orders
    WHERE status = 'Delivered'
    GROUP BY customer_id
)
SELECT COUNT(*) AS buyers,
       SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_buyers,
       ROUND(100.0 * SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS repeat_pct
FROM buyer_orders;

-- 10. Customer spending tiers
WITH customer_spend AS (
    SELECT o.customer_id,
           SUM(oi.quantity * oi.unit_price) AS total_spent
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY o.customer_id
),
segmented AS (
    SELECT CASE
               WHEN total_spent >= 20000 THEN 'High'
               WHEN total_spent >= 8000  THEN 'Medium'
               ELSE 'Low'
           END AS segment,
           total_spent
    FROM customer_spend
)
SELECT segment,
       COUNT(*)         AS customers,
       SUM(total_spent) AS revenue,
       ROUND(100.0 * SUM(total_spent) / SUM(SUM(total_spent)) OVER (), 1) AS pct_of_revenue
FROM segmented
GROUP BY segment
ORDER BY revenue DESC;

-- Monthly trends and category leaders

-- 11. Monthly revenue, month-over-month growth, and share of annual revenue
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
           SUM(oi.quantity * oi.unit_price)   AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY order_month
),
with_previous AS (
    SELECT order_month,
           revenue,
           LAG(revenue) OVER (ORDER BY order_month) AS prev_revenue
    FROM monthly
)
SELECT order_month,
       revenue,
       ROUND(100.0 * (revenue - prev_revenue) / NULLIF(prev_revenue, 0), 1) AS mom_growth_pct,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 1)                     AS pct_of_annual
FROM with_previous
ORDER BY order_month;

-- 12. Top-selling product in each category (ties included)
WITH product_sales AS (
    SELECT p.category,
           p.product_name,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status = 'Delivered'
    GROUP BY p.product_id, p.category, p.product_name
),
ranked AS (
    SELECT category,
           product_name,
           revenue,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk
    FROM product_sales
)
SELECT category,
       product_name,
       revenue
FROM ranked
WHERE rnk = 1
ORDER BY revenue DESC, category, product_name;
