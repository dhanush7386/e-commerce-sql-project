<img width="903" height="1305" alt="project_results" src="https://github.com/user-attachments/assets/70cbc89d-4210-429f-9fe2-9bfc7cc5a724" />
[README (1).md](https://github.com/user-attachments/files/36891618/README.1.md)
# e-commerce-sql-proj# E-Commerce Sales Analysis (SQL)

Analysis of one year (2025) of online store orders using MySQL.
The goal is to find where revenue comes from, who the best customers are and how sales change by month.

> The dataset is **synthetic** (generated for practice). It is not data from a real company.

## Dataset
| Table | Rows | What it holds |
|---|---|---|
| customers | 200 | name, city, state, signup date |
| products | 30 | name, category, price |
| orders | 1,000 | customer, date, status |
| order_items | 1,611 | products and quantity in each order |
| payments | one per non-cancelled order | method, amount, date |

`customers → orders → order_items ← products`, and `orders → payments`

## Key findings
Revenue counts **delivered** orders only.

- Total revenue was ₹19.2 lakh from 870 delivered orders (average order ₹2,207).
- Electronics is the largest category, with about 40% of revenue.
- October and November together brought about 30% of the year's revenue.
- UPI was used for about 49% of delivered orders.
- 13% of orders were cancelled (8.8%) or returned (4.2%).
- 11 customers signed up but never ordered.

## Suggestions
- Stock up on top Electronics items before October.
- Send a first-order offer to customers who have not bought yet.
- Record a reason for every cancellation and return, so the causes can be studied.

## SQL used
Joins (including LEFT JOIN), GROUP BY, aggregate functions, subquery, CASE, CTEs, and window functions (LAG, RANK).

## How to run
1. Open MySQL Workbench and connect to your server (MySQL 8.0 or later).
2. Open `01_schema.sql` and run the whole file. It creates the `sales_analysis` database.
3. Open `02_data.sql` and run it to load the data.
4. Open `03_analysis.sql` and run the queries one at a time (Ctrl + Enter).
ect
