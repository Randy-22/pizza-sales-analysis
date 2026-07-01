-- select database
USE Pizza_db;

-- create tables
DROP TABLE IF EXISTS dbo.staging_pizza_orders_raw;

CREATE TABLE dbo.staging_pizza_orders_raw (
    pizza_id            VARCHAR(50),
    order_id            VARCHAR(50),
    pizza_name_id       VARCHAR(50),
    quantity            VARCHAR(50),
    order_date          VARCHAR(50),
    order_time          VARCHAR(50),
    unit_price          VARCHAR(50),
    total_price         VARCHAR(50),
    pizza_size          VARCHAR(50),
    pizza_category      VARCHAR(50),
    pizza_ingredients   VARCHAR(500),
    pizza_name          VARCHAR(200)
);

-- this bulk insert did not work
BULK INSERT dbo.staging_pizza_orders_raw
FROM 'C:\Users\rdwom\Downloads\pizza_sales.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\r\n',      
    ERRORFILE = 'C:\Users\rdwom\Downloads\pizza_errors.txt'
);
GO

-- show tables in the database
SELECT name AS table_name
FROM 
sys.tables;
GO


-- show table data
SELECT * 
FROM staging_pizza_orders_raws;
GO

-- get table information
EXEC sp_help 'dbo.staging_pizza_orders_raws';


-- create new table with the correct datatypes
DROP TABLE IF EXISTS dbo.staging_pizza_orders;

CREATE TABLE dbo.staging_pizza_orders (
    pizza_id           INT,
    order_id           INT,
    pizza_name_id      VARCHAR(50),
    quantity           INT,
    order_date         DATE,
    order_time         TIME(0),
    unit_price         DECIMAL(10,2),
    total_price        DECIMAL(10,2),
    pizza_size         VARCHAR(20),
    pizza_category     VARCHAR(50),
    pizza_ingredients  VARCHAR(500),
    pizza_name         VARCHAR(200)
);

-- insert in data
INSERT INTO dbo.staging_pizza_orders
    (order_id, pizza_name_id, quantity, order_date, order_time, unit_price, total_price,
    pizza_size, pizza_category, pizza_ingredients, pizza_name)
SELECT
    CAST(order_id AS INT),
    pizza_name_id,
    CAST(quantity as INT),
    TRY_CONVERT(DATE, order_date, 103),
    CAST(order_time AS TIME(0)),
    CAST(unit_price AS DECIMAL(10, 2)),
    CAST(total_price AS DECIMAL(10, 2)),
    pizza_size, 
    pizza_category,
    pizza_ingredients,
    pizza_name
FROM dbo.staging_pizza_orders_raws;

-- Show data
SELECT * 
FROM staging_pizza_orders;
GO 

-- clean and standard values in orders table
-- distinct pizza size
SELECT pizza_size, COUNT(*) AS row_count
FROM dbo.staging_pizza_orders
GROUP BY pizza_size
ORDER BY pizza_size;
GO

-- stadardize pizza_size column 
UPDATE dbo.staging_pizza_orders
SET pizza_size = 
    CASE TRIM(UPPER(pizza_size))
        WHEN 'S' THEN 'Regular'
        WHEN 'M' THEN 'Medium'
        WHEN 'L' THEN 'Large'
        WHEN 'XL' THEN 'Extra Large'
        WHEN 'XXL' THEN 'XX Large'
        ELSE pizza_size
    END;
GO

-- Drop pizza_id from pizza orders
ALTER TABLE dbo.staging_pizza_orders
DROP COLUMN pizza_id;
GO

-- Get table information
EXEC sp_help 'dbo.staging_pizza_orders';
GO


-- USING THE STAR SCHEMA LETS BREAK DOWN dbo.staging_pizza_orders
-- Create DimPizza
DROP TABLE IF EXISTS dbo.DimPizza;

CREATE TABLE DimPizza (
    pizza_id INT IDENTITY(1, 1) PRIMARY KEY,
    pizza_name_id VARCHAR(50),
    pizza_name VARCHAR(200),
    pizza_category VARCHAR(50),
    pizza_size VARCHAR(50),
    pizza_ingredients VARCHAR(500),
    unit_price DECIMAL(10, 2)
);
GO

