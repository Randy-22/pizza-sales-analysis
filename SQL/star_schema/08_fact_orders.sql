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