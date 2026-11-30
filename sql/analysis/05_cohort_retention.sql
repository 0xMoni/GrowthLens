-- Q: Which install cohorts stay active over time? (monthly cohort x week-since-install)
-- Cell = % of the cohort active at least once in that week. Weeks not yet fully
-- observable for every member of the cohort are left NULL (shown blank in the heatmap).
WITH cohort AS (
    SELECT user_id, install_date, CAST(DATE_TRUNC('month', install_date) AS DATE) AS cohort_month
    FROM users
),
sizes AS (
    SELECT cohort_month, COUNT(*) AS cohort_size, MAX(install_date) AS last_install
    FROM cohort GROUP BY cohort_month
),
weeks AS (
    SELECT c.cohort_month, CAST(FLOOR((a.activity_date - c.install_date) / 7.0) AS INT) AS week_number,
           COUNT(DISTINCT a.user_id) AS active_users
    FROM cohort c JOIN user_activity a USING (user_id)
    WHERE CAST(FLOOR((a.activity_date - c.install_date) / 7.0) AS INT) BETWEEN 0 AND 12
    GROUP BY c.cohort_month, CAST(FLOOR((a.activity_date - c.install_date) / 7.0) AS INT)
)
SELECT w.cohort_month, s.cohort_size, w.week_number,
       CASE WHEN s.last_install + (w.week_number * 7 + 6) <= DATE '2026-11-27'
            THEN ROUND(100.0 * w.active_users / s.cohort_size, 1) END AS retention_pct
FROM weeks w JOIN sizes s USING (cohort_month)
ORDER BY w.cohort_month, w.week_number;
