"""Builds food_delivery.db and prints the result of every query."""
import sqlite3
from pathlib import Path

BASE = Path(__file__).parent
db_path = BASE / "food_delivery.db"
db_path.unlink(missing_ok=True)  # start fresh every run

con = sqlite3.connect(db_path)
for file in ("01_schema.sql", "02_insert_data.sql"):
    con.executescript((BASE / "sql" / file).read_text())

# Each query starts with a line like "-- Q1. title"
blocks = (BASE / "sql" / "03_queries.sql").read_text().split("-- Q")[1:]
for block in blocks:
    title, query = block.split("\n", 1)
    cur = con.execute(query)
    print("\nQ" + title)
    print(" | ".join(col[0] for col in cur.description))
    for row in cur.fetchall():
        print(" | ".join(str(value) for value in row))

con.close()
