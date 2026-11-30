-- Q: Which acquisition channel brings the most users - and the most VALUABLE users?
WITH spend AS (SELECT channel, SUM(spend_inr) AS spend FROM campaigns GROUP BY channel),
rev AS (SELECT user_id, SUM(amount_inr) AS revenue FROM subscriptions GROUP BY user_id),
d30 AS (
    SELECT DISTINCT a.user_id FROM user_activity a JOIN users u USING (user_id)
    WHERE a.activity_date - u.install_date = 30
)
SELECT u.channel,
       COUNT(*)                                                        AS installs,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)              AS share_of_installs_pct,
       s.spend                                                         AS spend_inr,
       ROUND(s.spend / COUNT(*), 1)                                    AS cac_inr,
       ROUND(100.0 * COUNT(u.registered_date) / COUNT(*), 1)           AS registration_pct,
       COUNT(r.user_id)                                                AS payers,
       ROUND(100.0 * COUNT(r.user_id) / COUNT(*), 2)                   AS paid_conversion_pct,
       ROUND(s.spend / NULLIF(COUNT(r.user_id), 0), 0)                 AS cost_per_payer_inr,
       COALESCE(SUM(r.revenue), 0)                                     AS revenue_inr,
       ROUND(COALESCE(SUM(r.revenue), 0) / COUNT(*), 1)                AS arpu_inr,
       ROUND(COALESCE(SUM(r.revenue), 0) / NULLIF(s.spend, 0), 2)      AS roas,
       ROUND(100.0 * COUNT(d.user_id) FILTER (WHERE u.install_date <= DATE '2026-10-28')
             / COUNT(*) FILTER (WHERE u.install_date <= DATE '2026-10-28'), 1) AS d30_retention_pct
FROM users u
JOIN spend s USING (channel)
LEFT JOIN rev r USING (user_id)
LEFT JOIN d30 d USING (user_id)
GROUP BY u.channel, s.spend
ORDER BY revenue_inr DESC;
