# Pizza Sales — Metrics Documentation

Definitions and source queries for every KPI used in the Pizza Sales dashboard. This is the single source of truth for what each number means and how it's calculated — if a metric is ever in question, this is where to check.

**Data source:** `FactOrders`, `DimPizza`, `DimDate`, `DimTime` (SQL Server)
**Last updated:** 21-06-2026
**Owner:** Randy Sekyere

---

## Revenue Metrics

### 1. Total Revenue

Sum of `total_price` across all order lines. The core top-line metric for the business.

```sql
SELECT 
    SUM(total_price) AS total_revenue 
FROM dbo.FactOrders;
```

**Result:** `$817860.05`

---

### 2. Average Order Value

Total revenue divided by the number of distinct orders. Indicates how much a typical customer spends per visit.

```sql
SELECT 
    SUM(total_sales) / COUNT(DISTINCT order_id) AS average_order
FROM FactOrders;
```

**Results:** `$38.307262`

---

## Order & Volume Metrics

### 3. Total Pizzas Sold

Sum of `quantity` across all lines

```sql
SELECT 
    SUM(quantity) AS total_number_sold
FROM FactOrders;
```

**Results:** `49574`

---

### 4. Total Orders

Count of total number of distinct orders. Indicates the total number of orders per a customer

```sql
SELECT 
    COUNT(DISTINCT order_id) AS total_orders
FROM FactOrders;
```

**Results:** `21350`

---

### 5. Average Pizzas Per Order

Gives the average number of pizza per order

```sql
SELECT 
    CAST(CAST(SUM(quantity) AS DECIMAL(10, 2)) / COUNT(DISTINCT order_id) AS DECIMAL(10, 2)) AS average_pizza_order_value
FROM FactOrders;
```

**Results:** `2.32`

---

### 6. Daily Trend for Total Orders

Group Orders by days of the week. Indicates the days pizzas were sold most.

```sql
SELECT 
    d.day_name, COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.DimDate d
JOIN dbo.FactOrders f
ON d.date_id = f.date_id
GROUP BY d.day_name;
```

**Results:**

| Day Name | Total Orders |
|----------|--------------|
|Saturday  | 3158         |
|Wednesday | 3024         |
|Monday    | 2794         |
|Sunday    | 2624         |
|Friday    | 3538         |
|Thursday  | 3239         |
|Tuesday   |2973          |

---

### 7. Monthly Trend of Total Orders

Group Orders by Month of the year. Indicates month pizzas was sold most.

```sql
SELECT 
    d.Month_name, COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.DimDate d
JOIN dbo.FactOrders f
ON d.date_id = f.date_id
GROUP BY d.Month_name;
```

**Results:**

| Month Name | Total Orders |
|------------|--------------|
|February    | 1685         |
|June        | 1773         |
|August      | 1841         |
|April       | 1799         |
|May         | 1853         |
|December    | 1680         |
|January     | 1845         |
|September   | 1661         |
|October     | 1646         |
|July        | 1935         |
|November    | 1792         |
|March       | 1840         |

---

### 8.Percentage of Sales by Pizza Category

Group pizza by revenue and percentage of sales in total revenue

```sql
SELECT 
    p.pizza_category,
    CAST(SUM(f.total_price) AS DECIMAL(10, 2)) AS total_revenue,
    CAST(SUM(f.total_price) * 100 / (SELECT SUM(total_price) FROM dbo.FactOrders) AS DECIMAL(10, 2)) AS Percentage
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_category;
```

**Results:**

| Pizza Category | Total Revenue | Percentage |
|----------------|---------------|------------|
|Chicken         | 195919.50     | 23.96      |
|Classic         | 220053.10     | 26.91      |
|Supreme         | 208197.00     |25.46       |
|Veggie          | 193690.45     | 23.68      |

---

### 9. Percentage of Sales by Pizza Size

Group pizza sales by size. Indicates the pizza size with the largest revenue.

```sql
SELECT 
    p.pizza_size,
    CAST(SUM(f.total_price) * 100 / (SELECT SUM(total_price) FROM dbo.FactOrders) AS DECIMAL(10, 2)) AS Percentage
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_size
ORDER BY Percentage DESC;
```

**Results:**

| Pizza Category | Total Revenue |
|----------------|---------------|
| Large          | 45.89         |
| Medium         | 30.49         |
| Regular        | 21.77         |
| Extra Large    | 1.72          |
| XX Large       | 0.12          |

---

## Product Performance

### 10. Total Pizza Sold by Categories

Total Number of pizza sold by categories.

```sql
SELECT
    p.pizza_category,
    SUM(f.quantity) AS total_quantity_sold
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_category;
```

**Results:**

| Pizza Category | Total_quantity_sold |
|----------------|---------------------|
|Chicken         | 11050               |
|Classic         | 14888               |
|Supreme         | 11987               |
|Veggie          | 11649               |

---

### 11. Top 5 pizza sold

Sum of `total price` grouped by Top 5 pizza sold.

```sql
SELECT 
    TOP 5 p.pizza_name,
    SUM(f.total_price) AS total_revenue
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_revenue DESC;
```

**Results:**

