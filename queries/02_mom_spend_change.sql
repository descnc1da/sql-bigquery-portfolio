WITH monthly_spend AS (
    SELECT
        c.channel,
        FORMAT_DATE('%Y-%m', DATE(s.date)) AS month,
        SUM(s.spend) AS total_spend
    FROM `bigquery-project-501012.marketing_portfolio.daily_ad_spend` s
    JOIN `bigquery-project-501012.marketing_portfolio.campaigns` c
        ON s.campaign_id = c.campaign_id
    WHERE s.clicks IS NOT NULL
    GROUP BY c.channel, month
),

month_over_month AS (
    SELECT
        channel,
        month,
        total_spend,
        LAG(total_spend) OVER (
            PARTITION BY channel
            ORDER BY month
        ) AS prev_month_spend
    FROM monthly_spend
)

SELECT
    channel,
    month,
    ROUND(total_spend, 2) AS total_spend,
    ROUND(prev_month_spend, 2) AS prev_month_spend,
    ROUND(total_spend - prev_month_spend, 2) AS spend_change,
    ROUND(
        SAFE_DIVIDE(
            (total_spend - prev_month_spend),
            prev_month_spend
        ) * 100, 1
    ) AS pct_change
FROM month_over_month
ORDER BY channel, month;