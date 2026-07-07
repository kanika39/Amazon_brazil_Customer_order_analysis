# Amazon Brazil Data Analysis — SQL Milestone Project

Identifying Trends and Customer Behaviour for the Indian Market

## 📌 Project Background

Amazon has achieved significant success across global markets including the US, Europe, and Asia. In Brazil, the platform connects small and medium businesses with millions of customers and has become a key player in the region's e-commerce ecosystem. Given the structural similarities between Brazil and India — large populations and highly diverse consumer bases — there is a clear opportunity for Amazon India to learn from and replicate this success.

As a data analyst project, this repository analyses historical order, customer, product, seller, and payment data from Amazon Brazil to surface patterns that can inform strategy in the Indian market.

## 🎯 Objective

Study customer demographics, purchasing behaviour, regional trends, product performance, seller performance, and payment preferences using Amazon Brazil's transactional data, in order to:

- Understand customer demographics and purchase patterns
- Evaluate regional trends and customer density
- Track order lifecycles, product preferences, and seller performance
- Analyse payment preferences and transaction details

## 🛠️ Tools & Environment

| Tool | Purpose |
|---|---|
| PostgreSQL | Database engine |
| pgAdmin | Query execution & management |
| Microsoft Excel | Charting for Analysis III |

- **Database:** `amazon_analysis`
- **Schema:** `amazon_brazil`
- Data imported from CSV exports using pgAdmin's Import/Export tool

## 🗂️ Dataset & Schema Overview

| Table | Purpose |
|---|---|
| `customers` | Customer identifiers and location data |
| `orders` | Order-level details such as status and timestamps |
| `order_items` | Line-item detail for each order: price, seller, shipping |
| `product` | Product specifications (category, size, weight) |
| `seller` | Seller identifiers and location |
| `payments` | Transaction details: payment type and value |

## 📁 Repository Structure

```
├── amazon_questions.sql                       # All SQL queries (Analysis I, II, III)
├── Amazon_Brazil_SQL_Analysis_Report.pdf      # Full report with query outputs & business analysis
└── README.md
```

## 📊 Analysis Breakdown

### Analysis I — Foundational SQL Queries
Basic filtering, aggregation, and statistical queries on payments and products.
1. Rounded average payment value by payment type
2. Percentage distribution of orders by payment type
3. Products priced 100–500 BRL containing "Smart" in category name
4. Top 3 months by total sales value
5. Product categories with price variation > 500 BRL
6. Payment types ranked by transaction consistency (standard deviation)
7. Products with missing/incomplete category names

### Analysis II — Joins, Segmentation & Temporary Tables
Multi-table joins, customer segmentation, and revenue analysis by category.
1. Payment type popularity across order value segments (low/medium/high)
2. Min, max, and average price per product category
3. Customers with more than one order
4. Customer segmentation — New / Returning / Loyal (via CTE)
5. Top 5 revenue-generating product categories

### Analysis III — Subqueries, CTEs & Window Functions
Seasonal analysis, recursive CTEs, ranking, and month-over-month growth.
1. Total sales by season (Spring/Summer/Autumn/Winter)
2. Products with sales volume above overall average
3. Monthly revenue trend analysis (2018)
4. Loyalty segmentation — Occasional / Regular / Loyal
5. Top 20 customers ranked by average order value
6. Cumulative monthly sales per product (window functions)
7. Month-over-month growth rate by payment method (2018)

## 🔑 Key Insights

- **Credit card dominates**, accounting for ~74% of all orders, followed by boleto (~19%)
- **Retention is a major challenge:** ~99.8% of ~98K customers are one-time/occasional buyers; only ~0.2% qualify as Regular or Loyal
- **Revenue is volume-driven, not price-driven** — everyday categories like beauty & health, home essentials, and lifestyle products outperform high-ticket electronics in total revenue
- **Vouchers show the most consistent transaction amounts** (lowest standard deviation), while debit/credit cards show the widest spending variance
- **Spring and Summer (Brazil's Southern Hemisphere calendar) are peak sales seasons**, aligning with year-end and holiday shopping
- A small cluster of **top 20 customers** show significantly higher average order values, highlighting an opportunity for a tiered VIP rewards program

## 💡 Strategic Recommendations for Amazon India

- Prioritize retention infrastructure (loyalty tiers, re-engagement campaigns) from day one, rather than over-indexing on acquisition
- Invest in high-frequency, everyday categories (beauty, home, lifestyle) as the core revenue engine
- Offer EMI/BNPL and premium financing options for high-value electronics purchases
- Time promotional campaigns around India's festival calendar (Diwali, Raksha Bandhan) to mirror Brazil's holiday-driven seasonal spikes
- Build a two-tier VIP rewards program for top-value customers

## 🚀 How to Run

1. Set up PostgreSQL and create a database (e.g., `amazon_analysis`)
2. Import the Amazon Brazil e-commerce dataset (customers, orders, order_items, product, seller, payments) into schema `amazon_brazil`
3. Run `set search_path to amazon_brazil;`
4. Execute queries from `amazon_questions.sql` sequentially in pgAdmin or any PostgreSQL client

## 👤 Author

**Kanika Gupta**
Data Analytics Course (NextLeap) — SQL Milestone Project

---
*This project uses a public Olist/Amazon Brazil-style e-commerce dataset for educational purposes and demonstrates SQL skills including joins, aggregations, CTEs, subqueries, and window functions.*
