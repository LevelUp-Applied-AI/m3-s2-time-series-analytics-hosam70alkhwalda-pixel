WITH daily_metrics AS (
    SELECT
        DATE(o.order_date) AS order_day,

        SUM(oi.quantity * oi.unit_price) AS revenue,

        COUNT(DISTINCT o.order_id) AS orders

    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id

    GROUP BY DATE(o.order_date)
)
SELECT
    order_day,
    revenue,
    orders,

    -- 7-day moving average revenue
    AVG(revenue) OVER (
        ORDER BY order_day
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS revenue_7d_avg,

    -- 30-day moving average revenue
    AVG(revenue) OVER (
        ORDER BY order_day
        ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ) AS revenue_30d_avg,

    -- 7-day moving average orders
    AVG(orders) OVER (
        ORDER BY order_day
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS orders_7d_avg

FROM daily_metrics
ORDER BY order_day;