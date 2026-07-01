WITH daily_channel_spend AS (
    SELECT
        c.channel,
        s.date,
        SUM(s.spend) AS total_daily_spend
    FROM `bigquery-project-501012.marketing_portfolio.daily_ad_spend` s
    JOIN `bigquery-project-501012.marketing_portfolio.campaigns` c
        ON s.campaign_id = c.campaign_id
    WHERE s.clicks IS NOT NULL  -- exclude tracking-gap rows
    GROUP BY c.channel, s.date
)

SELECT
    channel,
    date,
    total_daily_spend,
    ROUND(
        AVG(total_daily_spend) OVER (
            PARTITION BY channel
            ORDER BY date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    ) AS rolling_7d_avg_spend
FROM daily_channel_spend
ORDER BY channel, date;