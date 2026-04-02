WITH monthly_metrics AS (
    SELECT
        DATE_TRUNC('month', o.order_date) AS month,

        SUM(oi.quantity * oi.unit_price) AS revenue,

        COUNT(DISTINCT o.order_id) AS orders

    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id

    GROUP BY month
)
SELECT *
FROM monthly_metrics
ORDER BY month;
WITH monthly_metrics AS (
    SELECT
        DATE_TRUNC('month', o.order_date) AS month,
        SUM(oi.quantity * oi.unit_price) AS revenue,
        COUNT(DISTINCT o.order_id) AS orders
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY month
),
growth AS (
    SELECT
        month,
        revenue,
        orders,

        LAG(revenue) OVER (ORDER BY month) AS prev_revenue,
        LAG(orders) OVER (ORDER BY month) AS prev_orders

    FROM monthly_metrics
)
SELECT
    month,
    revenue,
    orders,

    ROUND((revenue - prev_revenue) * 100.0 / prev_revenue, 2) AS revenue_growth_pct,

    ROUND((orders - prev_orders) * 100.0 / prev_orders, 2) AS order_growth_pct

FROM growth
ORDER BY month;
WITH quarterly_metrics AS (
    SELECT
        DATE_TRUNC('quarter', o.order_date) AS quarter,

        SUM(oi.quantity * oi.unit_price) AS revenue

    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id

    GROUP BY quarter
),
q_growth AS (
    SELECT
        quarter,
        revenue,
        LAG(revenue) OVER (ORDER BY quarter) AS prev_revenue
    FROM quarterly_metrics
)
SELECT
    quarter,
    revenue,

    ROUND((revenue - prev_revenue) * 100.0 / prev_revenue, 2) AS revenue_growth_pct

FROM q_growth
ORDER BY quarter;