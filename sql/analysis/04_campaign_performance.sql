-- Q: Which campaigns generate the best return, and which should be cut?
WITH rev AS (SELECT user_id, SUM(amount_inr) AS revenue FROM subscriptions GROUP BY user_id),
c AS (
    SELECT c.channel, c.campaign_name, c.start_date, c.end_date, c.spend_inr,
           COUNT(u.user_id)                         AS installs,
           COUNT(r.user_id)                         AS payers,
           COALESCE(SUM(r.revenue), 0)              AS revenue_inr
    FROM campaigns c
    LEFT JOIN users u ON u.campaign_id = c.campaign_id
    LEFT JOIN rev r   ON r.user_id = u.user_id
    WHERE c.channel <> 'Organic'
    GROUP BY c.channel, c.campaign_name, c.start_date, c.end_date, c.spend_inr
)
SELECT channel, campaign_name, start_date, end_date, spend_inr, installs,
       ROUND(spend_inr / NULLIF(installs, 0), 1)                AS cac_inr,
       payers,
       ROUND(100.0 * payers / NULLIF(installs, 0), 2)           AS paid_conversion_pct,
       ROUND(spend_inr / NULLIF(payers, 0), 0)                  AS cost_per_payer_inr,
       revenue_inr,
       ROUND(revenue_inr / NULLIF(spend_inr, 0), 2)             AS roas,
       RANK() OVER (PARTITION BY channel ORDER BY revenue_inr / NULLIF(spend_inr, 0) DESC) AS roas_rank_in_channel,
       RANK() OVER (ORDER BY revenue_inr / NULLIF(spend_inr, 0) DESC)                       AS roas_rank_overall
FROM c
ORDER BY roas DESC;
