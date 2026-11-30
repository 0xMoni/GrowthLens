-- Q: Which user segments are most likely to leave?
-- Churned = registered, installed 30+ days before cutoff, and no activity in the last 14 days.
WITH params AS (SELECT DATE '2026-11-27' AS cutoff),
last_seen AS (SELECT user_id, MAX(activity_date) AS last_active, SUM(matches) AS total_matches
              FROM user_activity GROUP BY user_id),
base AS (
    SELECT u.user_id, u.channel, u.device_os, u.gender,
           CASE WHEN u.photo_verified THEN 'Verified'
                WHEN u.profile_completed_date IS NOT NULL THEN 'Completed' ELSE 'Incomplete' END AS profile_status,
           CASE WHEN s.user_id IS NOT NULL THEN 'Paid' ELSE 'Free' END AS plan_type,
           CASE WHEN COALESCE(l.total_matches, 0) = 0 THEN 'No matches' WHEN l.total_matches <= 5 THEN '1-5 matches'
                ELSE '6+ matches' END AS match_band,
           CASE WHEN l.last_active < p.cutoff - 13 OR l.last_active IS NULL THEN 1 ELSE 0 END AS churned
    FROM users u CROSS JOIN params p
    LEFT JOIN last_seen l USING (user_id)
    LEFT JOIN (SELECT DISTINCT user_id FROM subscriptions) s USING (user_id)
    WHERE u.registered_date IS NOT NULL AND u.install_date <= p.cutoff - 30
),
seg AS (
    SELECT 'Channel' AS dimension, channel AS segment, churned FROM base
    UNION ALL SELECT 'Profile', profile_status, churned FROM base
    UNION ALL SELECT 'Plan', plan_type, churned FROM base
    UNION ALL SELECT 'Lifetime matches', match_band, churned FROM base
    UNION ALL SELECT 'Device', device_os, churned FROM base
    UNION ALL SELECT 'Gender', gender, churned FROM base
)
SELECT dimension, segment, COUNT(*) AS users, CAST(SUM(churned) AS INT) AS churned_users,
       ROUND(100.0 * SUM(churned) / COUNT(*), 1) AS churn_rate_pct,
       ROUND(100.0 * SUM(churned) / COUNT(*) - 100.0 * SUM(SUM(churned)) OVER (PARTITION BY dimension)
             / SUM(COUNT(*)) OVER (PARTITION BY dimension), 1) AS vs_dimension_avg_pp
FROM seg
GROUP BY dimension, segment
ORDER BY dimension, churn_rate_pct DESC;
