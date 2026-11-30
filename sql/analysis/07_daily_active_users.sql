-- Daily series for the engagement trend chart (DAU + 7-day rolling average).
SELECT activity_date, COUNT(*) AS dau,
       ROUND(AVG(COUNT(*)) OVER (ORDER BY activity_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 0) AS dau_7d_avg
FROM user_activity
GROUP BY activity_date
ORDER BY activity_date;
