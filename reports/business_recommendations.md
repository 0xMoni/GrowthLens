# GrowthLens: Business Recommendations

**Scope:** Synthetic dating-app data, 50,000 installs, 1 Jun to 27 Nov 2026.
**Source:** Every number below comes from a query in `sql/analysis/` (file noted in brackets).
**Important:** The dataset is synthetic. The behaviour patterns were designed into the generator, so these findings show the *analytical method*. They are not facts about any real company.

---

## Executive summary

| KPI | Value |
| --- | ---: |
| Installs | 50,000 |
| Paid conversion (payers / installs) | 6.82% |
| Marketing spend | ₹57.4 L |
| Blended CAC (spend / all installs) | ₹115 |
| Paid-channel CAC (spend / non-organic installs) | ₹144 |
| Revenue to date | ₹71.7 L |
| ROAS (revenue to date / spend) | 1.25 |
| D1 / D7 / D30 retention | 36.3% / 29.2% / 14.2% |

`[01_executive_kpis]`

The business makes money on its marketing (ROAS 1.25), but the average hides a lot of variation. **One channel loses ~63 paise of every rupee it spends, while another returns 3×.** The biggest lever is not acquisition at all. It is getting new users their first matches in week one.

---

## 1. Move budget out of "Others" and into Referral

| Channel | Share of installs | CAC | Paid conv. | Cost per payer | ROAS | D30 retention |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Referral | 11.8% | ₹62 | 9.18% | ₹676 | **3.05** | 21.3% |
| Google | 22.1% | ₹168 | 8.99% | ₹1,870 | 1.13 | 16.3% |
| Instagram | 33.9% | ₹136 | 5.36% | ₹2,546 | 0.83 | 11.2% |
| Others (FB, YouTube, Snap, affiliates) | 12.1% | ₹198 | 3.44% | ₹5,758 | **0.37** | 7.8% |
| Organic | 20.1% | – | 7.54% | – | – | 16.5% |

`[03_channel_performance]`

- **Others** is the most expensive channel *and* brings the lowest-quality users: the worst conversion, the worst retention and the highest churn (91.1%, `[09_churn_analysis]`). All four of its campaigns have ROAS between 0.33 and 0.44 `[04_campaign_performance]`.
- **Referral** users cost less than half the average paid CAC (₹62 vs ₹144), convert better and are the most likely to stay.

**Recommendation:** Pause FB_Lookalike and Affiliate_Network now. Move about 50% of the Others budget (≈₹6 L) into the referral programme.
**Expected impact:** Assume referral returns are only *half* as good at the higher spend (ROAS ≈1.5, since it will saturate). Moving ₹6 L would then produce about ₹9 L of revenue instead of ₹2.2 L, roughly **+₹6.8 L**. Test this with a staged increase before committing the full amount.

## 2. Within paid channels, buy intent, not reach

- **Google:** Intent-led search campaigns work best. GS_MarriageMinded has ROAS 1.57 and brand search 1.24. The broad UAC_Android_Install campaign is at 0.89, with CAC of ₹204. Cap UAC and move that spend to high-intent keywords.
- **Instagram:** IG brings the most installs (34%), but none of its campaigns clears ROAS 1.2. The influencer collaboration (1.16) clearly beats Reels Weekend (0.75), which is the largest single line of spend (₹11.7 L). Shift Reels budget into influencer creative, and judge Instagram on *cost per payer*, not installs.

## 3. The biggest lever: get every new user a match in week one

| Matches in first 7 days | Registered users | Paid conversion |
| --- | ---: | ---: |
| 0 | 8,244 | 1.16% |
| 1–2 | 9,804 | 2.75% |
| 3–5 | 8,110 | 5.22% |
| 6–10 | 6,027 | 12.11% |
| 11+ | 6,441 | **29.37%** |

`[08_subscription_drivers]`

Paid conversion rises 25× from the zero-match group to the 11+ group. Churn follows the same pattern: 99.5% of users with no matches leave, compared with 78.2% of users with 6+ `[09_churn_analysis]`. **21% of registered users got no match at all in their first week.**

