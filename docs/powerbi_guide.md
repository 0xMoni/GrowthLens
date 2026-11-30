# Power BI build guide

This guide builds the 5-page GrowthLens dashboard from the cleaned CSVs. It takes about 3–4 hours.

## 0. Setup (Mac with an Apple chip)

1. **VMware Fusion 13.5 or later.** It runs only the **Arm** version of Windows 11; Fusion's *Get Windows from Microsoft* option downloads the right one. Install **VMware Tools** in Windows afterwards, which enables drag-and-drop and shared folders.
2. **Windows Update.** Install all updates before installing Power BI. Community reports say Power BI Desktop on Arm needs the 2025-09 cumulative update (KB5065789) or later.
3. **Power BI Desktop.** Install it from the Microsoft Store inside Windows. If visuals show *"Error fetching data for this visual"*, update Windows and Power BI first, then try the 32-bit installer from the Microsoft download page.
4. **Get the files in.** Drag `GrowthLens_PowerBI_kit.zip` from the Mac into the Windows VM and extract it, for example to `C:\GrowthLens`. Working from a local Windows folder is faster and more reliable than working over a shared folder.

## 1. Load the data

Choose **Get Data → Text/CSV** and load these files from the kit's `data` folder: `users`, `user_activity`, `subscriptions` and `campaigns`.

Click **Transform Data** (not Load) and check the column types:
- All `*_date` columns are **Date**.
- `spend_inr`, `amount_inr` and `minutes_in_app` are **Decimal number**.
- `photo_verified` is **True/False**.
- `age` is **Whole number**. Its blanks stay null.

Also load `05_cohort_retention.csv` and `12_revenue_monthly.csv` from the kit. These pre-aggregated tables feed the cohort heatmap and the new-vs-renewal chart. Then click **Close & Apply**.

Apply the theme: **View → Themes → Browse for themes → `GrowthLens_theme.json`**.

## 2. Model (star schema)

First create the `Date` table from section 1 of `powerbi/measures.dax`. Then build the relationships in **Model view**:

| From | To | Cardinality | Notes |
| --- | --- | --- | --- |
| `users[campaign_id]` | `campaigns[campaign_id]` | many → one | |
| `user_activity[user_id]` | `users[user_id]` | many → one | |
| `subscriptions[user_id]` | `users[user_id]` | many → one | |
| `users[install_date]` | `Date[Date]` | many → one | **active**: drives acquisition visuals |
| `user_activity[activity_date]` | `Date[Date]` | many → one | inactive; turned on with `USERELATIONSHIP` |
| `subscriptions[start_date]` | `Date[Date]` | many → one | inactive; turned on with `USERELATIONSHIP` |

## 3. Calculated columns and measures

All the DAX is in **`powerbi/measures.dax`**, in the order to create it: the date table, then the calculated columns on `users`, then the measures in a `_Measures` table. Paste each block into **New column** or **New measure** in turn.

**Rule for marketing visuals:** put **`campaigns[channel]`** and **`campaigns[campaign_name]`** on axes and slicers, *not* `users[channel]`. Spend lives in `campaigns`, and filters only flow from `campaigns` to `users`. A `users[channel]` slicer would leave spend unfiltered and give a wrong CAC and ROAS.

**Check:** with no filters applied, put the KPI measures on cards. They should match `outputs/01_executive_kpis.csv`: 50,000 installs, 6.82% paid conversion, ROAS 1.25, and D1 / D7 / D30 retention of 36.3% / 29.2% / 14.2%. If they don't, a relationship or a column type is wrong. Fix that before building any pages.

## 4. Pages

| Page | Visuals |
| --- | --- |
| **1. Executive overview** | KPI cards for Installs, Paid Conversion %, CAC, ROAS, D30 Retention % (each with MoM %). Line chart of Installs and Revenue (by booking date) by month. Funnel visual: Installs, Registrations, Profiles Completed, Paid Subscribers. |
| **2. Marketing analytics** | Clustered bar of Spend vs Revenue by channel. Table of campaigns with CAC, Cost per Payer and ROAS, using conditional formatting so ROAS < 1 shows red. Scatter of CAC (x) vs Paid Conversion % (y), with bubble size = Spend and one bubble per campaign. |
| **3. User engagement** | Line chart of DAU with a 7-day average by date. Cards for MAU, Stickiness % and Sessions per Active Day. Bar chart of matches per active day by city, coloured by City Tier. |
| **4. Retention & churn** | Cohort heatmap: a matrix with rows = install month, columns = `week_number`, values = retention %. Import `outputs/05_cohort_retention.csv` as its own table for this. D1/D7/D30 cards. Bar chart of paid conversion by First Week Match Band. |
| **5. Revenue analytics** | Donut of Revenue by plan. Stacked column of new vs renewal revenue by month (import `outputs/12_revenue_monthly.csv`). ARPU by city tier. ARPPU card. |

**Slicers (synced across all pages):** Date range (`Date[Date]`), channel (`campaigns[channel]`), city tier, device OS, gender.

**Design:** Use one accent colour for "good" and one for "bad", grey for everything else, and the same channel colours on every page. Add a footer on each page: *"Synthetic data, for portfolio purposes only."*

## 5. Publish

Save the report as `GrowthLens.pbix`. Export each page as a PNG to `docs/screenshots/` for the README. If you publish to the web, use a personal workspace and the "Publish to web" link.