| Pizza Name                 | Total_revenue       |
|----------------------------|---------------------|
|The Thai Chicken Pizza      | 43434.25            |
|The Barbecue Chicken Pizza  | 42768.00            |
|The California Chicken Pizza| 41409.50            |
|The Classic Deluxe Pizza    | 38180.50            |
|The Spicy Italian Pizza     | 34831.25            |

---

### 12. Bottom 5 pizza sold

Sum of `total price` grouped by Bottom 5 pizza sold.

```sql
SELECT 
    TOP 5 p.pizza_name,
    SUM(f.total_price) AS total_revenue
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_revenue ASC;
```

**Results:**

| Pizza Name                 | Total_revenue       |
|----------------------------|---------------------|
|The Brie Carre Pizza        | 11588.50            |
|The Green Garden Pizza      | 13955.75            |
|The Spinach Supreme Pizza   | 15277.75            |
|The Mediterranean Pizza     | 15360.50            |
|The Spinach Pesto Pizza     | 15596.00            |

---

### 13. Top 5 pizzas by quantities

Count of top 5 pizza sold by quantity. Indicates which pizza is bought the most

```sql
SELECT
    TOP 5 p.pizza_name,
    SUM(f.quantity) AS quantity
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY quantity DESC;
```

**Results:**

| Pizza Name                 | Total_quantity_sold |
|----------------------------|---------------------|
|The Classic Deluxe Pizza    | 2453                |
|The Barbecue Chicken Pizza  | 2432                |
|The Hawaiian Pizza          | 2422                |
|The Pepperoni Pizza         | 2418                |
|The Thai Chicken Pizza      | 2371                |

---

### 14. Bottom 5 pizzas by quantities

Count of bottom 5 pizza sold by quantity. Indicates which pizza is bought the most

```sql
SELECT
    TOP 5 p.pizza_name,
    SUM(f.quantity) AS quantity
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY quantity DESC;
```

**Results:**

| Pizza Name                 | Total_quantity_sold |
|----------------------------|---------------------|
|The Brie Carre Pizza        | 490                 |
|The Mediterranean Pizza     | 934                 |
|The Calabrese Pizza         | 937                 |
|The Spinach Supreme Pizza   | 950                 |
|The Soppressata Pizza       | 961                 |

---

### 15. Top 5 pizzas By Total Orders

Count of bottom total number of pizza based on orders. show the pizza that is been ordered often

```sql
SELECT 
    TOP 5 p.pizza_name,
    COUNT(DISTINCT order_id) AS total_orders
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_orders DESC;
```

**Results:**

| Pizza Name                 | Total_orders |
|----------------------------|--------------|
|The Classic Deluxe Pizza    | 2329         |
|The Hawaiian Pizza          | 2280         |
|The Pepperoni Pizza         | 2278         |
|The Barbecue Chicken Pizza  | 2273         |
|The Thai Chicken Pizza      | 2225         |

---

### 16. Bottom 5 pizzas By Total Orders

Count of bottom total number of pizza based on orders. show the pizza that is been ordered often

```sql
SELECT 
    TOP 5 p.pizza_name,
    COUNT(DISTINCT order_id) AS total_orders
FROM dbo.DimPizza p
JOIN dbo.FactOrders f
ON p.pizza_id = f.pizza_id
GROUP BY p.pizza_name
ORDER BY total_orders DESC;
```

**Results:**

| Pizza Name                 | Total_orders |
|----------------------------|--------------|
|The Brie Carre Pizza        | 480          |
|The Mediterranean Pizza     | 912          |
|The Calabrese Pizza         | 918          |
|The Spinach Supreme Pizza   | 918          |
|The Chicken Pesto Pizza     | 938          |

---

## Timing Patterns

### Busiest Day of Week

Order count and revenue per day of the week, across the full dataset.

```sql
SELECT
    d.day_name,
    COUNT(DISTINCT f.order_id) AS total_orders,
    SUM(total_price) AS total_revenue
FROM dbo.DimDate d
JOIN dbo.FactOrders f
ON d.date_id = f.date_id
GROUP BY d.day_name
ORDER BY total_orders DESC;
```

**Results:**

| Day name     | Total_orders | Total Revenue|
|--------------|--------------|--------------|
|Friday        | 3538         | 136073.90    |
|Thursday      | 3239         | 123528.50    |
|Saturday      | 3158         | 123182.40    |
|Wednesday     | 3024         | 114408.40    |
|Tuesday       | 2973         | 114133.80    |
|Monday        | 2794         | 107329.55    |
|Sunday        | 2624         | 99203.50     |

---

### Busiest Daypart

Order count and revenue by time-of-day bucket (Breakfast, Lunch, Afternoon, Dinner, Late Night).

```sql
SELECT
    t.daypart,
    COUNT(DISTINCT f.order_id) AS total_orders,
    SUM(total_price) AS total_revenue
FROM dbo.DimTime t
JOIN dbo.FactOrders f
ON t.time_id = f.time_id
GROUP BY t.daypart
ORDER BY total_orders DESC;
```

**Results:**

| Day Part     | Total_orders | Total Revenue|
|--------------|--------------|--------------|
| Lunch        | 7678         | 322080.80    |
| Dinner       | 7248         | 262170.95    |
| Afternoon    | 5724         | 209285.15    |
| Late Night   | 691          | 23936.50     |
| Breakfast    | 9            | 386.65       |

---
