# Marketing campaign analytics — SQL & BigQuery portfolio project
I created this project to demonstrate handling of channel and campaign ad spend to make efficient budget decisions. This project uses SQL to extract insights from raw campaign data.

## What This Project Demonstrates
- Multi-table joins across a realistic ad-campaign schema
- Window functions: rolling averages, LAG-based period comparisons, RANK()
- CTEs to stage complex logic cleanly rather than nesting subqueries
- Real-world data quality handling: NULL tracking gaps, duplicate rows from
  pipeline double-fires, SAFE_DIVIDE for zero-denominator ratio metrics
- AI-generated SQL audit: catching and correcting what an LLM gets wrong
  (see section below)

## Dataset
Synthetic ad campaign data generated in Python (numpy/pandas) to mirror
real ad platform exports across three channels: Search, Social, and Display.

Two tables, designed to require joins:

**campaigns** (12 rows)
| column | type | description |
|---|---|---|
| campaign_id | INT | primary key |
| campaign_name | STRING | human-readable name |
| channel | STRING | Search / Social / Display |
| utm_campaign | STRING | UTM tag for GA4 join |
| start_date | DATE | campaign start |
| end_date | DATE | campaign end |
| budget | FLOAT | total allocated budget |

**daily_ad_spend** (643 rows, incl. intentional duplicates + NULLs)
| column | type | description |
|---|---|---|
| campaign_id | INT | foreign key → campaigns |
| date | DATE | spend date |
| impressions | INT | daily impressions |
| clicks | INT | daily clicks (NULL = tracking gap) |
| spend | FLOAT | daily spend in USD |

Data generation script: `generate_synthetic_data.py`

Deliberate data quality issues injected:
- ~3% of clicks values set to NULL (simulating tracking gaps)
- ~2% of rows duplicated (simulating pipeline double-fire exports)
These are handled explicitly in the queries below.

## Queries

### 01 — Rolling 7-Day Average Spend by Channel
`queries/01_rolling_7d_avg_spend.sql`

**Question:** How is each channel's daily spend trending over a rolling 7-day window?

Uses a CTE to aggregate to channel/day level first, then applies a window
function (`AVG ... ROWS BETWEEN 6 PRECEDING AND CURRENT ROW`) to smooth
daily volatility. NULL clicks rows excluded before aggregation.

### 02 — Month-over-Month Spend Change by Channel
`queries/02_mom_spend_change.sql`

**Question:** Which channels grew or shrank in spend vs the previous month,
and by how much in absolute and percentage terms?

Two CTEs: first aggregates to monthly totals, second applies `LAG()` to pull
the previous month's figure into the same row. `SAFE_DIVIDE` used for
percentage change to handle zero-denominator edge case cleanly.

### 03 — Campaign Performance Ranking (ROAS Proxy)
`queries/03_campaign_ranking_roas_proxy.sql`

**Question:** Which campaigns deliver the best return on spend, ranked both
within their channel and overall?

Three CTEs: aggregate campaign totals → deduplicate (`SELECT DISTINCT *` to
remove pipeline duplicates before rollup) → rank using `RANK() OVER
(PARTITION BY channel ...)` and `RANK() OVER (ORDER BY ...)`.

Metrics: CTR%, CPC, clicks-per-spend (ROAS proxy — note: real ROAS requires
revenue data not available in this dataset), budget utilisation %.
