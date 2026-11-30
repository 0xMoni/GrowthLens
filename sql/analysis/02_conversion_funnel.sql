-- Q: Where do users drop off between install and payment?
-- "Week-1 active" = came back on at least one day in days 1-7 after install.
-- Steps 1-5 are strictly nested; step 6 counts every payer (a few pay without completing every earlier step).
WITH wk1 AS (
    SELECT DISTINCT a.user_id
    FROM user_activity a JOIN users u USING (user_id)
    WHERE a.activity_date - u.install_date BETWEEN 1 AND 7
),
first_match AS (
    SELECT DISTINCT user_id FROM user_activity WHERE matches > 0
),
stages AS (
    SELECT 1 AS step, 'App installs' AS stage, COUNT(*) AS users FROM users
    UNION ALL SELECT 2, 'Registrations',     COUNT(*) FROM users WHERE registered_date IS NOT NULL
    UNION ALL SELECT 3, 'Profile completed', COUNT(*) FROM users WHERE profile_completed_date IS NOT NULL
    UNION ALL SELECT 4, 'Got first match',   COUNT(*) FROM users u JOIN first_match USING (user_id)
                                             WHERE u.profile_completed_date IS NOT NULL
    UNION ALL SELECT 5, 'Week-1 active',     COUNT(*) FROM users u JOIN wk1 USING (user_id)
                                             WHERE u.profile_completed_date IS NOT NULL
                                               AND u.user_id IN (SELECT user_id FROM first_match)
    UNION ALL SELECT 6, 'Paid subscribers',  COUNT(DISTINCT user_id) FROM subscriptions
)
SELECT step, stage, users,
       ROUND(100.0 * users / FIRST_VALUE(users) OVER (ORDER BY step), 1)            AS pct_of_installs,
       ROUND(100.0 * users / LAG(users) OVER (ORDER BY step), 1)                    AS step_conversion_pct,
       LAG(users) OVER (ORDER BY step) - users                                      AS users_lost
FROM stages
ORDER BY step;
