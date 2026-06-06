# 🛒 Olist Brazilian E-Commerce — SQL Case Study

<p align="center">
  <img src="https://img.shields.io/badge/SQL-PostgreSQL-blue?style=for-the-badge&logo=postgresql" />
  <img src="https://img.shields.io/badge/Domain-E--Commerce-orange?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Level-Advanced-red?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Dataset-Kaggle%20Olist-green?style=for-the-badge" />
</p>

---

## 📌 Project Background

**Olist** is the largest department store in Brazilian marketplaces, connecting small businesses across Brazil to major e-commerce channels. This case study analyzes **100,000+ real orders** placed between 2016–2018 across multiple product categories and states.

As a **Data Scientist / Analyst**, I was given this dataset and tasked with answering real business questions that Olist's leadership team would care about — covering customer behavior, seller performance, logistics, payments, and revenue growth.

> 💡 **This mirrors a real DS interview take-home case study.** Each section starts with a business problem, followed by the SQL solution and the insight derived.

---

## 🎯 Business Problems Tackled

| # | Business Problem | Technique Used |
|---|---|---|
| 1 | Who are our most valuable customers and are we retaining them? | RFM Segmentation, Cohort Analysis |
| 2 | Which sellers are driving revenue vs. creating risk? | Aggregations, Window Functions, RANK |
| 3 | Why are deliveries getting delayed and what is the impact? | Date functions, CASE WHEN, Correlation |
| 4 | What payment patterns reveal hidden revenue opportunities? | CTEs, GROUP BY ROLLUP, Subqueries |
| 5 | Which product categories are growing or declining? | LAG/LEAD, YoY growth, Running Totals |
| 6 | Can we predict churn using SQL-engineered features? | Feature Engineering, Window Functions |
| 7 | What does our review score data tell us about operations? | NTILE, correlated subqueries, self-joins |

---

## 🗄️ Dataset Overview

