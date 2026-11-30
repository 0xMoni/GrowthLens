-- Monthly booked revenue: new payers vs renewals.
WITH s AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY start_date) AS nth
    FROM subscriptions
)
SELECT CAST(DATE_TRUNC('month', start_date) AS DATE)       AS month,
       SUM(amount_inr) FILTER (WHERE nth = 1)              AS new_subscriber_revenue_inr,
       SUM(amount_inr) FILTER (WHERE nth > 1)              AS renewal_revenue_inr,
       SUM(amount_inr)                                     AS total_revenue_inr,
       COUNT(*) FILTER (WHERE nth = 1)                     AS new_payers
FROM s
GROUP BY 1
ORDER BY 1;
