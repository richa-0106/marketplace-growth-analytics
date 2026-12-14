import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
con = sqlite3.connect(ROOT / "olist.db")
for f in sorted((ROOT / "sql" / "views").glob("*.sql")):
    con.executescript(f.read_text(encoding="utf-8"))
    print("built", f.name)
con.commit()
con.close()