import numpy as np
import pandas as pd
from datetime import date, timedelta

np.random.seed(42)

# ---------------------------------------------------------------
# 1. Campaigns table
# ---------------------------------------------------------------
CHANNELS = ["Search", "Social", "Display"]
N_CAMPAIGNS_PER_CHANNEL = 4  # 12 campaigns total
START_DATE = date(2026, 1, 1)
TOTAL_DAYS = 90

campaigns = []
campaign_id_counter = 1

for channel in CHANNELS:
    for i in range(N_CAMPAIGNS_PER_CHANNEL):
        # stagger campaign start dates and lengths a bit
        start_offset = np.random.randint(0, 30)
        length = np.random.randint(20, TOTAL_DAYS - start_offset)
        c_start = START_DATE + timedelta(days=int(start_offset))
        c_end = c_start + timedelta(days=int(length))

        utm_campaign = f"{channel.lower()}_{c_start.strftime('%Y%m')}_{i+1:02d}"

        campaigns.append({
            "campaign_id": campaign_id_counter,
            "campaign_name": f"{channel} Campaign {i+1}",
            "channel": channel,
            "utm_campaign": utm_campaign,
            "start_date": c_start.isoformat(),
            "end_date": c_end.isoformat(),
            "budget": float(np.random.choice([2000, 5000, 8000, 12000, 20000])),
        })
        campaign_id_counter += 1

campaigns_df = pd.DataFrame(campaigns)

# ---------------------------------------------------------------
# 2. Daily ad spend table
# ---------------------------------------------------------------
# Realistic-ish ranges per channel (CTR %, CPC $)
CHANNEL_PROFILES = {
    "Search":  {"ctr_range": (0.02, 0.05), "cpc_range": (0.80, 3.00), "impressions_range": (2000, 9000)},
    "Social":  {"ctr_range": (0.01, 0.03), "cpc_range": (0.40, 1.50), "impressions_range": (5000, 20000)},
    "Display": {"ctr_range": (0.003, 0.012), "cpc_range": (0.20, 0.90), "impressions_range": (8000, 30000)},
}

rows = []
for _, c in campaigns_df.iterrows():
    profile = CHANNEL_PROFILES[c["channel"]]
    c_start = date.fromisoformat(c["start_date"])
    c_end = date.fromisoformat(c["end_date"])
    n_days = (c_end - c_start).days

    for d in range(n_days + 1):
        current_date = c_start + timedelta(days=d)

        impressions = int(np.random.uniform(*profile["impressions_range"]))
        ctr = np.random.uniform(*profile["ctr_range"])
        clicks = int(impressions * ctr)
        cpc = round(np.random.uniform(*profile["cpc_range"]), 2)
        spend = round(clicks * cpc, 2)

        # inject some realistic messiness on purpose:
        # ~3% chance of a NULL clicks value (tracking gap)
        if np.random.rand() < 0.03:
            clicks = None
        # ~2% chance of a duplicate row (common real-world export bug)
        is_duplicate_candidate = np.random.rand() < 0.02

        row = {
            "campaign_id": c["campaign_id"],
            "date": current_date.isoformat(),
            "impressions": impressions,
            "clicks": clicks,
            "spend": spend,
        }
        rows.append(row)
        if is_duplicate_candidate:
            rows.append(row.copy())  # intentional duplicate for edge-case practice

spend_df = pd.DataFrame(rows)

# ---------------------------------------------------------------
# 3. Save
# ---------------------------------------------------------------
campaigns_df.to_csv("campaigns.csv", index=False)
spend_df.to_csv("daily_ad_spend.csv", index=False)

print(f"campaigns.csv: {len(campaigns_df)} rows")
print(f"daily_ad_spend.csv: {len(spend_df)} rows")
print("\nSample campaigns:")
print(campaigns_df.head())
print("\nSample spend data:")
print(spend_df.head())
print(f"\nNULL clicks rows: {spend_df['clicks'].isna().sum()}")
print(f"Duplicate rows: {spend_df.duplicated().sum()}")