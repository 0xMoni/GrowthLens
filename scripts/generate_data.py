"""
GrowthLens - synthetic dataset generator.

Creates a realistic but fully SYNTHETIC dataset for a dating app
(50,000 installs, Jun-Nov 2026). No real company or user data is used.

Behavioural patterns are deliberately embedded so the analysis has
something real to find:
  * channels differ in cost AND in user quality (retention, payment)
  * profile completion + photo verification drive matches
  * matches in the first 7 days drive retention and paid conversion
  * iOS / older users / men pay more often; women receive more matches
  * a slice of "dirty" records is injected so the cleaning step is real

Outputs (data/raw/):  campaigns.csv, users.csv, user_activity.csv, subscriptions.csv
Usage:  python scripts/generate_data.py [--users 50000] [--seed 42]
"""
import argparse
from datetime import date, timedelta
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"

START = date(2026, 6, 1)
LAST_INSTALL = date(2026, 11, 27)
CUTOFF = date(2026, 11, 27)  # last day of observed data

CHANNELS = {
    # share of installs, registration rate, quality (engagement) boost, pay boost, target CAC (INR)
    "Instagram": dict(share=0.34, reg=0.72, quality=-0.10, pay=-0.10, cac=118),
    "Google":    dict(share=0.22, reg=0.83, quality=0.10, pay=0.35, cac=165),
    "Organic":   dict(share=0.20, reg=0.80, quality=0.15, pay=0.10, cac=0),
    "Referral":  dict(share=0.12, reg=0.87, quality=0.35, pay=0.20, cac=62),
    "Others":    dict(share=0.12, reg=0.65, quality=-0.30, pay=-0.35, cac=192),
}
# Campaigns per paid channel: (name, start, end)
CAMPAIGNS = {
    "Instagram": ["IG_Reels_Monsoon", "IG_Stories_SeriousDating", "IG_Influencer_Collab", "IG_Diwali_Love", "IG_Reels_Weekend"],
    "Google":    ["GS_Brand_Search", "GS_Generic_DatingApp", "GS_MarriageMinded", "UAC_Android_Install"],
    "Referral":  ["REF_GiveGet_Intro", "REF_Festive_Bonus"],
    "Others":    ["FB_Lookalike", "YT_PreRoll", "Snap_Lens_Test", "Affiliate_Network"],
}
CITIES = {  # city: (weight, tier)
    "Bangalore": (0.17, 1), "Mumbai": (0.14, 1), "Delhi NCR": (0.15, 1), "Hyderabad": (0.10, 1),
    "Pune": (0.08, 1), "Chennai": (0.08, 1), "Kolkata": (0.06, 1), "Ahmedabad": (0.05, 2),
    "Kochi": (0.045, 2), "Jaipur": (0.04, 2), "Lucknow": (0.035, 2), "Indore": (0.03, 2), "Chandigarh": (0.03, 2),
}
PLANS = {  # plan: (months, price INR, pick prob)
    "1 Month": (1, 999, 0.55),
    "3 Months": (3, 2199, 0.32),
    "6 Months": (6, 3499, 0.13),
}


def sigmoid(x):
    return 1 / (1 + np.exp(-x))


def build_campaigns(rng):
    rows, cid = [], 1
    total_days = (CUTOFF - START).days + 1
    for ch, names in CAMPAIGNS.items():
        for i, name in enumerate(names):
            # stagger campaigns across the 6 months; some always-on
            if name in ("GS_Brand_Search", "UAC_Android_Install", "REF_GiveGet_Intro", "IG_Reels_Weekend"):
                s, e = START, CUTOFF
            else:
                s = START + timedelta(days=int(rng.integers(0, 120)))
                e = min(CUTOFF, s + timedelta(days=int(rng.integers(35, 90))))
            if name == "IG_Diwali_Love":
                s, e = date(2026, 10, 10), date(2026, 11, 12)
            if name == "REF_Festive_Bonus":
                s, e = date(2026, 10, 15), date(2026, 11, 15)
            rows.append(dict(campaign_id=cid, channel=ch, campaign_name=name, start_date=s, end_date=e))
            cid += 1
    rows.append(dict(campaign_id=cid, channel="Organic", campaign_name="Organic (no campaign)",
                     start_date=START, end_date=CUTOFF))
    return pd.DataFrame(rows)


