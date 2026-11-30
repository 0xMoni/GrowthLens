-- Q: What factors are associated with paid conversion?
-- Long format: one row per (dimension, segment) so it drops straight into a bar chart.
WITH wk1 AS (
    SELECT a.user_id, SUM(a.matches) AS first_week_matches
    FROM user_activity a JOIN users u USING (user_id)
    WHERE a.activity_date - u.install_date BETWEEN 0 AND 6
    GROUP BY a.user_id
),
base AS (
    SELECT u.*,
           COALESCE(w.first_week_matches, 0) AS fwm,
           CASE WHEN s.user_id IS NOT NULL THEN 1 ELSE 0 END AS is_payer
    FROM users u
    LEFT JOIN wk1 w USING (user_id)
    LEFT JOIN (SELECT DISTINCT user_id FROM subscriptions) s USING (user_id)
    WHERE u.registered_date IS NOT NULL
),
seg AS (
    SELECT 'First-week matches' AS dimension,
           CASE WHEN fwm = 0 THEN '0' WHEN fwm <= 2 THEN '1-2' WHEN fwm <= 5 THEN '3-5'
                WHEN fwm <= 10 THEN '6-10' ELSE '11+' END AS segment,
           CASE WHEN fwm = 0 THEN 1 WHEN fwm <= 2 THEN 2 WHEN fwm <= 5 THEN 3 WHEN fwm <= 10 THEN 4 ELSE 5 END AS sort_key,
           is_payer FROM base
    UNION ALL SELECT 'Profile', CASE WHEN photo_verified THEN 'Completed + photo verified'
                                     WHEN profile_completed_date IS NOT NULL THEN 'Completed, not verified'
                                     ELSE 'Incomplete' END,
                     CASE WHEN photo_verified THEN 1 WHEN profile_completed_date IS NOT NULL THEN 2 ELSE 3 END, is_payer FROM base
    UNION ALL SELECT 'Device', device_os, 0, is_payer FROM base
    UNION ALL SELECT 'Gender', gender, 0, is_payer FROM base
    UNION ALL SELECT 'Age band', CASE WHEN age < 25 THEN '21-24' WHEN age < 30 THEN '25-29'
                                      WHEN age < 35 THEN '30-34' ELSE '35+' END,
                     CASE WHEN age < 25 THEN 1 WHEN age < 30 THEN 2 WHEN age < 35 THEN 3 ELSE 4 END,
                     is_payer FROM base WHERE age IS NOT NULL
)
SELECT dimension, segment, COUNT(*) AS registered_users, CAST(SUM(is_payer) AS INT) AS payers,
       ROUND(100.0 * SUM(is_payer) / COUNT(*), 2) AS paid_conversion_pct
FROM seg
GROUP BY dimension, segment, sort_key
ORDER BY dimension, sort_key, paid_conversion_pct DESC;