-- insert values into DimPizza
INSERT INTO DimPizza
    (pizza_name_id, pizza_name, pizza_category, pizza_size, pizza_ingredients, unit_price)
SELECT DISTINCT
    pizza_name_id, pizza_name, pizza_category, pizza_size, pizza_ingredients, unit_price
FROM dbo.staging_pizza_orders;
GO


-- confirm DimPizza table
SELECT * 
FROM DimPizza;


-- update small to regular in both tables
UPDATE dbo.staging_pizza_orders
SET pizza_size = 'Regular'
WHERE TRIM(pizza_size) = 'Small';
GO

UPDATE dbo.DimPizza
SET pizza_size = 'Regular'
WHERE TRIM(pizza_size) = 'Small';
GO 


-- Build DimDate
DECLARE @start DATE = (SELECT MIN(order_date) FROM dbo.staging_pizza_orders);
DECLARE @end DATE = (SELECT MAX(order_date) FROM dbo.staging_pizza_orders);

WITH dates AS (
    SELECT @start AS dt
    UNION ALL
    SELECT DATEADD(DAY, 1, dt) FROM dates WHERE dt < @end
)
SELECT
    CONVERT(INT, FORMAT(dt, 'yyyyMMdd')) AS date_id,
    dt AS order_date, 
    YEAR(dt) AS year,
    DATENAME(MONTH, dt) as Month_name,
    DATEPART(QUARTER, dt) as quarter,
    DATENAME(WEEKDAY, dt) as day_name,
    CASE WHEN DATEPART(WEEKDAY, dt) IN (1, 7) THEN 0 ELSE 1 END AS is_weekday
INTO dbo.DimDate
FROM dates
OPTION(MAXRECURSION 1000);

SELECT *
FROM DimDate;

-- rename DIMDater to DimDate
EXEC sp_rename 'dbo.DIMDate', 'DimDate';


-- Build DimTime
DROP TABLE IF EXISTS dbo.DimTime;

CREATE TABLE dbo.DimTime (
    time_id INT PRIMARY KEY,
    order_time TIME(0),
    hour_num INT,
    daypart VARCHAR(20)
);

INSERT INTO dbo.DimTime (time_id, order_time, hour_num, daypart)
SELECT 
    DATEPART(HOUR, t) * 10000 + DATEPART(MINUTE, t) * 100 + DATEPART(SECOND, t) AS time_id,
    t as order_time,
    DATEPART(HOUR, t) AS hour_num,
    CASE
        WHEN DATEPART(HOUR, t) BETWEEN 6 AND 10 THEN 'Breakfast'
        WHEN DATEPART(HOUR, t) BETWEEN 11 AND 14 THEN 'Lunch'
        WHEN DATEPART(HOUR, t) BETWEEN 15 AND 17 THEN 'Afternoon'
        WHEN DATEPART(HOUR, t) BETWEEN 18 AND 21 THEN 'Dinner'
        ELSE 'Late Night'
    END AS daypart
FROM (
    SELECT DISTINCT order_time AS t FROM dbo.staging_pizza_orders
)x;
GO

-- verify the table
SELECT * FROM Dimtime;
GO


-- Build Factorders

DROP TABLE IF EXISTS FactOrders;

CREATE TABLE dbo.FactOrders(
    order_id INT,
    pizza_id INT,
    date_id INT,
    time_id INT,
    quantity INT,
    unit_price DECIMAL(10, 2),
    total_price DECIMAL(10, 2)
);

INSERT INTO dbo.FactOrders
    (order_id, pizza_id, date_id, time_id, quantity, unit_price, total_price)
SELECT
    s.order_id,
    p.pizza_id,
    CONVERT(INT, FORMAT(s.order_date, 'yyyyMMdd')) AS date_id,
    DATEPART(HOUR, s.order_time) * 10000
        + DATEPART(MINUTE, s.order_time) * 100
        + DATEPART(SECOND, s.order_time) AS time_id,
    s.quantity,
    s.unit_price,
    s.total_price
