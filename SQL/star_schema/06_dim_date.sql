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