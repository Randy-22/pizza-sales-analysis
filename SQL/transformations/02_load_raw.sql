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