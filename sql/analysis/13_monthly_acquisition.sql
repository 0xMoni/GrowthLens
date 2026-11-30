-- Monthly acquisition trend by install month (November is a partial month, to 27 Nov).
WITH payers AS (SELECT DISTINCT user_id FROM subscriptions)
SELECT CAST(DATE_TRUNC('month', u.install_date) AS DATE)            AS month,
       COUNT(*)                                                     AS installs,
       COUNT(u.registered_date)                                     AS registrations,
       COUNT(p.user_id)                                             AS payers,
       ROUND(100.0 * COUNT(p.user_id) / COUNT(*), 2)                AS paid_conversion_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE u.channel = 'Organic') / COUNT(*), 1) AS organic_share_pct
FROM users u
LEFT JOIN payers p USING (user_id)
GROUP BY 1
ORDER BY 1;
