-- Q: Which subscription plans drive revenue, and how often do they renew?
SELECT plan,
       COUNT(*)                                                       AS subscriptions,
       SUM(amount_inr)                                                AS revenue_inr,
       ROUND(100.0 * SUM(amount_inr) / SUM(SUM(amount_inr)) OVER (), 1) AS revenue_share_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'renewed')
             / NULLIF(COUNT(*) FILTER (WHERE status IN ('renewed', 'expired')), 0), 1) AS renewal_rate_pct,
       COUNT(*) FILTER (WHERE status = 'active')                      AS currently_active
FROM subscriptions
GROUP BY plan
ORDER BY revenue_inr DESC;
