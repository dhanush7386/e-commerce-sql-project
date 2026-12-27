# e-commerce-sql-project

MySQL analysis on a year of fake online store orders (2025) to see where sales come from, who keeps buying, and which months spike. Made for practice, not real company data.

## Tables

- `customers` (200 rows) - name, city, state, signup date
- `products` (30 rows) - name, category, price
- `orders` (1,000 rows) - customer, date, status
- `order_items` (1,611 rows) - order, product, qty, unit price
- `payments` (912 rows) - one per non-cancelled order

`customers -> orders -> order_items <- products` and `orders -> payments`

## Findings

Only counting delivered orders for revenue.

- Revenue: ₹19,20,378 across 870 delivered orders (₹2,207.33 avg)
- Electronics brought in 39.8% of revenue (₹7,64,292), with Smart Watch on top at ₹2,72,922
- Oct (₹2,93,924) and Nov (₹2,83,186) made up 30.1% of the year
- UPI handled 48.6% of delivered orders (423 of 870)
- Cancelled: 88 (8.8%), Returned: 42 (4.2%)
- 170 of 187 delivered buyers (90.9%) ordered more than once
- 11 customers never ordered; 2 more only had cancelled orders

## Ideas from the data

- Keep extra Electronics stock before October
- Try a first-order discount for the 11 signups who haven't bought
- Start saving cancel/return reasons in the table

## Files

- `01_schema.sql` - creates `sales_analysis` with keys, checks, and an index
- `02_data.sql` - sample 2025 data
- `03_analysis.sql` - 12 analysis queries (joins, CTEs, CASE, LAG, RANK)

## Running it

Needs MySQL 8.0+ (8.0.16+ for `CHECK` constraints). Run `01_schema.sql`, then `02_data.sql`, then run the queries in `03_analysis.sql` one by one.

## Results

<img width="903" height="1305" alt="project_results" src="https://github.com/user-attachments/assets/70cbc89d-4210-429f-9fe2-9bfc7cc5a724" />
