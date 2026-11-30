# GrowthLens: Dating App Marketing & User Analytics

A data analysis project on a dating app's users and marketing. I look at where users come from, which campaigns pay off, where people drop off, who stays, and what makes them pay, then turn that into business recommendations.

**Tools:** SQL (PostgreSQL), Python, Excel, Power BI

**Live dashboard:** https://0xmoni.github.io/GrowthLens/dashboard/

> The data is synthetic (50,000 app installs, Jun–Nov 2026), generated with `scripts/generate_data.py`. It is not from any real company.

## Power BI report

![Power BI executive overview](docs/screenshots/powerbi_executive_overview.png)

More pages (marketing, engagement, retention, revenue) are in progress. All DAX measures are in [`powerbi/measures.dax`](powerbi/measures.dax).

## Key findings

- **6.82%** of installs became paying users. Marketing spend was ₹57.4 L and revenue ₹71.7 L (ROAS 1.25).
- **Referral is the best channel** (₹3.05 back per ₹1 spent). "Others" (FB, YouTube, Snap, affiliates) is the worst (₹0.37). Moving half that budget to referral could add about ₹6.8 L.
- **Early matches matter most.** Users with no matches in their first week convert at 1.2%; users with 11+ convert at 29.4%.
- **40% of users never finish their profile**, and they rarely pay (1.8% vs 12.8% for verified profiles).
- **Tier-2 cities** get about 25% fewer matches and 40% less revenue per user than tier-1 cities.

Full write-up: [`reports/business_recommendations.md`](reports/business_recommendations.md)

## What's in the repo

| Folder | Contents |
| --- | --- |
| `sql/` | Postgres schema and 13 analysis queries (funnel, channels, campaigns, cohorts, churn, revenue) |
| `scripts/` | Python scripts to generate, clean and analyse the data |
| `outputs/` | Query results as CSV and an Excel workbook |
| `reports/` | Business recommendations and data-quality log |
| `powerbi/` | DAX measures and report theme |
| `dashboard/` | The interactive web dashboard |
| `docs/` | Power BI and Excel cleaning notes |

## How to run

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/python scripts/generate_data.py
.venv/bin/python scripts/clean_data.py
.venv/bin/python scripts/run_analysis.py
.venv/bin/python scripts/build_dashboard.py
```

The SQL runs locally on DuckDB, so no database server is needed. To use PostgreSQL instead, run `sql/schema.sql` then `sql/load_postgres.sql`.

## Limitations

- The data is synthetic, so the findings show the method, not real-world results.
- Revenue is "to date", which understates recent campaigns.
- The findings are correlations; the big recommendations should be A/B tested first.
