update dbo.staging_pizza_orders
set
pizza_size =
    case trim(upper(pizza_size))
        when 'S'   then 'Regular'
        when 'M'   then 'Medium'
        when 'L'   then 'Large'
        when 'XL'  then 'Extra Large'
        when 'XXL' then 'XX Large'
        else
        pizza_size
    end;