# Food Delivery Analysis (SQL)

A beginner-friendly SQL project that analyses orders from a food delivery app using SQLite.

> The dataset is **synthetic** (randomly generated for learning). Customers, restaurants and sales are not real.

## Objective
Answer business questions: which restaurants earn the most, what sells best, who spends more, and how revenue changes month by month.

## Database design
```mermaid
erDiagram
    customers ||--o{ orders : places
    restaurants ||--o{ orders : receives
    restaurants ||--o{ menu_items : offers
    orders ||--|{ order_items : contains
    menu_items ||--o{ order_items : appears_in
```

| Table | Rows | Columns |
|---|---|---|
| `customers` | 60 | customer_id, name, city, signup_date |
| `restaurants` | 8 | restaurant_id, name, cuisine, city |
| `menu_items` | 24 | item_id, restaurant_id, item_name, price |
| `orders` | 500 | order_id, customer_id, restaurant_id, order_date, status, rating |
| `order_items` | 988 | order_item_id, order_id, item_id, quantity, unit_price |

## Project structure
```
food-delivery-sql-project/
├── data/                  CSV copy of every table
├── sql/
│   ├── 01_schema.sql      creates tables
│   ├── 02_insert_data.sql inserts data
│   └── 03_queries.sql     13 analysis queries
├── run.py                 builds the database and runs all queries
└── README.md
```

## How to run
Needs Python 3.8 or newer. No extra libraries.

```bash
python run.py
```

You can also open the generated `food_delivery.db` in [DB Browser for SQLite](https://sqlitebrowser.org/).

## Questions answered
| # | Question | SQL concept |
|---|---|---|
| 1 | List all customers from Delhi | WHERE |
| 2 | Five most expensive menu items | ORDER BY, LIMIT |
| 3 | Number of orders by status | GROUP BY, COUNT |
| 4 | Total revenue from delivered orders | JOIN, SUM |
| 5 | Revenue of each restaurant | 3-table JOIN |
| 6 | Top 5 best-selling items | JOIN, GROUP BY |
| 7 | Restaurants with average rating of 3.9 or more | HAVING, AVG |
| 8 | Customers who never ordered | LEFT JOIN |
| 9 | Monthly revenue | date functions |
| 10 | Top 10 customers who spent more than the average | CTE, subquery |
| 11 | Best-selling item in each restaurant | window function RANK |
| 12 | Running total of revenue by month | window function SUM OVER |
| 13 | Cancellation rate of each restaurant | CASE WHEN |

## Key findings
- Delivered orders: **445**, cancelled: **55**
- Total revenue: **₹325,482**
- Highest-earning restaurant: **Pizza Planet** (₹82,150)
- Best-selling item: **Chicken Biryani** (122 units)
- Best month: **2026-05** (₹41,132)

## Design notes
- `unit_price` is saved in `order_items`, so old bills stay correct if menu prices change.
- Revenue counts only `Delivered` orders.
- `rating` is `NULL` when the customer did not rate; `AVG` ignores `NULL`.

## Future improvements
- Add delivery partner and payment tables
- Add indexes and compare query plans
- Build a dashboard on top of the database
