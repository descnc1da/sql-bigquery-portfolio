WITH campaign_totals AS (
    SELECT
        c.campaign_id,
        c.campaign_name,
        c.channel,
        c.budget,
        SUM(s.impressions)                  AS total_impressions,
        SUM(s.clicks)                       AS total_clicks,
        ROUND(SUM(s.spend), 2)              AS total_spend,
        ROUND(
            SAFE_DIVIDE(SUM(s.clicks), SUM(s.impressions)) * 100
        , 2)                                AS ctr_pct,
        ROUND(
            SAFE_DIVIDE(SUM(s.spend), SUM(s.clicks))
        , 2)                                AS cpc,
        ROUND(
            SAFE_DIVIDE(SUM(s.clicks), SUM(s.spend))
        , 4)                                AS clicks_per_spend
    FROM `bigquery-project-501012.marketing_portfolio.daily_ad_spend` s
    JOIN `bigquery-project-501012.marketing_portfolio.campaigns` c
        ON s.campaign_id = c.campaign_id
    WHERE s.clicks IS NOT NULL             -- exclude tracking-gap rows
    GROUP BY
        c.campaign_id,
        c.campaign_name,
        c.channel,
        c.budget
),

deduped AS (
    SELECT DISTINCT * FROM campaign_totals
),

ranked AS (
    SELECT
        *,
        ROUND(
            SAFE_DIVIDE(total_spend, budget) * 100
        , 1)                                AS budget_utilisation_pct,
        RANK() OVER (
            PARTITION BY channel
            ORDER BY clicks_per_spend DESC
        )                                   AS rank_within_channel,
        RANK() OVER (
            ORDER BY clicks_per_spend DESC
        )                                   AS rank_overall
    FROM deduped
)

SELECT
    rank_overall,
    rank_within_channel,
    channel,
    campaign_name,
    total_impressions,
    total_clicks,
    total_spend,
    ctr_pct,
    cpc,
    clicks_per_spend,
    budget,
    budget_utilisation_pct
FROM ranked
ORDER BY rank_overall;