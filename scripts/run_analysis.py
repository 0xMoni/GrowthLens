"""
GrowthLens - run every query in sql/analysis/ and export the results.

The queries are written in PostgreSQL dialect. For a zero-setup local run this
script executes them on DuckDB (which accepts the same SQL); to run them on
Postgres instead, load the data with sql/schema.sql + sql/load_postgres.sql
and run each file with psql.

Outputs: outputs/<query>.csv for each query, plus outputs/growthlens_results.xlsx
(one sheet per query, for Excel review / Power BI import).
"""
from pathlib import Path

import duckdb
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
CLEAN, SQL, OUT = ROOT / "data" / "clean", ROOT / "sql" / "analysis", ROOT / "outputs"

TYPES = {
    "campaigns": "campaign_id INT, channel TEXT, campaign_name TEXT, start_date DATE, end_date DATE, spend_inr DECIMAL(12,2)",
    "users": "user_id INT, install_date DATE, channel TEXT, campaign_id INT, city TEXT, gender TEXT, age INT, "
             "device_os TEXT, registered_date DATE, profile_completed_date DATE, photo_verified BOOLEAN",
    "user_activity": "user_id INT, activity_date DATE, sessions INT, minutes_in_app DECIMAL(7,1), likes_sent INT, "
                     "matches INT, messages_sent INT",
    "subscriptions": "subscription_id INT, user_id INT, plan TEXT, start_date DATE, end_date DATE, "
                     "amount_inr DECIMAL(10,2), status TEXT",
}


def main():
    OUT.mkdir(exist_ok=True)
    con = duckdb.connect()
    for table, cols in TYPES.items():
        con.execute(f"CREATE TABLE {table} ({cols})")
        con.execute(f"COPY {table} FROM '{CLEAN / (table + '.csv')}' (HEADER)")

    results = {}
    for f in sorted(SQL.glob("*.sql")):
        df = con.execute(f.read_text()).df()
        results[f.stem] = df
        df.to_csv(OUT / f"{f.stem}.csv", index=False)
        print(f"\n=== {f.stem} ({len(df)} rows) ===")
        print(df.head(15).to_string(index=False))

    with pd.ExcelWriter(OUT / "growthlens_results.xlsx") as xl:
        for name, df in results.items():
            df.to_excel(xl, sheet_name=name[:31], index=False)
    print(f"\nWrote {len(results)} result sets to {OUT}")


if __name__ == "__main__":
    main()
