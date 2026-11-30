-- Q: How frequently do users interact with the app? (DAU, MAU, stickiness by month)
WITH daily AS (
    SELECT activity_date, COUNT(*) AS dau, SUM(sessions) AS sessions, SUM(minutes_in_app) AS minutes,
           SUM(matches) AS matches, SUM(messages_sent) AS messages
    FROM user_activity GROUP BY activity_date
),
monthly AS (
    SELECT CAST(DATE_TRUNC('month', activity_date) AS DATE) AS month,
           COUNT(DISTINCT user_id) AS mau
    FROM user_activity GROUP BY 1
)
SELECT m.month, m.mau,
       ROUND(AVG(d.dau), 0)                                  AS avg_dau,
       ROUND(100.0 * AVG(d.dau) / m.mau, 1)                  AS stickiness_dau_mau_pct,
       ROUND(SUM(d.sessions) * 1.0 / SUM(d.dau), 2)          AS sessions_per_active_day,
       ROUND(SUM(d.minutes) / SUM(d.dau), 1)                 AS minutes_per_active_day,
       ROUND(SUM(d.matches) * 1.0 / SUM(d.dau), 2)           AS matches_per_active_day,
       ROUND(SUM(d.messages) * 1.0 / NULLIF(SUM(d.matches), 0), 2) AS messages_per_match
FROM monthly m
JOIN daily d ON CAST(DATE_TRUNC('month', d.activity_date) AS DATE) = m.month
GROUP BY m.month, m.mau
ORDER BY m.month;
