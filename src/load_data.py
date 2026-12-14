import sqlite3
from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
DB = ROOT / "olist.db"

def main():
    files = sorted(RAW.glob("*.csv"))
    if not files:
        raise SystemExit(f"No CSV files found in {RAW}")
    con = sqlite3.connect(DB)
    for f in files:
        table = f.stem.replace("olist_", "").replace("_dataset", "")
        df = pd.read_csv(f)
        df.to_sql(table, con, if_exists="replace", index=False)
        print(f"{table:40s} {len(df):>10,} rows")
    con.close()

if __name__ == "__main__":
    main()