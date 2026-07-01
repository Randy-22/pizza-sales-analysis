-- create staging table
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

-- create new table with the staging_pizza_orders
DROP TABLE IF EXISTS dbo.staging_pizza_orders;

create table dbo.staging_pizza_orders (
    pizza_id          int,
    order_id          int,
    pizza_name_id     varchar(50),
    quantity          int,
    order_date        date,
    order_time        time(0),
    unit_price        decimal(10,2),
    total_price       decimal(10,2),
    pizza_size        varchar(20),
    pizza_category    varchar(50),
    pizza_ingredients varchar(500),
    pizza_name        varchar(200)
);