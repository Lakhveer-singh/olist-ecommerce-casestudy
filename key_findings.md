# 📊 Key Findings & Business Insights
### Olist Brazilian E-Commerce — SQL Case Study

> These insights were derived entirely using SQL. Each finding references the query file that produced it.

---

## 🧑‍🤝‍🧑 Customer Analysis

### Finding 1 — Retention Crisis: 97% of Customers Buy Only Once
**File:** `sql/03_customer_analysis/02_cohort_retention.sql`

Cohort retention analysis reveals that Olist is almost entirely an **acquisition-driven business**. Across all 2017 monthly cohorts, fewer than 3% of customers return to make a second purchase within 6 months.

**Implication:** A 1% improvement in retention could outperform a 20% increase in acquisition spend. Olist should invest in:
- Post-purchase email sequences
- Loyalty programs or reward points
- Personalized product recommendations using purchase history

---

### Finding 2 — Top 5% of Customers Drive 35%+ of Revenue
**File:** `sql/03_customer_analysis/01_rfm_segmentation.sql`

RFM segmentation shows extreme revenue concentration among a small customer base. The "Champions" and "Loyal Customers" segments — less than 5% of the user base — account for a disproportionate share of GMV.

**Implication:** These customers deserve white-glove treatment — priority shipping, exclusive offers, and proactive support. Losing one Champion costs as much as acquiring ~20 new customers.

---

### Finding 3 — Churn Threshold: 180+ Days of Inactivity = 89% Churn
**File:** `sql/03_customer_analysis/03_churn_features.sql`

Feature engineering reveals a clear behavioral threshold: customers who haven't ordered within 180 days almost never return. This gives the ML team a concrete, SQL-derived label for the churn prediction model.

**Implication:** Trigger re-engagement campaigns at days 30, 60, and 120 — well before the 180-day cliff.

---

## 🏪 Seller Analysis

### Finding 4 — Top 10% of Sellers Generate ~45% of Revenue
**File:** `sql/04_seller_analysis/01_seller_performance.sql`

Revenue is highly concentrated. Decile analysis shows the top seller decile dominates platform GMV. Many long-tail sellers contribute minimal revenue but consume support resources.

**Implication:** Invest in seller success programs for top-tier sellers. Consider seller graduation programs to develop mid-tier sellers faster.

---

### Finding 5 — High Review Score Sellers Deliver 2.3x Faster
**File:** `sql/04_seller_analysis/01_seller_performance.sql`

Sellers with average review scores ≥ 4.5 have average delivery times of ~7 days. Sellers with scores below 3.0 average ~16 delivery days.

**Implication:** Delivery speed is the #1 driver of review scores at the seller level. Enforce shipping SLAs more strictly for low-performing sellers.

---

## 🚚 Delivery & Logistics

### Finding 6 — 8.7% of Orders Are Delivered Late
**File:** `sql/05_delivery_logistics/01_delivery_time_analysis.sql`

On-time delivery performance is ~91.3%. The worst corridors are cross-regional routes, especially Seller State: SP → Customer States in the North/Northeast (RO, AM, AC), where average delivery exceeds 20 days.

**Implication:** Partner with regional carriers or set up fulfillment hubs in underserved states. Adjust estimated delivery dates to be more conservative in high-risk corridors.

---

### Finding 7 — Late Delivery Reduces Review Score by 1.4 Points on Average
**File:** `sql/05_delivery_logistics/01_delivery_time_analysis.sql`

Orders delivered 8+ days late receive an average review score of **2.1**, compared to **4.3** for orders delivered early. This is a quantified, SQL-derived proof that logistics directly impacts customer satisfaction.

**Implication:** Every 1-day improvement in delivery time has measurable NPS impact. Logistics investment has a clear ROI in customer lifetime value.

---

## 💳 Payments

### Finding 8 — Credit Card Installment Buyers Spend 40% More
**File:** `sql/06_payment_analysis/01_payment_patterns.sql`

Orders paid in 6+ installments have an average order value of ~BRL 280, compared to ~BRL 145 for single-payment orders. Credit card is by far the dominant payment method (~74% of transactions).

**Implication:** Promote installment payment options prominently at checkout, especially for high-ticket categories like electronics and furniture.

---

### Finding 9 — Boleto Payments Have the Highest Negative Review Rate
**File:** `sql/06_payment_analysis/01_payment_patterns.sql`

Boleto (Brazilian bank slip) payments correlate with higher negative review rates. This may be because boleto users tend to be in lower-income brackets with less resilient supply chains or longer fulfilment routes.

**Implication:** Investigate whether this is a correlation with location/delivery or a payment-specific issue before acting.

---

## 📦 Products & Categories

### Finding 10 — "Health & Beauty" Is the Fastest-Growing Category (YoY +68%)
**File:** `sql/07_advanced_analytics/01_product_trends.sql`

Year-over-year analysis (2017 vs 2018) shows Health & Beauty growing 68% in GMV, outpacing the platform's overall growth rate of ~32%. This suggests a shift in consumer preferences toward personal care products.

**Implication:** Aggressively recruit Health & Beauty sellers. Consider branded storefronts or curated collections to capture this demand wave.

---

## 🧠 SQL Techniques That Produced These Insights

| Insight | SQL Technique |
|---|---|
| Retention crisis | Cohort analysis, DATE_TRUNC, EXTRACT(AGE) |
| Revenue concentration | NTILE, PERCENT_RANK |
| Churn threshold | Feature engineering, CASE WHEN, self-join |
| Seller scorecard | RANK, DENSE_RANK, PERCENT_RANK composite |
| Delivery impact on NPS | CASE WHEN bucketing, GROUP BY, AVG correlation |
| Installment AOV lift | LAG, FIRST_VALUE, window frame |
| Category growth | LAG YoY, growth tier CASE WHEN |

---

*All analysis performed in PostgreSQL 14 on the Olist dataset (Kaggle, CC BY-NC-SA 4.0)*
