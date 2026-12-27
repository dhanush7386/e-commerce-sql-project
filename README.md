# E-commerce sales analysis (SQL)

MySQL analysis of a year of synthetic online store orders (January–December 2025). The queries track where revenue comes from, who buys most often, and how monthly sales move across the year. This dataset was generated for practice and does not come from a real company.

## Dataset

| Table | Rows | Columns |
| --- | ---: | --- |
| `customers` | 200 | name, city, state, signup date |
| `products` | 30 | name, category, price |
| `orders` | 1,000 | customer, order date, status |
| `order_items` | 1,611 | order, product, quantity, unit price |
| `payments` | 912 | one row per non-cancelled order (method, amount, date) |

Relationships: `customers -> orders -> order_items <- products` and `orders -> payments`.

## Key findings

Revenue counts delivered orders only.

- Total revenue was ₹19,20,378 across 870 delivered orders (₹2,207.33 average order value).
- Electronics made up 39.8% of revenue (₹7,64,292), led by Smart Watch at ₹2,72,922.
- October (₹2,93,924) and November (₹2,83,186) brought in 30.1% of annual revenue.
- UPI accounted for 48.6% of delivered orders (423 of 870).
- 13.0% of orders were cancelled (88, 8.8%) or returned (42, 4.2%).
- 170 of the 187 buyers with delivered orders (90.9%) ordered more than once.
- 11 of the 200 customers never placed an order; 2 others placed orders that were cancelled.

## Next steps

- Increase stock on top Electronics items ahead of October.
- Test a first-order offer for the 11 signups with no orders yet.
- Record a reason for every cancellation and return so future queries can show why orders drop off.

## Files

- `01_schema.sql`: drops and recreates `sales_analysis` with keys, `CHECK` constraints, and an index on order status and date.
- `02_data.sql`: inserts the synthetic 2025 dataset.
- `03_analysis.sql`: 12 MySQL 8.0 queries covering revenue, order status, customers, payments, monthly trends, and category leaders (joins, `LEFT JOIN`, CTEs, `CASE`, and window functions `LAG` and `RANK`).

## How to run

1. Open MySQL Workbench and connect to a MySQL 8.0 server (8.0.16 or newer enforces the `CHECK` constraints).
2. Run `01_schema.sql` to create the `sales_analysis` database and tables.
3. Run `02_data.sql` to load the rows.
4. Open `03_analysis.sql` and run individual queries (`Ctrl + Enter`).

## Results

<img width="903" height="1305" alt="project_results" src="https://github.com/user-attachments/assets/70cbc89d-4210-429f-9fe2-9bfc7cc5a724" />
