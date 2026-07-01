-- insert in data
insert into dbo.staging_pizza_orders (
    order_id,
    pizza_name_id,
    quantity,
    order_date,
    order_time,
    unit_price,
    total_price,
    pizza_size,
    pizza_category,
    pizza_ingredients,
    pizza_name
)
select cast(order_id as int),
    pizza_name_id,
    cast(quantity as int),
    try_convert(
        date,
        order_date,
        103
    ),
    cast(order_time as time(0)),
    cast(unit_price as decimal(10,
        2)),
    cast(total_price as decimal(10,
        2)),
    pizza_size,
    pizza_category,
    pizza_ingredients,
    pizza_name
from dbo.staging_pizza_orders_raws;