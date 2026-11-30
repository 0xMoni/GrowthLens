"""
GrowthLens - build the interactive HTML dashboard from outputs/*.csv.

Writes dashboard/index.html: one self-contained file (no internet needed),
so it opens straight from Finder and can be hosted on GitHub Pages.
Run after scripts/run_analysis.py.
"""
import json
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "outputs"


def main():
    data = {}
    for f in sorted(OUT.glob("*.csv")):
        df = pd.read_csv(f)
        data[f.stem] = json.loads(df.to_json(orient="records", date_format="iso"))
    html = (ROOT / "scripts" / "dashboard_template.html").read_text()
    html = html.replace("/*__DATA__*/", json.dumps(data, separators=(",", ":")))
    dest = ROOT / "dashboard" / "index.html"
    dest.parent.mkdir(exist_ok=True)
    dest.write_text(html)
    print(f"Wrote {dest} ({dest.stat().st_size / 1024:.0f} KB, {len(data)} datasets)")


if __name__ == "__main__":
    main()
