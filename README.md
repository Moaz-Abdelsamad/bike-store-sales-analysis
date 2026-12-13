# Bike Store Sales Analysis

![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927?logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)
![Power Query](https://img.shields.io/badge/Power%20Query-Data%20Prep-217346)
![NTI](https://img.shields.io/badge/NTI-Course%20Project-1f6feb)

An interactive three-page Power BI dashboard over a bike retailer's sales data, backed by 22 SQL answers written against the same schema.

---

## Overview

This is the final project of the **NTI (National Telecommunication Institute)** data analysis course. The brief asked for two things: a set of SQL answers over a nine-table bike store database, and an interactive Power BI dashboard with three pages connected by a navigation system.

The dashboard is built for a decision maker, not for an analyst reading rows. Each page answers a different question: **how are sales doing**, **which store is carrying the business**, and **what is happening at the order level**.

## The data

Nine CSV files describing a fictional bike retailer trading from 2016 to 2018.

| Table | Rows | What it holds |
|---|---:|---|
| `orders` | 1,615 | One row per order: customer, store, staff, status, dates |
| `order_items` | 4,722 | One row per product line inside an order, with price and discount |
| `customers` | 1,445 | Name, contact, address |
| `products` | 321 | Product, brand, category, model year, list price |
| `stocks` | 939 | Quantity of a product in a given store |
| `staffs` | 10 | Staff member and the store they work at |
| `stores` | 3 | Store name and location |
| `brands` | 9 | Brand names |
| `categories` | 7 | Product categories |

Order status is stored as a code: `1` Pending, `2` Processing, `3` Rejected, `4` Completed.

**Revenue rule used throughout:** `quantity × list_price × (1 − discount)`.

## Tools

| Tool | Used for |
|---|---|
| SQL Server | Schema, the 22 queries, a scalar function and two stored procedures |
| Power Query | Shaping and loading the CSVs |
| Power BI | Data model, measures, and the three-page report |

## Repository structure

```
bike-store-sales-analysis/
├── README.md
├── Bike Store.pbix          # the Power BI report
├── data/                    # the nine source CSVs
├── screenshots/             # one image per dashboard page
├── sql/
│   └── answers.sql          # the 22 questions, answered
└── docs/
    └── project-brief.pdf    # the original brief
```

## The dashboard

Three pages, linked by a top navigation bar so a reader can move between them without going back to a menu.

### 1. Sales overview

![Sales overview](screenshots/01-sales-overview.png)

Headline numbers, sales split by brand and category, the biggest customers, and the order mix by category.

### 2. Store analysis

![Store analysis](screenshots/02-store-analysis.png)

Store selector at the top, then the staff hierarchy per store, quantity sold per store by year, the monthly sales curve, and each store's share of total sales.

### 3. Orders

![Orders](screenshots/03-orders.png)

Order volume by month, orders per brand and per store, order load per staff member, and the order status split.

## Key findings

| Finding | Value |
|---|---|
| Best-selling category | Cruisers Bicycles, 2,063 units |
| Best-selling product | Surly Ice Cream Truck Frameset, 167 units |
| Top customer by spend | Sharyn Hopkins, $34,807.94 |
| Busiest store by units | Baldwin Bikes, 4,779 units, then Santa Cruz Bikes 1,516 and Rowlett Bikes 783 |
| Order status mix | 1,445 completed, 63 processing, 62 pending, 45 rejected |
| Customers | 1,445, every one of them has ordered at least once |
| Products never sold | 14 of 321 |
| Products out of stock everywhere | 8 |

## SQL

All 22 questions from the brief are answered in [`sql/answers.sql`](sql/answers.sql), written for SQL Server and run against the tables in `data/`.

<details>
<summary><strong>What the 22 questions cover</strong> (click to expand)</summary>

| # | Question |
|---:|---|
| 1 | Every customer with their orders, status and dates |
| 2 | Total orders placed by each customer |
| 3 | Total sales per product |
| 4 | Products currently out of stock |
| 5 | Most popular category by units sold |
| 6 | Completed orders with customer details and order total |
| 7 | Staff members and the store they work for |
| 8 | Average list price per brand |
| 9 | Top 3 customers by amount spent |
| 10 | Order count per status |
| 11 | Customers with more than 2 orders |
| 12 | Units sold per store |
| 13 | Top 5 best-selling products |
| 14 | Total discount applied to each order |
| 15 | Products that were never sold |
| 16 | Function returning total sales for a product |
| 17 | Procedure updating a product's stock in a store |
| 18 | Procedure returning a customer's orders with totals |
| 19 | Cumulative sales per product, ordered by sales |
| 20 | Running order count per customer, by order date |
| 21 | Rolling 7-day sales per product |
| 22 | Year-to-date sales per product |

</details>

The screenshots in `screenshots/` show the finished report without needing Power BI installed.
