-- Q: How is the business doing overall? (headline KPIs, Jun-Nov 2026)
-- Retention uses only cohorts old enough to observe the day (install_date <= cutoff - N).
WITH params AS (SELECT DATE '2026-11-27' AS cutoff),
returns AS (
    SELECT u.user_id, u.install_date,
           MAX(CASE WHEN a.activity_date - u.install_date = 1  THEN 1 ELSE 0 END) AS d1,
           MAX(CASE WHEN a.activity_date - u.install_date = 7  THEN 1 ELSE 0 END) AS d7,
           MAX(CASE WHEN a.activity_date - u.install_date = 30 THEN 1 ELSE 0 END) AS d30
    FROM users u
    LEFT JOIN user_activity a ON a.user_id = u.user_id
    GROUP BY u.user_id, u.install_date
),
payers AS (SELECT DISTINCT user_id FROM subscriptions)
SELECT
    (SELECT COUNT(*) FROM users)                                              AS installs,
    (SELECT COUNT(*) FROM users WHERE registered_date IS NOT NULL)            AS registrations,
    (SELECT COUNT(*) FROM payers)                                             AS paid_subscribers,
    ROUND(100.0 * (SELECT COUNT(*) FROM payers) / (SELECT COUNT(*) FROM users), 2) AS paid_conversion_pct,
    (SELECT SUM(spend_inr) FROM campaigns)                                    AS marketing_spend_inr,
    ROUND((SELECT SUM(spend_inr) FROM campaigns) / (SELECT COUNT(*) FROM users), 1) AS blended_cac_inr,
    ROUND((SELECT SUM(spend_inr) FROM campaigns)
          / (SELECT COUNT(*) FROM users WHERE channel <> 'Organic'), 1)      AS paid_channel_cac_inr,
    (SELECT SUM(amount_inr) FROM subscriptions)                               AS revenue_inr,
    ROUND((SELECT SUM(amount_inr) FROM subscriptions) / (SELECT SUM(spend_inr) FROM campaigns), 2) AS roas,
    ROUND((SELECT SUM(amount_inr) FROM subscriptions) / (SELECT COUNT(*) FROM users), 1)          AS arpu_inr,
    ROUND((SELECT SUM(amount_inr) FROM subscriptions) / (SELECT COUNT(*) FROM payers), 1)         AS arppu_inr,
    ROUND(100.0 * SUM(d1)  FILTER (WHERE install_date <= p.cutoff - 1)  / COUNT(*) FILTER (WHERE install_date <= p.cutoff - 1), 1)  AS d1_retention_pct,
    ROUND(100.0 * SUM(d7)  FILTER (WHERE install_date <= p.cutoff - 7)  / COUNT(*) FILTER (WHERE install_date <= p.cutoff - 7), 1)  AS d7_retention_pct,
    ROUND(100.0 * SUM(d30) FILTER (WHERE install_date <= p.cutoff - 30) / COUNT(*) FILTER (WHERE install_date <= p.cutoff - 30), 1) AS d30_retention_pct
FROM returns CROSS JOIN params p
GROUP BY p.cutoff;
