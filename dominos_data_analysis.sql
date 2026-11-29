USE dominos;

-- =====================================================
-- DATE AND TIME CONVERSION
-- Assumption: order_date is stored as M/D/YYYY
--             order_time is stored as HH:MM:SS
-- =====================================================

-- Step 1: Check existing date and time values
SELECT order_date, order_time
FROM orders
LIMIT 10;

-- Step 2: Preview the converted values

SELECT
    order_date,
    STR_TO_DATE(order_date, '%Y-%m-%d') AS converted_date,
    order_time,
    STR_TO_DATE(order_time, '%H:%i:%s') AS converted_time
FROM orders
LIMIT 10;

-- Step 3: Create new columns with correct data types

ALTER TABLE orders
ADD COLUMN order_date_new DATE,
ADD COLUMN order_time_new TIME;


-- Step 4: Convert and insert values into new columns
SET SQL_SAFE_UPDATES = 0;

UPDATE orders
SET
    order_date_new = STR_TO_DATE(order_date, '%Y-%m-%d'),
    order_time_new = STR_TO_DATE(order_time, '%H:%i:%s');   



-- Step 5: Check whether any values failed to convert
SELECT *
FROM orders
WHERE order_date_new IS NULL
   OR order_time_new IS NULL;

-- IMPORTANT:
-- Continue only if the above query returns 0 rows.
-- Keep a backup before dropping the original columns.

-- Step 6: Replace old columns with converted columns
ALTER TABLE orders
DROP COLUMN order_date,
DROP COLUMN order_time;

ALTER TABLE orders
CHANGE COLUMN order_date_new order_date DATE,
CHANGE COLUMN order_time_new order_time TIME;

-- =====================================================
-- 1. TOTAL UNIQUE ORDERS
-- =====================================================

SELECT COUNT(DISTINCT order_id) AS total_orders
FROM orders;

-- =====================================================
-- 2. MONTH-WISE ORDER ANALYSIS
-- =====================================================

SELECT
    MONTH(order_date) AS month_number,
    MONTHNAME(order_date) AS month_name,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY MONTH(order_date), MONTHNAME(order_date)
ORDER BY month_number;

-- =====================================================
-- 3. ORDERS BY DAY OF THE WEEK
-- =====================================================

SELECT
    DAYNAME(order_date) AS weekday,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY DAYNAME(order_date), DAYOFWEEK(order_date)
ORDER BY DAYOFWEEK(order_date);

-- =====================================================
-- 4. TOTAL REVENUE FROM PIZZA SALES
-- =====================================================

SELECT
    ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details od
JOIN pizzas p
    ON od.pizza_id = p.pizza_id;

-- =====================================================
-- 5. HIGHEST-PRICED PIZZA
-- =====================================================

SELECT
    pt.name AS pizza_name,
    p.size,
    p.price
FROM pizzas p
JOIN pizza_types pt
    ON p.pizza_type_id = pt.pizza_type_id
ORDER BY p.price DESC
LIMIT 1;

-- =====================================================
-- 6. MOST COMMONLY ORDERED PIZZA SIZE
-- =====================================================

SELECT
    p.size,
    SUM(od.quantity) AS total_quantity
FROM order_details od
JOIN pizzas p
    ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY total_quantity DESC
LIMIT 1;

-- =====================================================
-- 7. TOP 5 MOST ORDERED PIZZA TYPES
-- =====================================================

SELECT
    pt.name AS pizza_name,
    SUM(od.quantity) AS total_quantity
FROM order_details od
JOIN pizzas p
    ON od.pizza_id = p.pizza_id
JOIN pizza_types pt
    ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY total_quantity DESC
LIMIT 5;

-- =====================================================
-- 8. TOTAL QUANTITY SOLD BY PIZZA CATEGORY
-- =====================================================

SELECT
    pt.category,
    SUM(od.quantity) AS total_quantity
FROM order_details od
JOIN pizzas p
    ON od.pizza_id = p.pizza_id
JOIN pizza_types pt
    ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category
ORDER BY total_quantity DESC;

-- =====================================================
-- 9. ORDERS BY HOUR OF THE DAY
-- =====================================================

SELECT
    HOUR(order_time) AS order_hour,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY HOUR(order_time)
ORDER BY order_hour;

-- =====================================================
-- 10. CATEGORY-WISE PIZZA DISTRIBUTION
-- =====================================================

SELECT
    pt.category,
    SUM(od.quantity) AS total_quantity,
    ROUND(
        SUM(od.quantity) * 100.0 /
        (SELECT SUM(quantity) FROM order_details),
        2
    ) AS percentage_share
FROM order_details od
JOIN pizzas p
    ON od.pizza_id = p.pizza_id
JOIN pizza_types pt
    ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category
ORDER BY total_quantity DESC;

-- =====================================================
-- 11. AVERAGE PIZZAS ORDERED PER DAY
-- =====================================================

SELECT
    ROUND(AVG(daily_quantity), 2) AS avg_pizzas_per_day
FROM (
    SELECT
        o.order_date,
        SUM(od.quantity) AS daily_quantity
    FROM orders o
    JOIN order_details od
        ON o.order_id = od.order_id
    GROUP BY o.order_date
) AS daily_sales;

-- =====================================================
-- 12. TOP 3 PIZZAS BY REVENUE
-- =====================================================

SELECT
    pt.name AS pizza_name,
    ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details od
JOIN pizzas p
    ON od.pizza_id = p.pizza_id
JOIN pizza_types pt
    ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY total_revenue DESC
LIMIT 3;

-- =====================================================
-- 13. REVENUE CONTRIBUTION PER PIZZA TYPE
-- =====================================================

SELECT
    pt.name AS pizza_name,
    ROUND(SUM(od.quantity * p.price), 2) AS pizza_revenue,
    ROUND(
        SUM(od.quantity * p.price) * 100.0 /
        (SELECT SUM(od2.quantity * p2.price)
         FROM order_details od2
         JOIN pizzas p2
             ON od2.pizza_id = p2.pizza_id),
        2
    ) AS revenue_percentage
FROM order_details od
JOIN pizzas p
    ON od.pizza_id = p.pizza_id
JOIN pizza_types pt
    ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY pizza_revenue DESC;

-- =====================================================
-- 14. TOP 10 CUSTOMERS BY SPENDING
-- =====================================================

CREATE INDEX idx_orders_custid ON orders(custid);
CREATE INDEX idx_order_details_orderid ON order_details(order_id);
CREATE INDEX idx_order_details_pizzaid ON order_details(pizza_id);
CREATE INDEX idx_pizzas_pizzaid ON pizzas(pizza_id);


select count(*) from order_details;
SELECT
    c.custid,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    ROUND(SUM(od.quantity * p.price), 2) AS total_spending
FROM customers c
JOIN orders o
    ON c.custid = o.custid
JOIN order_details od
    ON o.order_id = od.order_id
JOIN pizzas p
    ON od.pizza_id = p.pizza_id
GROUP BY c.custid, c.first_name, c.last_name
ORDER BY total_spending DESC
LIMIT 10;

-- =====================================================
-- 15. AVERAGE ORDER SIZE
-- =====================================================

SELECT
    ROUND(
        SUM(quantity) / COUNT(DISTINCT order_id),
        2
    ) AS avg_pizzas_per_order
FROM order_details;

-- =====================================================
-- 16. REVENUE BY PIZZA SIZE
-- =====================================================

SELECT
    p.size,
    ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details od
JOIN pizzas p
    ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY total_revenue DESC;
