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