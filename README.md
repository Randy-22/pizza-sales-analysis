# Pizza Sales Analysis

End-to-end data analysis project using SQL Server and Power BI, covering
data ingestion, cleaning, star schema modeling, and interactive dashboard reporting.

---

## Tools Used

- **Microsoft SQL Server 2022** — data storage, transformation, and star schema modeling
- **Power BI Desktop** — data modeling, DAX measures, and dashboard reporting
- **SSMS (SQL Server Management Studio)** — query development and schema management

---

## Project Structure

```bash
pizza-sales-analysis/
│
├── data/
│   └── raw/
│       └── pizza_sales.csv           
│
├── sql/
│   ├── schema/
│   │   └── 01_create_staging.sql     
│   ├── transformations/
│   │   ├── 02_load_raw.sql           
│   │   ├── 03_cast_to_clean.sql      
│   │   └── 04_standardize.sql        
│   ├── star_schema/
│   │   ├── 05_dim_pizza.sql          
│   │   ├── 06_dim_date.sql           
│   │   ├── 07_dim_time.sql           
│   │   └── 08_fact_orders.sql        
│   └── queries/
│       └── kpi_benchmarks.sql        
│
├── powerbi/
│   └── pizza_sales_dashboard.pbix    
│
├── docs/
│   ├── metrics_documentation.md      
│   └── data_model.png                
│
├── .gitignore
└── README.md
```

---

## Pipeline Overview

```bash
pizza_sales.csv
      ↓
  staging_pizza_orders_raw    (BULK INSERT — all VARCHAR, no type enforcement)
      ↓
  staging_pizza_orders        (typed: INT, DATE, TIME, DECIMAL — cleaned and cast)
      ↓
  ┌─────────────┐  ┌──────────┐  ┌──────────┐
  │  DimPizza   │  │  DimDate │  │  DimTime │
  └──────┬──────┘  └────┬─────┘  └────┬─────┘
         │              │              │
         └──────────────┴──────────────┘
                        │
                   FactOrders
                        │
                   Power BI
          (relationships, DAX measures, dashboard)
```

1. Raw CSV loaded into SQL Server via SSMS Import Flat File into an all-VARCHAR staging table — avoids type-mismatch errors during ingestion.
2. Data cast to correct types (`DATE`, `TIME(0)`, `DECIMAL(10,2)`, `INT`) and inserted into a typed staging table.
3. Data standardized — pizza size labels expanded from single letters (S, M, L, XL, XXL) to full words (Regular, Medium, Large, Extra Large, XX Large).
4. Star schema built from the typed staging table: `DimPizza`, `DimDate`, `DimTime`, and `FactOrders`.
5. Power BI connected directly to SQL Server. Relationships set manually in Model view (Many-to-One, single direction, fact → dimension).
6. DAX measures built and validated against SQL benchmark queries before publishing.

---

## Dashboard Preview

### Overview

![Pizza Sales Dashboard](docs/Overview%20-%20Pizza%20-%20Power%20BI.png)

### Product Performance

![Pizza Sales Dashboard](docs/Product%20Performance%20-%20Pizza%20-%20Power%20BI.png)

---

## Data Model

![Data Model](docs/data_model.png)

| Table      | Type      | Rows    | Description                               |
|------------|-----------|---------|-------------------------------------------|
| FactOrders | Fact      | 48,620  | One row per pizza order line              |
| DimPizza   | Dimension | 91      | Unique pizza + size combinations          |
| DimDate    | Dimension | 365     | One row per calendar day in the dataset   |
| DimTime    | Dimension | 16382   | Unique order times with daypart groupings |

---

## Key Metrics

| Metric               | Definition                                |
|----------------------|-------------------------------------------|
| Total Revenue        | `SUM(total_price)` across all order lines |
| Total Orders         | `DISTINCTCOUNT(order_id)` — not row count |
| Total Pizzas Sold    | `SUM(quantity)` across all order lines    |
| Avg Order Value      | Total Revenue ÷ Total Orders              |
| Avg Pizzas Per Order | Total Pizzas Sold ÷ Total Orders          |

---

## Key Findings

- **Best-selling pizza by quantity:** The Classic Deluxe Pizza
- **Top revenue-generating pizza:** The Thai Chicken Pizza
- **Busiest day of the week:** Friday
- **Busiest time of day:** Lunch
- **Highest-revenue category:** Classic
- **Most popular pizza size by revenue:** Large

---

## How to Run

### SQL Setup

1. Create a database in SQL Server Management Studio.
2. Run scripts in `sql/schema/`, `sql/transformations/`, and `sql/star_schema/` **in numbered order**.
3. Verify row counts and revenue totals match between `staging_pizza_orders` and `FactOrders`.
4. Run `sql/queries/kpi_benchmarks.sql` to generate benchmark values.

### Power BI

1. Open `powerbi/pizza_sales_dashboard.pbix` in Power BI Desktop.
2. Update the data source connection: **Home → Transform Data → Data Source Settings** → enter your SQL Server name and database.
3. Refresh the data.
4. Verify KPI card values match the SQL benchmark results.

---

## Data Source

Pizza sales dataset — Kaggle dataset [https://www.kaggle.com/datasets/nextmillionaire/pizza-sales-dataset?resource=download]

**Date range:** 2015 (full calendar year)
**Records:** ~48,620 order lines across ~21,350 distinct orders
