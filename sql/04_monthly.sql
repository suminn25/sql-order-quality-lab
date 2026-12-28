WITH totals AS (
    SELECT month, count(*) AS orders, count(DISTINCT buyer) AS buyers, sum(amount) AS revenue
    FROM paid GROUP BY month
)
SELECT *, round(1.0*revenue/orders,2) AS average_order,
       revenue-lag(revenue) OVER (ORDER BY month) AS change_from_previous_observed_month
FROM totals ORDER BY month;