def main(n_users: int, seed: int):
    rng = np.random.default_rng(seed)
    RAW.mkdir(parents=True, exist_ok=True)
    campaigns = build_campaigns(rng)

    # ---------- install dates: growth trend + weekend lift + festive bump ----------
    days = pd.date_range(START, LAST_INSTALL, freq="D")
    t = np.arange(len(days)) / len(days)
    w = (1 + 0.9 * t) * np.where(days.day_of_week >= 5, 1.25, 1.0)
    w *= np.where((days >= "2026-10-15") & (days <= "2026-11-12"), 1.35, 1.0)
    install = days[rng.choice(len(days), size=n_users, p=w / w.sum())].date

    # ---------- channel & campaign attribution ----------
    ch_names = list(CHANNELS)
    channel = rng.choice(ch_names, size=n_users, p=[CHANNELS[c]["share"] for c in ch_names])
    campaign_id = np.zeros(n_users, dtype=int)
    for ch in ch_names:
        cands = campaigns[campaigns.channel == ch]
        idx = np.where(channel == ch)[0]
        for i in idx:
            d = install[i]
            live = cands[(cands.start_date <= d) & (cands.end_date >= d)]
            if live.empty:
                live = cands
            campaign_id[i] = live.campaign_id.values[rng.integers(0, len(live))]

    city_names = list(CITIES)
    city = rng.choice(city_names, size=n_users, p=np.array([CITIES[c][0] for c in city_names]) / sum(CITIES[c][0] for c in city_names))
    tier = np.array([CITIES[c][1] for c in city])
    gender = rng.choice(["Male", "Female", "Non-binary"], size=n_users, p=[0.68, 0.31, 0.01])
    age = np.clip(np.round(rng.normal(28.5, 4.2, n_users)), 21, 45).astype(int)
    os_ = rng.choice(["Android", "iOS"], size=n_users, p=[0.71, 0.29])

    ch_reg = np.array([CHANNELS[c]["reg"] for c in channel])
    ch_q = np.array([CHANNELS[c]["quality"] for c in channel])
    ch_pay = np.array([CHANNELS[c]["pay"] for c in channel])

    registered = rng.random(n_users) < ch_reg
    profile_completed = registered & (rng.random(n_users) < sigmoid(1.15 + 1.2 * ch_q + 0.15 * (os_ == "iOS")))
    verified = profile_completed & (rng.random(n_users) < 0.55)

    # ---------- latent engagement & match rate ----------
    female = gender == "Female"
    match_rate = np.exp(rng.normal(-1.6, 0.6, n_users)) * np.where(female, 2.8, 1.0) \
        * np.where(verified, 1.6, 1.0) * np.where(tier == 1, 1.15, 0.9)
    engage = rng.normal(0, 0.7, n_users) + ch_q + 0.25 * verified + 0.1 * (os_ == "iOS")

    users_rows, act_rows, sub_rows = [], [], []
    sub_id = 1
    for i in range(n_users):
        inst = install[i]
        max_day = (CUTOFF - inst).days
        reg_at = inst if registered[i] else None
        if not registered[i]:
            users_rows.append((i + 1, inst, channel[i], campaign_id[i], city[i], gender[i], age[i], os_[i],
                               None, None, False))
            continue
        # active-day probability and lifetime (days until churn)
        p_day = sigmoid(-0.55 + 0.9 * engage[i] + (0.5 if profile_completed[i] else -0.9))
        life_mean = 3 + 34 * sigmoid(1.5 * engage[i] + (0.4 if profile_completed[i] else -1.6))
        lifetime = int(rng.exponential(life_mean)) + 1

        def gen_days(d_from, d_to, p):
            span = np.arange(d_from, min(d_to, max_day) + 1)
            return span[rng.random(len(span)) < p]

        active = gen_days(1, lifetime, p_day)
        active = np.concatenate(([0], active))  # always active on install day once registered
        rate = match_rate[i] if profile_completed[i] else match_rate[i] * 0.25
        sessions = rng.poisson(2.2, len(active)) + 1
        matches = rng.poisson(rate * sessions)
        first7 = int(matches[active <= 6].sum())

        # ---------- paid conversion ----------
        logit = (-5.05 + 0.28 * min(first7, 10) + ch_pay[i] + 0.55 * (os_[i] == "iOS")
                 + 0.05 * (age[i] - 28) + 0.6 * (gender[i] == "Male") - 0.45 * female[i]
                 + 0.35 * profile_completed[i] + 0.4 * (tier[i] == 1))
        paid = rng.random() < sigmoid(logit)
        pay_day = None
        if paid:
            cand = active[active <= 30]
            pay_day = int(cand[min(len(cand) - 1, int(rng.exponential(2.5)))])
            # paying users stay longer and are more active afterwards
            extra = int(rng.exponential(45)) + 15
            more = gen_days(lifetime + 1, lifetime + extra, min(0.9, p_day + 0.15))
            active = np.unique(np.concatenate((active, more, gen_days(pay_day, lifetime, min(0.9, p_day + 0.15)))))
            sessions = rng.poisson(2.6, len(active)) + 1
            matches = rng.poisson(rate * 1.3 * sessions)
            lifetime += extra

        likes = rng.poisson(6 * sessions) * np.where(female[i], 0.6, 1.0)
        msgs = rng.poisson(np.maximum(matches, 0) * 3 + 0.3 * sessions)
        minutes = np.round(sessions * rng.gamma(3.0, 2.8, len(active)), 1)
        for k, d in enumerate(active):
            act_rows.append((i + 1, inst + timedelta(days=int(d)), int(sessions[k]), float(minutes[k]),
                             int(likes[k]), int(matches[k]), int(msgs[k])))

        if paid:
            start = inst + timedelta(days=pay_day)
            plan = rng.choice(list(PLANS), p=[v[2] for v in PLANS.values()])
            end_life = inst + timedelta(days=lifetime)
            while start <= CUTOFF:
                months, price, _ = PLANS[plan]
                end = start + timedelta(days=30 * months)
                renews = (end <= CUTOFF) and (end <= end_life) and (rng.random() < 0.62)
                sub_rows.append((sub_id, i + 1, plan, start, end, price, "renewed" if renews else
                                 ("active" if end > CUTOFF else "expired")))
                sub_id += 1
                if not renews:
                    break
                start = end
        users_rows.append((i + 1, inst, channel[i], campaign_id[i], city[i], gender[i], age[i], os_[i],
                           reg_at, inst + timedelta(days=int(rng.integers(0, 3))) if profile_completed[i] else None,
                           bool(verified[i])))

    users = pd.DataFrame(users_rows, columns=["user_id", "install_date", "channel", "campaign_id", "city", "gender",
                                              "age", "device_os", "registered_date", "profile_completed_date",
                                              "photo_verified"])
    activity = pd.DataFrame(act_rows, columns=["user_id", "activity_date", "sessions", "minutes_in_app",
                                               "likes_sent", "matches", "messages_sent"])
    subs = pd.DataFrame(sub_rows, columns=["subscription_id", "user_id", "plan", "start_date", "end_date",
                                           "amount_inr", "status"])

    # ---------- campaign spend: calibrated to target CAC, spread over live days ----------
    spend_rows = []
    attributed = users.groupby("campaign_id").size()
    for _, c in campaigns.iterrows():
        n = int(attributed.get(c.campaign_id, 0))
        cac = CHANNELS[c.channel]["cac"] * rng.uniform(0.75, 1.3)
        spend_rows.append(round(n * cac, -2))
    campaigns["spend_inr"] = spend_rows

    # ---------- inject realistic dirt (fixed by scripts/clean_data.py) ----------
    dirty = users.copy()
    n = len(dirty)
    city_variants = {"Bangalore": ["Bengaluru", "bangalore ", "BLR"], "Delhi NCR": ["Delhi", "New Delhi", "Gurgaon"],
                     "Mumbai": ["Bombay", "mumbai"], "Hyderabad": ["Hyd", "hyderabad"]}
    for canon, variants in city_variants.items():
        idx = dirty.index[(dirty.city == canon) & (rng.random(n) < 0.08)]
        dirty.loc[idx, "city"] = rng.choice(variants, size=len(idx))
    idx = dirty.sample(frac=0.04, random_state=seed).index
    dirty.loc[idx, "gender"] = dirty.loc[idx, "gender"].map({"Male": "M", "Female": "f", "Non-binary": "NB"})
    dirty["age"] = dirty["age"].astype("Float64")
    dirty.loc[dirty.sample(frac=0.015, random_state=seed + 1).index, "age"] = pd.NA
    dirty.loc[dirty.sample(n=60, random_state=seed + 2).index, "age"] = rng.choice([16, 17, 99, 120, 0], size=60)
    dirty.loc[dirty.sample(frac=0.01, random_state=seed + 3).index, "device_os"] = "ios"
    dupes = dirty.sample(n=310, random_state=seed + 4)
    dirty = pd.concat([dirty, dupes]).sample(frac=1, random_state=seed + 5).reset_index(drop=True)

    act_dirty = activity.copy()
    bad = act_dirty.sample(n=150, random_state=seed + 6).copy()
    bad["activity_date"] = [d - timedelta(days=int(x)) for d, x in zip(bad["activity_date"], rng.integers(5, 40, len(bad)))]
    neg = act_dirty.sample(n=80, random_state=seed + 7).index
    act_dirty.loc[neg, "minutes_in_app"] = -act_dirty.loc[neg, "minutes_in_app"]
    act_dirty = pd.concat([act_dirty, bad, act_dirty.sample(n=500, random_state=seed + 8)])

    campaigns.to_csv(RAW / "campaigns.csv", index=False)
    dirty.to_csv(RAW / "users.csv", index=False)
    act_dirty.to_csv(RAW / "user_activity.csv", index=False)
    subs.to_csv(RAW / "subscriptions.csv", index=False)
    print(f"campaigns={len(campaigns)} users(raw)={len(dirty)} activity(raw)={len(act_dirty)} subscriptions={len(subs)}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--users", type=int, default=50_000)
    ap.add_argument("--seed", type=int, default=42)
    a = ap.parse_args()
    main(a.users, a.seed)
