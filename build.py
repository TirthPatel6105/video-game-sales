"""Build the local SQLite database and Power BI extract. Python 3.10+, no pip installs."""
import csv
import hashlib
import math
import sqlite3
import statistics
from datetime import date
from pathlib import Path

BASE = Path(__file__).resolve().parent
DATA = BASE / "data"
SOURCE = DATA / "vgchartz-2024.csv"
EXPECTED = "57b8691bd1e6053c175b2481d4300ff88a4dff7f8b047a650c912d70fa9eadab"
COLUMNS = ("img title console genre publisher developer critic_score total_sales "
           "na_sales jp_sales pal_sales other_sales release_date last_update").split()


def read_source():
    with SOURCE.open(encoding="utf-8-sig", newline="") as f:
        reader = csv.reader(f)
        if next(reader) != COLUMNS:
            raise ValueError("Expected the 14 original headers in their original order.")
        for number, row in enumerate(reader, 1):
            if len(row) != 14:
                raise ValueError(f"Check record {number}: wrong column count")
            fields = [cell.strip() or None for cell in row]
            for i in range(6, 12):
                if fields[i] is not None:
                    value = float(fields[i])
                    if not math.isfinite(value) or value < 0 or (i == 6 and value > 10):
                        raise ValueError(f"Check record {number}, {COLUMNS[i]}")
                    fields[i] = value
            for i in (12, 13):
                if fields[i]:
                    date.fromisoformat(fields[i])
            yield (number, *fields)


def main():
    if not SOURCE.exists():
        raise SystemExit(f"Copy the input here first: {SOURCE}")
    checksum = hashlib.sha256(SOURCE.read_bytes()).hexdigest()
    print("Input SHA-256", checksum)
    # Construct in memory. Existing exports are only refreshed after validation.
    db = sqlite3.connect(":memory:")
    types = [c + (" REAL" if 6 <= i <= 11 else " TEXT") for i, c in enumerate(COLUMNS)]
    db.execute("CREATE TABLE raw (row_id INTEGER PRIMARY KEY," + ",".join(types) + ")")
    db.executemany("INSERT INTO raw VALUES (" + ",".join(["?"] * 15) + ")", read_source())
    db.commit()
    db.executescript((BASE / "01_model.sql").read_text(encoding="utf-8"))
    def val(sql):
        return db.execute(sql).fetchone()[0]

    # Re-run the analysis queries, even on a clean machine.
    queries = (BASE / "02_analysis.sql").read_text(encoding="utf-8").split(";")
    results = []
    for q in queries:
        if q.strip():
            results.append(db.execute(q).fetchall())
    n, xy, xx, yy = results[6][0]
    r = xy / math.sqrt(xx * yy) if xx * yy else None
    checks = [
        ("All records", val("SELECT count(*) FROM games"),64016),
        ("Full repeats",val("SELECT count(*) FROM raw")-val(
            "SELECT count(*) FROM (SELECT DISTINCT "+",".join(COLUMNS)+" FROM raw)"),0),
        ("Reported",val("SELECT count(*) FROM reported"),18922),
        ("Recorded zero",val("SELECT count(*) FROM reported WHERE sales_m=0"),1352),
        ("Missing year with sales",val("SELECT count(*) FROM reported WHERE release_year IS NULL"),90),
        ("Sales in M",val("SELECT round(sum(sales_m),2) FROM reported"),6605.91),
        ("Reported median",statistics.median(x[0] for x in db.execute("SELECT sales_m FROM reported")),0.12),
        ("Paired",n,4126),
        ("Pearson",round(r,6) if r is not None else None,0.281166),
        ("Repeated key rows",val("SELECT count(*) FROM reported WHERE sales_key_count>1"),123),
        ("One per key, max scenario",results[5][0][3],6596.28),
        ("All regions present",val("SELECT count(*) FROM reported WHERE na_m+jp_m+pal_m+other_m IS NOT NULL"),2222),
        ("GTA V",val("SELECT round(sum(sales_m),2) FROM reported WHERE title='Grand Theft Auto V'"),64.29),
        ("2020 scored mean",val("SELECT avg(critic_score) FROM paired WHERE release_year=2020"),6.25),
        ("Sports 1M+",val("SELECT count(*) FROM reported WHERE genre='Sports' AND sales_m>=1"),292),
        ("2024 with sales",val("SELECT count(*) FROM reported WHERE release_year=2024"),0)
    ]
    failed = False
    for label, value, expected in checks:
        print("PASS" if value == expected else "CHECK", label, value, "expected", expected)
        failed |= value != expected
    if failed:
        raise SystemExit("Different input or logic. Investigate before replacing generated data.")
    if checksum != EXPECTED:
        print("WARNING: the file hash differs from the reference. Check version and line endings.")
    with sqlite3.connect(DATA / "games.sqlite") as target:
        db.backup(target)
    target.close()
    cur = db.execute("SELECT * FROM games ORDER BY row_id")
    with (DATA / "games.csv").open("w",encoding="utf-8-sig",newline="") as out:
        writer = csv.writer(out)
        writer.writerow([x[0] for x in cur.description])
        writer.writerows(cur)
    db.close()
    print("Ready:", DATA / "games.csv")


if __name__ == "__main__":
    main()
