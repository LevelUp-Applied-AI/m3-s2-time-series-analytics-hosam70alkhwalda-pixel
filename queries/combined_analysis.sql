WITH monthly_segment AS (
    SELECT
        DATE_TRUNC('month', o.order_date) AS month,
        c.segment,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN customers c ON o.customer_id = c.customer_id
    GROUP BY 1, 2
)

SELECT
    month,
    segment,
    revenue,

    -- Growth
    ROUND(
        (revenue - LAG(revenue) OVER (
            PARTITION BY segment
            ORDER BY month
        )) 
        / LAG(revenue) OVER (
            PARTITION BY segment
            ORDER BY month
        ) * 100, 2
    ) AS revenue_growth_pct,

    -- Running total
    SUM(revenue) OVER (
        PARTITION BY segment
        ORDER BY month
    ) AS running_total

FROM monthly_segment
ORDER BY segment, month;
WITH category_daily AS (
    SELECT
        DATE(o.order_date) AS day,
        p.category,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY 1, 2
),

category_share AS (
    SELECT
        day,
        category,
        revenue,
        SUM(revenue) OVER (PARTITION BY day) AS total_daily_revenue
    FROM category_daily
)

SELECT
    day,
    category,
    revenue,

    -- % share
    ROUND(revenue * 100.0 / total_daily_revenue, 2) AS revenue_share_pct,

    -- moving average
    AVG(revenue) OVER (
        PARTITION BY category
        ORDER BY day
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS revenue_7d_avg

FROM category_share
ORDER BY category, day;