**Recommendations:**
- Show new profiles more often for their first 72 hours ("new member boost").
- Send a nudge if a user has no match by day 3: suggest better photos, wider preferences, or a free intro.
- Make "first-week matches" a tracked product KPI alongside D7 retention.

*Caveat:* this is correlation. Users who get many matches may also be more attractive or more engaged. Run an A/B test of the profile boost before assuming the whole uplift is caused by matches.

## 4. Fix the two biggest drops in the funnel

| Stage | Users | % of installs | Lost at this step |
| --- | ---: | ---: | ---: |
| App installs | 50,000 | 100% | – |
| Registrations | 38,626 | 77.3% | 11,374 |
| Profile completed | 29,842 | 59.7% | 8,784 |
| Got first match | 28,178 | 56.4% | 1,664 |
| Week-1 active | 26,761 | 53.5% | 1,417 |
| Paid subscribers | 3,411 | 6.8% | – |

`[02_conversion_funnel]`

- Over 40% of installs never finish a profile. Incomplete profiles convert at **1.81%**, against **12.76%** for completed and photo-verified profiles `[08_subscription_drivers]`.
- **Recommendation:** Show onboarding as a progress bar and save progress between steps. Make photo verification a reward rather than a hurdle, for example a "verified" badge plus more visibility. If one in four incomplete profiles were completed and then converted like the "completed, not verified" group (8.56%), that would mean about 2,200 more completed profiles and **~150 extra payers**.

## 5. Protect the paid base and push longer plans

- Paid users churn at 49.9% versus 90.7% for free users `[09_churn_analysis]`. Each paying user is worth protecting.
- 1-month plans make up 42.6% of revenue and renew 51.2% of the time. 3-month plans renew 22.9% of the time `[11_revenue_by_plan]`. (No 6-month plan has reached its renewal date yet, so its renewal rate is unknown.)
- **Recommendation:** Offer 1-month renewers a discounted 3-month plan at the point of renewal, and send a "here's what you'll lose" reminder 5 days before expiry. Renewal revenue is already ₹4.0 L/month and growing `[12_revenue_monthly]`.

## 6. Tier-2 cities have a liquidity problem, not a demand problem

| City group | Matches per active day | Paid conv. | ARPU |
| --- | ---: | ---: | ---: |
| Tier 1 (Bangalore, Delhi NCR, Mumbai, Hyderabad, Pune, Chennai, Kolkata) | 2.00–2.21 | 6.8–8.2% | ₹147–170 |
| Tier 2 (Ahmedabad, Kochi, Lucknow, Jaipur, Indore, Chandigarh) | 1.49–1.62 | 3.9–5.0% | ₹78–103 |

`[10_geo_analysis]`

Tier-2 users are about as active (8.7–9.6 active days vs 9.8–10.4) but get ~25% fewer matches, because there are fewer people near them to match with. Spreading budget thinly across six tier-2 cities makes this worse.
**Recommendation:** Pick 2 tier-2 cities and concentrate spend there until matches per active day reach tier-1 levels. Then move to the next pair.

## 7. What's healthy

- Retention is **consistent across monthly cohorts**: week 1 is about 51% and week 4 about 23–24% for every cohort from June to October `[05_cohort_retention]`. Bigger campaigns, including the October–November festive push, did not bring in worse users.
- DAU has grown 5× since June (879 to 4,590), and stickiness (DAU/MAU) has risen from 20% to 32% `[06_engagement_monthly]`.
- iOS users convert at 11.9% versus 7.5% on Android, and users aged 35+ convert at 13.1% `[08_subscription_drivers]`. Both are worth testing as targeting segments.

---

## Limitations

1. **The data is synthetic.** The patterns were designed in, so this project demonstrates the analytical method, not real-world findings.
2. **ROAS is revenue to date.** Users acquired recently have had less time to pay, so recent campaigns (IG_Diwali_Love, REF_Festive_Bonus) are understated. A lifetime-value-based ROAS would be fairer.
3. **Last-touch attribution.** Each user is credited to one campaign. Organic installs probably include people influenced by paid ads.
4. **Correlation, not causation.** Recommendations 3 and 4 should be validated with A/B tests.
