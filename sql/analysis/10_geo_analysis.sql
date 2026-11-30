-- Q: Which cities have the highest engagement and monetisation?
WITH act AS (SELECT user_id, COUNT(*) AS active_days, SUM(matches) AS matches
             FROM user_activity GROUP BY user_id),
rev AS (SELECT user_id, SUM(amount_inr) AS revenue FROM subscriptions GROUP BY user_id)
SELECT u.city,
       COUNT(*)                                                      AS installs,
       ROUND(AVG(COALESCE(a.active_days, 0)), 1)                     AS avg_active_days,
       ROUND(SUM(COALESCE(a.matches, 0)) * 1.0 / NULLIF(SUM(a.active_days), 0), 2) AS matches_per_active_day,
       ROUND(100.0 * COUNT(r.user_id) / COUNT(*), 2)                 AS paid_conversion_pct,
       ROUND(COALESCE(SUM(r.revenue), 0) / COUNT(*), 1)              AS arpu_inr,
       COALESCE(SUM(r.revenue), 0)                                   AS revenue_inr,
       RANK() OVER (ORDER BY AVG(COALESCE(a.active_days, 0)) DESC)   AS engagement_rank
FROM users u
LEFT JOIN act a USING (user_id)
LEFT JOIN rev r USING (user_id)
GROUP BY u.city
ORDER BY revenue_inr DESC;
