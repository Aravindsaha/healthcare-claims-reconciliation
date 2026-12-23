"""Reproduce the small synthetic report using SQLite >= 3.39.
PostgreSQL scripts remain the project source of truth."""
import csv
import sqlite3
from pathlib import Path
root = Path(__file__).parent
con = sqlite3.connect(":memory:")
con.executescript((root / "01_setup.sql").read_text())
cur = con.execute((root / "02_payer_reconciliation.sql").read_text())
headers = [c[0] for c in cur.description]
rows = cur.fetchall()
assert len(headers) == 15
assert len(rows) == 5
assert [r[0] for r in rows] == ["Northstar Health", "Meridian Benefits", "Summit Care", "Harbor Mutual", "Prairie Shield"]
assert all(r[1] == r[2] + r[3] + r[4] and r[2] == r[5] + r[6] and r[6] == r[7] + r[8] + r[9] and r[14] == r[12] + r[13] for r in rows)
totals = tuple(sum(r[i] for r in rows) for i in range(1,15))
assert totals == (17,9,4,4,3,6,3,1,2,24700,19050,800,950,1750), totals
checks = (root / "03_quality_checks.sql").read_text().split(";")
results = [con.execute(s).fetchall() for s in checks if s.strip()]
assert results[:3] == [[], [], []]
assert results[3] == [(17,13,13,9)]
with (root / "payer_reconciliation.csv").open("w", newline="") as f:
    out=csv.writer(f); out.writerow(headers); out.writerows(rows)
print("PASS: 15 columns, 5 payers, 17 claims; all control totals and data-quality checks.")
