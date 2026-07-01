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