FROM dbo.staging_pizza_orders s
JOIN dbo.DimPizza p 
    ON s.pizza_name_id = p.pizza_name_id
    AND s.pizza_size = p.pizza_size;
GO

SELECT * 
FROM FactOrders;

SELECT COUNT(*) AS unmatched_rows
FROM dbo.FactOrders f
LEFT JOIN dbo.DimTime t ON f.time_id = t.time_id
WHERE t.time_id IS NULL;

SELECT *
FROM sys.tables;


-- KPIs
-- 1. Total revenue
SELECT SUM(total_price) as total_revenue 
FROM FactOrders;

-- 2. Average Order Value
SELECT 
    CAST(SUM(total_price) AS DECIMAL(10,2)) / COUNT(DISTINCT order_id) AS avg_order_value
FROM dbo.FactOrders;

-- 3.Total pizzas sold
SELECT SUM(quantity) AS total_number_sold
FROM FactOrders;

-- 4.Total Orders
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM FactOrders;

-- 5. Average pizza per order
SELECT CAST(CAST(SUM(quantity) AS DECIMAL(10, 2)) / COUNT(DISTINCT order_id) AS DECIMAL(10, 2)) AS average_pizza_order_value
FROM dbo.FactOrders;

-- 6. Daily Trend for Total Orders
SELECT 
    d.day_name, 
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.DimDate d
JOIN dbo.FactOrders f ON d.date_id = f.date_id
GROUP BY d.day_name
ORDER BY total_orders DESC;

-- 7. Monthly Trend of total orders
SELECT d.month_name, COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.DimDate d
JOIN dbo.FactOrders f ON d.date_id = f.date_id
GROUP BY d.month_name
ORDER BY total_orders DESC;

-- 8. Percentage of Sales by Pizza Category
SELECT 
    p.pizza_category,
    CAST(SUM(f.total_price) AS DECIMAL(10, 2)) AS total_revenue,
    CAST(SUM(f.total_price) * 100 / (SELECT SUM(total_price) FROM dbo.FactOrders) AS DECIMAL(10, 2)) AS Percentage
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_category
ORDER BY total_revenue DESC;

-- 9. Percentage of sales by pizza size
SELECT 
    p.pizza_size,
    CAST(SUM(f.total_price) * 100 / (SELECT SUM(total_price) FROM dbo.FactOrders) AS DECIMAL(10, 2)) AS Percentage
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_size
ORDER BY Percentage DESC;

-- 10. Total pizza sold by Categories
SELECT
    p.pizza_category,
    SUM(f.quantity) AS total_quantity_sold
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_category;

-- 11. Top 5 pizza by Revenue
SELECT 
    TOP 5 p.pizza_name,
    SUM(f.total_price) AS total_revenue
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_revenue DESC;

-- 12. Bottom 5 pizza by Revenue
SELECT
    TOP 5 p.pizza_name,
    SUM(f.total_price) AS total_revenue
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_revenue ASC;

-- 13. Top 5 pizza by quantity 
SELECT
    TOP 5 p.pizza_name,
    SUM(f.quantity) AS quantity
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY quantity DESC;

-- 14. Bottom 5 pizza by quantity 
SELECT
    TOP 5 p.pizza_name,
    SUM(f.quantity) AS quantity
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY quantity ASC;

-- 15.Top 5 Pizzas By Total Orders
SELECT 
    TOP 5 p.pizza_name,
    COUNT(DISTINCT order_id) AS total_orders
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_orders DESC;

-- 16.Bottom 5 Pizzas By Total Orders
SELECT 
    TOP 5 p.pizza_name,
    COUNT(DISTINCT order_id) AS total_orders
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_orders ASC;

-- 17 Busiest daypart of the week 
SELECT
    t.daypart,
    COUNT(DISTINCT f.order_id) AS total_orders,
    SUM(total_price) AS total_revenue
FROM dbo.DimTime t
JOIN dbo.FactOrders f
ON t.time_id = f.time_id
GROUP BY t.daypart
ORDER BY total_orders DESC;