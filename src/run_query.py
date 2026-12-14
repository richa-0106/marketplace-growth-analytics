import sqlite3
import sys
from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
con = sqlite3.connect(ROOT / "olist.db")
text = Path(sys.argv[1]).read_text(encoding="utf-8")

for stmt in text.split(";"):
    if not stmt.strip():
        continue
    print("\n" + "-" * 60)
    print(stmt.strip().splitlines()[0])
    print(pd.read_sql(stmt, con).to_string(index=False))