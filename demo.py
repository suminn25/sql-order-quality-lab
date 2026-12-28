import csv
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def sql(name):
    return (ROOT/'sql'/name).read_text(encoding='utf8')


def connect():
    db = sqlite3.connect(':memory:')
    db.executescript(sql('01_schema.sql') + sql('02_sample.sql'))
    return db


def main():
    db = connect()
    try:
        for filename in ('03_quality.sql', '04_monthly.sql', '05_retention.sql'):
            result = db.execute(sql(filename), {'last_month':'2026-03'})
            path = ROOT/'results'/filename.replace('.sql','.csv')
            with path.open('w', encoding='utf-8-sig', newline='') as f:
                writer = csv.writer(f)
                writer.writerow([col[0] for col in result.description])
                writer.writerows(result)
    finally:
        db.close()


if __name__ == '__main__':
    main()
