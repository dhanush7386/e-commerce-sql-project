-- E-commerce sales analysis (MySQL 8.0)
-- "Revenue" means the value of Delivered orders only.
USE sales_analysis;

-- ===== A. Sales overview =====

-- Q1. What are the headline numbers?
SELECT COUNT(DISTINCT o.order_id)       AS delivered_orders,
       COUNT(DISTINCT o.customer_id)    AS buying_customers,
       SUM(oi.quantity * oi.unit_price) AS revenue,
       ROUND(SUM(oi.quantity * oi.unit_price) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered';

-- Q2. How many orders are delivered, cancelled and returned?
SELECT status,
       COUNT(*) AS total_orders,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM orders), 1) AS pct
FROM orders
GROUP BY status
ORDER BY total_orders DESC;

-- Q3. Which categories earn the most?
SELECT p.category,
       SUM(oi.quantity) AS units_sold,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY revenue DESC;

-- Q4. Top 5 products by revenue
SELECT p.product_name, p.category,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Delivered'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY revenue DESC
LIMIT 5;

-- Q5. Which cities bring the most revenue?
SELECT c.city,
       COUNT(DISTINCT o.order_id) AS total_orders,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY c.city
ORDER BY revenue DESC;

-- Q6. Which payment methods are used most? (delivered orders)
SELECT p.payment_method,
       COUNT(*) AS payments,
       SUM(p.amount) AS total_amount
FROM payments p
JOIN orders o ON o.order_id = p.order_id
WHERE o.status = 'Delivered'
GROUP BY p.payment_method
ORDER BY payments DESC;

-- ===== B. Customers =====

-- Q7. Who are the top 10 customers by spend?
SELECT c.customer_id, c.customer_name, c.city,
       COUNT(DISTINCT o.order_id) AS total_orders,
       SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY total_spent DESC
LIMIT 10;

-- Q8. Which customers never placed an order? (LEFT JOIN)
SELECT c.customer_id, c.customer_name, c.signup_date
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- Q9. What share of buyers ordered more than once? (CTE)
WITH buyer AS (
    SELECT customer_id, COUNT(*) AS order_count
    FROM orders
    WHERE status = 'Delivered'
    GROUP BY customer_id
)
SELECT COUNT(*) AS buyers,
       SUM(order_count > 1) AS repeat_buyers,
       ROUND(100 * SUM(order_count > 1) / COUNT(*), 1) AS repeat_pct
FROM buyer;

-- Q10. Group customers by how much they spend (CASE)
WITH spend AS (
    SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) AS total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY o.customer_id
)
SELECT CASE WHEN total >= 20000 THEN 'High'
            WHEN total >= 8000  THEN 'Medium'
            ELSE 'Low' END AS segment,
       COUNT(*) AS customers,
       SUM(total) AS revenue
FROM spend
GROUP BY segment
ORDER BY revenue DESC;

-- ===== C. Trends (window functions) =====

-- Q11. Monthly revenue and month-over-month growth (LAG)
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY order_month
)
SELECT order_month, revenue,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
             / LAG(revenue) OVER (ORDER BY order_month), 1) AS growth_pct
FROM monthly
ORDER BY order_month;

-- Q12. What is the best-selling product in each category? (RANK)
WITH sales AS (
    SELECT p.category, p.product_name,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status = 'Delivered'
    GROUP BY p.category, p.product_name
),
ranked AS (
    SELECT category, product_name, revenue,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk
    FROM sales
)
SELECT category, product_name, revenue
FROM ranked
WHERE rnk = 1
ORDER BY revenue DESC;
