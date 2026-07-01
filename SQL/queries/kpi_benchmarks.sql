/* ============================================================================
KPI BENCHMARK QUERIES — Pizza Sales Analysis
----------------------------------------------------------------------------
Purpose  : Source-of-truth SQL queries for all KPIs used in the
        Power BI dashboard. Run these to validate DAX measure
        results or regenerate benchmark numbers after data changes.
Schema   : dbo.FactOrders, dbo.DimPizza, dbo.DimDate, dbo.DimTime
Author   : Randy Sekyere
Updated  : 27-06-2026
============================================================================ */


/* ============================================================================
SECTION 1 — CORE KPIs
============================================================================ */

-- 1. Total Revenue
--    Sum of total_price across all order lines.
SELECT SUM(total_price) AS total_revenue
FROM dbo.FactOrders;


-- 2. Average Order Value
--    Total revenue divided by number of distinct orders.
--    CAST on numerator prevents integer division truncating the decimal.
SELECT
    CAST(SUM(total_price) AS DECIMAL(10,2)) / COUNT(DISTINCT order_id) AS avg_order_value
FROM dbo.FactOrders;


-- 3. Total Pizzas Sold
--    Sum of quantity across all order lines.
SELECT SUM(quantity) AS total_pizzas_sold
FROM dbo.FactOrders;


-- 4. Total Orders
--    Distinct order count — not row count, since one order can have
--    multiple pizza line items.
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM dbo.FactOrders;


-- 5. Average Pizzas Per Order
--    How many pizzas a typical order contains.
SELECT
    CAST(
        CAST(SUM(quantity) AS DECIMAL(10,2)) / COUNT(DISTINCT order_id)
    AS DECIMAL(10,2)) AS avg_pizzas_per_order
FROM dbo.FactOrders;


/* ============================================================================
SECTION 2 — TREND ANALYSIS
============================================================================ */

-- 6. Daily Trend for Total Orders
--    Order count per day of week, sorted by busiest day.
SELECT
    d.day_name,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.DimDate d
JOIN dbo.FactOrders f ON d.date_id = f.date_id
GROUP BY d.day_name
ORDER BY total_orders DESC;


-- 7. Monthly Trend for Total Orders
--    Order count per month in chronological order.
--    month_num included in GROUP BY to enable correct ORDER BY.
--    Without ORDER BY month_num, months sort alphabetically (April before January).
SELECT
    d.month_name,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.DimDate d
JOIN dbo.FactOrders f ON d.date_id = f.date_id
GROUP BY d.month_name, d.month_num
ORDER BY d.month_num;


/* ============================================================================
SECTION 3 — SALES BREAKDOWN
============================================================================ */

-- 8. Percentage of Sales by Pizza Category
--    Each category's share of total revenue.
SELECT
    p.pizza_category,
    CAST(SUM(f.total_price) AS DECIMAL(10,2)) AS total_revenue,
    CAST(
        SUM(f.total_price) * 100.0 / (SELECT SUM(total_price) FROM dbo.FactOrders)
    AS DECIMAL(10,2)) AS revenue_percentage
FROM dbo.DimPizza p
JOIN dbo.FactOrders f ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_category
ORDER BY revenue_percentage DESC;


-- 9. Percentage of Sales by Pizza Size
--    Each size's share of total revenue.
SELECT
    p.pizza_size,
    CAST(SUM(f.total_price) AS DECIMAL(10,2)) AS total_revenue,
    CAST(
        SUM(f.total_price) * 100.0 / (SELECT SUM(total_price) FROM dbo.FactOrders)
    AS DECIMAL(10,2)) AS revenue_percentage
FROM dbo.DimPizza p
JOIN dbo.FactOrders f ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_size
ORDER BY revenue_percentage DESC;


-- 10. Total Pizzas Sold by Category
--     Units sold per pizza category.
SELECT
    p.pizza_category,
    SUM(f.quantity) AS total_quantity_sold
FROM dbo.DimPizza p
JOIN dbo.FactOrders f ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_category
ORDER BY total_quantity_sold DESC;


/* ============================================================================
SECTION 4 — PRODUCT PERFORMANCE (TOP & BOTTOM 5)
============================================================================ */

-- 11. Top 5 Pizzas by Revenue
SELECT TOP 5
    p.pizza_name,
    SUM(f.total_price) AS total_revenue
FROM dbo.DimPizza p
JOIN dbo.FactOrders f ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_revenue DESC;


-- 12. Bottom 5 Pizzas by Revenue
SELECT TOP 5
    p.pizza_name,
    SUM(f.total_price) AS total_revenue
FROM dbo.DimPizza p
JOIN dbo.FactOrders f ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_revenue ASC;


-- 13. Top 5 Pizzas by Quantity Sold
SELECT TOP 5
    p.pizza_name,
    SUM(f.quantity) AS total_quantity
FROM dbo.DimPizza p
JOIN dbo.FactOrders f ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_quantity DESC;


-- 14. Bottom 5 Pizzas by Quantity Sold
SELECT TOP 5
    p.pizza_name,
    SUM(f.quantity) AS total_quantity
FROM dbo.DimPizza p
JOIN dbo.FactOrders f ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_quantity ASC;


-- 15. Top 5 Pizzas by Total Orders
SELECT TOP 5
    p.pizza_name,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.DimPizza p
JOIN dbo.FactOrders f ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_orders DESC;


-- 16. Bottom 5 Pizzas by Total Orders
SELECT TOP 5
    p.pizza_name,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.DimPizza p
JOIN dbo.FactOrders f ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_orders ASC;


/* ============================================================================
SECTION 5 — TIMING PATTERNS
============================================================================ */

-- 17. Busiest Day of the Week
--     Order count and revenue per day, ranked busiest first.
SELECT
    d.day_name,
    COUNT(DISTINCT f.order_id) AS total_orders,
    SUM(f.total_price)         AS total_revenue
FROM dbo.DimDate d
JOIN dbo.FactOrders f ON d.date_id = f.date_id
GROUP BY d.day_name
ORDER BY total_orders DESC;


-- 18. Busiest Daypart
--     Order count and revenue per time-of-day bucket (Breakfast, Lunch,
--     Afternoon, Dinner, Late Night), ranked busiest first.
SELECT
    t.daypart,
    COUNT(DISTINCT f.order_id) AS total_orders,
    SUM(f.total_price)         AS total_revenue
FROM dbo.DimTime t
JOIN dbo.FactOrders f ON t.time_id = f.time_id
GROUP BY t.daypart
ORDER BY total_orders DESC;
