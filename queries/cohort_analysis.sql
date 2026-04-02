WITH first_purchase AS (
    SELECT
        o.customer_id,
        o.order_date,
        ROW_NUMBER() OVER (
            PARTITION BY o.customer_id
            ORDER BY o.order_date
        ) AS rn
    FROM orders o
),
cohort AS (
    SELECT
        customer_id,
        order_date AS first_order_date,
        DATE_TRUNC('month', order_date) AS cohort_month
    FROM first_purchase
    WHERE rn = 1
),
orders_with_cohort AS (
    SELECT
        o.customer_id,
        c.cohort_month,
        c.first_order_date,
        o.order_date,
        (o.order_date - c.first_order_date) AS days_since_first
    FROM orders o
    JOIN cohort c
        ON o.customer_id = c.customer_id
)
SELECT
    cohort_month,

    COUNT(DISTINCT customer_id) AS total_customers,

    COUNT(DISTINCT CASE
        WHEN days_since_first <= 30 AND days_since_first > 0
        THEN customer_id END
    ) * 100.0 / COUNT(DISTINCT customer_id) AS retention_30,

    COUNT(DISTINCT CASE
        WHEN days_since_first <= 60 AND days_since_first > 0
        THEN customer_id END
    ) * 100.0 / COUNT(DISTINCT customer_id) AS retention_60,

    COUNT(DISTINCT CASE
        WHEN days_since_first <= 90 AND days_since_first > 0
        THEN customer_id END
    ) * 100.0 / COUNT(DISTINCT customer_id) AS retention_90

FROM orders_with_cohort
GROUP BY cohort_month
ORDER BY cohort_month;