-- Analysis queries (SQLite)

-- Q1. List all customers from Delhi  [WHERE]
SELECT name, signup_date
FROM customers
WHERE city = 'Delhi'
ORDER BY signup_date;

-- Q2. Five most expensive menu items  [ORDER BY, LIMIT]
SELECT item_name, price
FROM menu_items
ORDER BY price DESC
LIMIT 5;

-- Q3. Number of orders by status  [GROUP BY, COUNT]
SELECT status, COUNT(*) AS total_orders
FROM orders
GROUP BY status
ORDER BY status;

-- Q4. Total revenue from delivered orders  [JOIN, SUM]
SELECT SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered';

-- Q5. Revenue of each restaurant  [3-table JOIN]
SELECT r.name, SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN restaurants r ON r.restaurant_id = o.restaurant_id
WHERE o.status = 'Delivered'
GROUP BY r.restaurant_id, r.name
ORDER BY revenue DESC;

-- Q6. Top 5 best-selling items  [JOIN, GROUP BY]
SELECT m.item_name, SUM(oi.quantity) AS units_sold
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN menu_items m ON m.item_id = oi.item_id
WHERE o.status = 'Delivered'
GROUP BY m.item_id, m.item_name
ORDER BY units_sold DESC
LIMIT 5;

-- Q7. Restaurants with average rating of 3.9 or more  [HAVING, AVG]
SELECT r.name, ROUND(AVG(o.rating), 2) AS avg_rating, COUNT(o.rating) AS ratings
FROM restaurants r
JOIN orders o ON o.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id, r.name
HAVING AVG(o.rating) >= 3.9
ORDER BY avg_rating DESC;

-- Q8. Customers who never ordered  [LEFT JOIN]
SELECT c.name, c.city
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- Q9. Monthly revenue  [date functions]
SELECT strftime('%Y-%m', o.order_date) AS month, SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY month
ORDER BY month;

-- Q10. Top 10 customers who spent more than the average  [CTE, subquery]
WITH spend AS (
    SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) AS total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY o.customer_id
)
SELECT c.name, s.total
FROM spend s
JOIN customers c ON c.customer_id = s.customer_id
WHERE s.total > (SELECT AVG(total) FROM spend)
ORDER BY s.total DESC
LIMIT 10;

-- Q11. Best-selling item in each restaurant  [window function RANK]
WITH sales AS (
    SELECT m.restaurant_id, m.item_name, SUM(oi.quantity) AS units
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN menu_items m ON m.item_id = oi.item_id
    WHERE o.status = 'Delivered'
    GROUP BY m.item_id, m.restaurant_id, m.item_name
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY restaurant_id ORDER BY units DESC) AS rnk
    FROM sales
)
SELECT r.name, x.item_name, x.units
FROM ranked x
JOIN restaurants r ON r.restaurant_id = x.restaurant_id
WHERE x.rnk = 1;

-- Q12. Running total of revenue by month  [window function SUM OVER]
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY month
)
SELECT month, revenue, SUM(revenue) OVER (ORDER BY month) AS running_total
FROM monthly
ORDER BY month;

-- Q13. Cancellation rate of each restaurant  [CASE WHEN]
SELECT r.name,
       ROUND(100.0 * SUM(CASE WHEN o.status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 1) AS cancel_percent
FROM orders o
JOIN restaurants r ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name
ORDER BY cancel_percent DESC;
