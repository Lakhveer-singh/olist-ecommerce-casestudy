-- =============================================================================
-- FILE: sql/03_customer_analysis/01_rfm_segmentation.sql
-- CASE STUDY: Olist Brazilian E-Commerce Analysis
--
-- BUSINESS PROBLEM:
--   Olist has 90,000+ customers but treats them all the same.
--   Marketing wants to know: who are our VIP customers worth retaining?
--   Who is about to churn? Who needs a win-back campaign?
--
-- SOLUTION:
--   RFM segmentation — score each customer on:
--   R = Recency    (how recently did they buy?)
--   F = Frequency  (how many times did they buy?)
--   M = Monetary   (how much did they spend?)
--   Then assign a business segment label for targeted action.
--
-- KEY INSIGHT: 97% of Olist customers bought only once (F=1).
--   This fundamentally changes how segments are interpreted.
-- =============================================================================


-- -----------------------------------------------------------------------------
-- STEP 1: Build customer-level base metrics using customer_unique_id
-- NOTE: We use customer_unique_id (not customer_id) for true person-level analysis
-- -----------------------------------------------------------------------------
WITH customer_base AS (
    SELECT
        c.customer_unique_id,
        c.customer_state,
        -- Recency: days since last purchase relative to dataset end date
        DATE '2018-10-01' - MAX(o.order_purchase_timestamp::DATE)   AS days_since_last_order,
        -- Frequency: number of completed orders
        COUNT(DISTINCT o.order_id)                                   AS order_count,
        -- Monetary: total spend (price + freight)
        ROUND(SUM(oi.price + oi.freight_value), 2)                   AS total_spend,
        -- Useful extras
        ROUND(AVG(oi.price + oi.freight_value), 2)                   AS avg_order_value,
        MIN(o.order_purchase_timestamp::DATE)                        AS first_order_date,
        MAX(o.order_purchase_timestamp::DATE)                        AS last_order_date
    FROM olist_customers c
    JOIN olist_orders o          ON c.customer_id = o.customer_id
    JOIN olist_order_items oi    ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id, c.customer_state
),

-- -----------------------------------------------------------------------------
-- STEP 2: Assign R, F, M scores using NTILE(4)
--   Score 4 = best, Score 1 = worst for each dimension
-- -----------------------------------------------------------------------------
rfm_scored AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY days_since_last_order ASC)  AS r_score,   -- fewer days = higher score
        NTILE(4) OVER (ORDER BY order_count DESC)            AS f_score,   -- more orders = higher score
        NTILE(4) OVER (ORDER BY total_spend DESC)            AS m_score    -- more spend = higher score
    FROM customer_base
),

-- -----------------------------------------------------------------------------
-- STEP 3: Combine into composite score and assign business segment
-- -----------------------------------------------------------------------------
rfm_segments AS (
    SELECT
        *,
        r_score + f_score + m_score                         AS rfm_score,
        CONCAT(r_score::TEXT, f_score::TEXT, m_score::TEXT) AS rfm_cell,
        CASE
            -- Champions: bought recently, buy often, spend the most
            WHEN r_score = 4 AND f_score >= 3 AND m_score >= 3     THEN '🏆 Champions'
            -- Loyal: buy regularly, good spend
            WHEN f_score >= 3 AND m_score >= 3                     THEN '💛 Loyal Customers'
            -- Recent high-value but infrequent
            WHEN r_score >= 3 AND m_score >= 3 AND f_score <= 2    THEN '🌟 Potential Loyalists'
            -- New customers: bought recently but only once
            WHEN r_score = 4 AND f_score = 1                       THEN '🆕 New Customers'
            -- Used to buy well but haven't recently
            WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3    THEN '⚠️  At Risk'
            -- High value but gone a long time
            WHEN r_score = 1 AND m_score >= 3                      THEN '🚨 Cant Lose Them'
            -- Bought cheaply and not recently
            WHEN r_score <= 2 AND m_score <= 2                     THEN '😴 Hibernating'
            -- Everyone else
            ELSE '👀 Need Attention'
        END                                                 AS segment
    FROM rfm_scored
)

-- -----------------------------------------------------------------------------
-- FINAL: Output full RFM table
-- -----------------------------------------------------------------------------
SELECT
    customer_unique_id,
    customer_state,
    days_since_last_order,
    order_count,
    total_spend,
    avg_order_value,
    first_order_date,
    last_order_date,
    r_score,
    f_score,
    m_score,
    rfm_score,
    rfm_cell,
    segment
FROM rfm_segments
ORDER BY rfm_score DESC, total_spend DESC;


-- -----------------------------------------------------------------------------
-- SEGMENT SUMMARY — actionable output for the marketing team
-- -----------------------------------------------------------------------------
WITH customer_base AS (
    SELECT
        c.customer_unique_id,
        DATE '2018-10-01' - MAX(o.order_purchase_timestamp::DATE)   AS days_since_last_order,
        COUNT(DISTINCT o.order_id)                                   AS order_count,
        ROUND(SUM(oi.price + oi.freight_value), 2)                   AS total_spend
    FROM olist_customers c
    JOIN olist_orders o       ON c.customer_id = o.customer_id
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
rfm_scored AS (
    SELECT *,
        NTILE(4) OVER (ORDER BY days_since_last_order ASC) AS r_score,
        NTILE(4) OVER (ORDER BY order_count DESC)           AS f_score,
        NTILE(4) OVER (ORDER BY total_spend DESC)           AS m_score
    FROM customer_base
),
rfm_segments AS (
    SELECT *,
        CASE
            WHEN r_score = 4 AND f_score >= 3 AND m_score >= 3 THEN '🏆 Champions'
            WHEN f_score >= 3 AND m_score >= 3                  THEN '💛 Loyal Customers'
            WHEN r_score >= 3 AND m_score >= 3 AND f_score <= 2 THEN '🌟 Potential Loyalists'
            WHEN r_score = 4 AND f_score = 1                    THEN '🆕 New Customers'
            WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3 THEN '⚠️  At Risk'
            WHEN r_score = 1 AND m_score >= 3                   THEN '🚨 Cant Lose Them'
            WHEN r_score <= 2 AND m_score <= 2                  THEN '😴 Hibernating'
            ELSE '👀 Need Attention'
        END AS segment
    FROM rfm_scored
)
SELECT
    segment,
    COUNT(*)                                AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct_of_customers,
    ROUND(AVG(total_spend), 2)              AS avg_spend,
    ROUND(SUM(total_spend), 2)              AS total_revenue,
    ROUND(SUM(total_spend) * 100.0 / SUM(SUM(total_spend)) OVER(), 2) AS pct_of_revenue,
    ROUND(AVG(order_count), 2)              AS avg_orders,
    ROUND(AVG(days_since_last_order), 0)    AS avg_days_inactive
FROM rfm_segments
GROUP BY segment
ORDER BY total_revenue DESC;
