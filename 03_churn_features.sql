-- =============================================================================
-- FILE: sql/03_customer_analysis/03_churn_features.sql
-- CASE STUDY: Olist Brazilian E-Commerce Analysis
--
-- BUSINESS PROBLEM:
--   Can we identify customers likely to churn BEFORE they do?
--   The Data Science team wants a feature table for a churn prediction model.
--
-- SOLUTION:
--   Engineer behavioral features per customer using SQL — this is exactly
--   what a Data Scientist does before feeding data into Python/sklearn.
--   Features cover: recency, frequency, monetary, delivery experience,
--   review behavior, and product diversity.
--
-- NOTE: This query produces a model-ready feature table that can be exported
--       directly to Python with: pd.read_sql(query, conn)
-- =============================================================================

WITH customer_orders AS (
    -- Base: one row per customer with all their order history
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
        oi.price,
        oi.freight_value,
        oi.product_id,
        oi.seller_id,
        r.review_score,
        p.product_category_name
    FROM olist_customers c
    JOIN olist_orders o          ON c.customer_id = o.customer_id
    JOIN olist_order_items oi    ON o.order_id = oi.order_id
    JOIN olist_products p        ON oi.product_id = p.product_id
    LEFT JOIN olist_order_reviews r ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
),

customer_features AS (
    SELECT
        customer_unique_id,

        -- ── RECENCY FEATURES ──────────────────────────────────────────────
        COUNT(DISTINCT order_id)                                AS total_orders,
        DATE '2018-10-01' - MAX(order_purchase_timestamp::DATE) AS days_since_last_order,
        DATE '2018-10-01' - MIN(order_purchase_timestamp::DATE) AS days_since_first_order,
        MAX(order_purchase_timestamp::DATE) -
            MIN(order_purchase_timestamp::DATE)                 AS customer_lifespan_days,

        -- ── MONETARY FEATURES ─────────────────────────────────────────────
        ROUND(SUM(price + freight_value), 2)                    AS total_spend,
        ROUND(AVG(price + freight_value), 2)                    AS avg_order_value,
        ROUND(MAX(price + freight_value), 2)                    AS max_order_value,
        ROUND(MIN(price + freight_value), 2)                    AS min_order_value,
        ROUND(SUM(freight_value), 2)                            AS total_freight_paid,
        ROUND(SUM(freight_value) / NULLIF(SUM(price), 0), 4)   AS freight_to_price_ratio,

        -- ── DIVERSITY FEATURES ────────────────────────────────────────────
        COUNT(DISTINCT product_id)                              AS unique_products_bought,
        COUNT(DISTINCT product_category_name)                   AS unique_categories_bought,
        COUNT(DISTINCT seller_id)                               AS unique_sellers_used,

        -- ── REVIEW BEHAVIOR ───────────────────────────────────────────────
        ROUND(AVG(review_score), 2)                             AS avg_review_score,
        COUNT(review_score)                                     AS reviews_submitted,
        SUM(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END)     AS negative_reviews,
        SUM(CASE WHEN review_score = 5  THEN 1 ELSE 0 END)     AS five_star_reviews,

        -- ── DELIVERY EXPERIENCE ───────────────────────────────────────────
        ROUND(AVG(
            order_delivered_customer_date::DATE -
            order_purchase_timestamp::DATE
        ), 1)                                                   AS avg_delivery_days,
        ROUND(AVG(
            order_estimated_delivery_date::DATE -
            order_purchase_timestamp::DATE
        ), 1)                                                   AS avg_estimated_delivery_days,
        -- Positive = delivered early, Negative = delivered late
        ROUND(AVG(
            order_estimated_delivery_date::DATE -
            order_delivered_customer_date::DATE
        ), 1)                                                   AS avg_delivery_delta_days,
        SUM(CASE
            WHEN order_delivered_customer_date::DATE >
                 order_estimated_delivery_date::DATE
            THEN 1 ELSE 0
        END)                                                    AS late_delivery_count,

        -- ── CHURN LABEL (for supervised ML) ──────────────────────────────
        -- A customer is "churned" if they haven't bought in 180+ days
        -- relative to our dataset end date
        CASE
            WHEN DATE '2018-10-01' - MAX(order_purchase_timestamp::DATE) > 180
            THEN 1 ELSE 0
        END                                                     AS is_churned

    FROM customer_orders
    GROUP BY customer_unique_id
)

-- Final feature table: ready to export to Python for ML
SELECT
    customer_unique_id,
    -- Label
    is_churned,
    -- Features
    total_orders,
    days_since_last_order,
    days_since_first_order,
    customer_lifespan_days,
    total_spend,
    avg_order_value,
    max_order_value,
    freight_to_price_ratio,
    unique_products_bought,
    unique_categories_bought,
    unique_sellers_used,
    avg_review_score,
    reviews_submitted,
    negative_reviews,
    five_star_reviews,
    avg_delivery_days,
    avg_estimated_delivery_days,
    avg_delivery_delta_days,
    late_delivery_count,
    -- Derived ratio features (good for tree models)
    ROUND(negative_reviews::NUMERIC / NULLIF(reviews_submitted, 0), 4)  AS negative_review_rate,
    ROUND(late_delivery_count::NUMERIC / NULLIF(total_orders, 0), 4)    AS late_delivery_rate
FROM customer_features
ORDER BY is_churned DESC, total_spend DESC;


-- -----------------------------------------------------------------------------
-- QUICK CHURN STATS: What % of customers churned?
-- -----------------------------------------------------------------------------
SELECT
    is_churned,
    COUNT(*)                                AS customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct
FROM (
    SELECT
        c.customer_unique_id,
        CASE WHEN DATE '2018-10-01' - MAX(o.order_purchase_timestamp::DATE) > 180
             THEN 1 ELSE 0 END AS is_churned
    FROM olist_customers c
    JOIN olist_orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) churn_base
GROUP BY is_churned;