**Source:** [Kaggle — Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

### Schema (9 tables, real relational data)

```
customers ──< orders ──< order_items >── products >── product_category_name_translation
                │              └──────────────────── sellers
                ├──< order_payments
                └──< order_reviews
                     geolocation (lat/lng per zip code)
```

| Table | Rows (approx) | Key Fields |
|---|---|---|
| `olist_customers` | 99,441 | customer_id, city, state |
| `olist_orders` | 99,441 | order_id, status, purchase/delivery timestamps |
| `olist_order_items` | 112,650 | order_id, product_id, seller_id, price, freight |
| `olist_order_payments` | 103,886 | order_id, payment_type, installments, value |
| `olist_order_reviews` | 100,000 | order_id, review_score, comment |
| `olist_products` | 32,951 | product_id, category, weight, dimensions |
| `olist_sellers` | 3,095 | seller_id, city, state |
| `product_category_name_translation` | 71 | category name (PT → EN) |
| `olist_geolocation` | 1,000,163 | zip_code, lat, lng, city, state |

---

## 📁 Repository Structure

```
olist-ecommerce-casestudy/
│
├── README.md                          ← You are here
│
├── data/
│   └── data_dictionary.md             ← Field-by-field description of all tables
│
├── sql/
│   ├── 01_setup/
│   │   ├── 01_create_schema.sql       ← Full table definitions with constraints
│   │   └── 02_data_quality_checks.sql ← Null audits, duplicate detection
│   │
│   ├── 02_exploration/
│   │   └── 01_eda.sql                 ← Dataset overview, distributions, sanity checks
│   │
│   ├── 03_customer_analysis/
│   │   ├── 01_rfm_segmentation.sql    ← Recency, Frequency, Monetary scoring
│   │   ├── 02_cohort_retention.sql    ← Monthly cohort retention heatmap
│   │   └── 03_churn_features.sql      ← SQL feature engineering for churn model
│   │
│   ├── 04_seller_analysis/
│   │   ├── 01_seller_performance.sql  ← Revenue, fulfillment, review scores per seller
│   │   └── 02_seller_risk_flags.sql   ← Identify underperforming/risky sellers
│   │
│   ├── 05_delivery_logistics/
│   │   ├── 01_delivery_time_analysis.sql  ← Estimated vs actual delivery gaps
│   │   └── 02_delay_impact.sql            ← Do delays hurt review scores?
│   │
│   ├── 06_payment_analysis/
│   │   └── 01_payment_patterns.sql    ← Payment types, installments, revenue
│   │
│   └── 07_advanced_analytics/
│       ├── 01_product_trends.sql      ← Category YoY growth with LAG()
│       ├── 02_review_score_analysis.sql ← NPS proxy, score distributions
│       └── 03_executive_dashboard.sql ← All KPIs in one place
│
└── insights/
    └── key_findings.md                ← Business insights from every analysis
```

---

## 🔑 Key Findings Summary

> Full findings with supporting queries in [`insights/key_findings.md`](insights/key_findings.md)

- 📊 **97% of customers ordered only once** — retention is the #1 business risk
- 🏆 **Top 5% of sellers account for ~40% of total revenue** — heavy seller concentration
- 🚚 **Deliveries from SP → non-SP states take 2.3x longer** — logistics bottleneck identified
- ⭐ **Orders with delivery delays have 1.8 lower avg review score** — delay directly hurts NPS
- 💳 **Credit card installment orders have 22% higher AOV** — installment drives bigger purchases
- 📉 **"Bed & Bath" category declined 34% YoY** — category strategy review needed
- 🔮 **Customers with gap > 120 days after first order = 89% churn rate** — threshold for re-engagement

---

## 🛠️ How to Run This Project

### Option A — PostgreSQL (recommended)
```bash
# 1. Download dataset from Kaggle (link above)
# 2. Create your database
createdb olist_db

# 3. Run setup scripts in order
psql -d olist_db -f sql/01_setup/01_create_schema.sql

# 4. Import CSVs (example for one table)
psql -d olist_db -c "\COPY olist_customers FROM 'olist_customers_dataset.csv' CSV HEADER"

# 5. Run analysis scripts in any order
psql -d olist_db -f sql/03_customer_analysis/01_rfm_segmentation.sql
```

### Option B — Google BigQuery (free tier)
- Upload CSVs directly to BigQuery sandbox
- All queries are BigQuery-compatible with minor date function adjustments noted inline

### Option C — SQLite (quickest setup)
```python
import pandas as pd, sqlite3
conn = sqlite3.connect('olist.db')
pd.read_csv('olist_orders_dataset.csv').to_sql('olist_orders', conn)
# repeat for all tables, then run queries
```

---

## 🧠 SQL Concepts Demonstrated

| Concept | Files |
|---|---|
| CTEs (Common Table Expressions) | rfm_segmentation, cohort_retention, product_trends |
| Window Functions (RANK, LAG, NTILE, ROW_NUMBER) | seller_performance, product_trends, churn_features |
| Cohort Analysis | cohort_retention |
| Date/Time arithmetic | delivery_time_analysis, delay_impact |
| CASE WHEN logic | rfm_segmentation, seller_risk_flags |
| Correlated Subqueries | review_score_analysis |
| GROUP BY ROLLUP | payment_patterns |
| Self-Joins | churn_features |
| Feature Engineering with SQL | churn_features |
| Aggregate Functions | executive_dashboard, eda |

---

## 👤 About

**LAKHVEER SINGH**
Aspiring Data Scientist | SQL • Python • Machine Learning
[LinkedIn](https://www.linkedin.com/in/lakhveer-singh-virk/) • [GitHub](https://github.com/Lakhveer-singh) • [Email](lakhveersingh1698@gmail.com)

---

*Dataset credit: Olist Store & André Sionek — originally published on Kaggle under CC BY-NC-SA 4.0*
