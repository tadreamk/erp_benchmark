"""Regenerate docs/research/schemas/ from the live database catalog.

Writes one <table>.md per research table (columns, constraints, foreign keys, inbound
references, indexes) plus README.md, the index grouped by the seed file that fills each
table. Row counts are read from the database, so seed it first.

    python3 docs/research/schemas/generate.py                 # uses ERP_RESEARCH_DB
    ERP_RESEARCH_DB=erp_e1_sandbox python3 docs/research/schemas/generate.py

Tables without a seed file are skipped. Every other <table>.md in
this folder is deleted first, so a dropped table cannot leave a stale page behind.
"""

import os
import re
from pathlib import Path

import psycopg

HERE = Path(__file__).resolve().parent
SQL = HERE.parent / "sql"
DB = os.environ.get("ERP_RESEARCH_DB", "api_gateway_erp_v2_research")
CONTYPE_ORDER = {"p": "PRIMARY KEY", "u": "UNIQUE", "c": "CHECK", "x": "EXCLUDE"}


def seed_files():
    """{table: seed file name}, from the INSERT statements in docs/research/sql/."""
    owner = {}
    for f in sorted(SQL.glob("[0-9][0-9][0-9]_*.sql")):
        for t in re.findall(r"INSERT INTO public\.(\w+)", f.read_text()):
            owner.setdefault(t, f.name)
    return owner


def table_page(conn, table, seed):
    rows = conn.execute(f'SELECT count(*) FROM public."{table}"').fetchone()[0]
    out = [f"# `{table}`", "",
           f"**{rows} rows** in the research dataset · seeded by [`{seed}`](../sql/{seed})", "",
           "## Columns", "", "| Column | Type | Null | Default |", "|---|---|---|---|"]
    for name, typ, notnull, default in conn.execute("""
            SELECT a.attname, format_type(a.atttypid, a.atttypmod), a.attnotnull,
                   pg_get_expr(d.adbin, d.adrelid)
            FROM pg_attribute a
            LEFT JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
            WHERE a.attrelid = %s::regclass AND a.attnum > 0 AND NOT a.attisdropped
            ORDER BY a.attnum""", (f"public.{table}",)):
        out.append(f"| `{name}` | `{typ}` | {'NOT NULL' if notnull else 'null'} | "
                   f"{f'`{default}`' if default else '—'} |")

    cons = conn.execute("""
            SELECT contype, conname, pg_get_constraintdef(oid) FROM pg_constraint
            WHERE conrelid = %s::regclass ORDER BY conname""", (f"public.{table}",)).fetchall()
    own = sorted((c for c in cons if c[0] in CONTYPE_ORDER),
                 key=lambda c: (list(CONTYPE_ORDER).index(c[0]), c[1]))
    if own:
        out += ["", "## Constraints", ""]
        out += [f"- **{CONTYPE_ORDER[t]}** `{n}` — `{d}`" for t, n, d in own]
    fks = [c for c in cons if c[0] == "f"]
    if fks:
        out += ["", "## Foreign keys", ""]
        out += [f"- `{n}` — `{d}`" for _, n, d in fks]

    refs = conn.execute("""
            SELECT conrelid::regclass::text, pg_get_constraintdef(oid) FROM pg_constraint
            WHERE contype = 'f' AND confrelid = %s::regclass
            ORDER BY 1, conname""", (f"public.{table}",)).fetchall()
    if refs:
        out += ["", "## Referenced by", ""]
        out += [f"- `{t}` — `{d}`" for t, d in refs]

    idx = conn.execute("""
            SELECT i.relname, pg_get_indexdef(i.oid) FROM pg_index x
            JOIN pg_class i ON i.oid = x.indexrelid
            WHERE x.indrelid = %s::regclass
              AND NOT EXISTS (SELECT 1 FROM pg_constraint c WHERE c.conindid = i.oid)
            ORDER BY i.relname""", (f"public.{table}",)).fetchall()
    if idx:
        out += ["", "## Indexes", ""]
        out += [f"- `{n}` — `{d}`" for n, d in idx]
    return "\n".join(out) + "\n", rows


def main():
    owner = seed_files()
    for page in HERE.glob("*.md"):
        if page.name != "README.md":
            page.unlink()
    by_file = {}
    with psycopg.connect(dbname=DB) as conn:
        live = {r[0] for r in conn.execute(
            "SELECT tablename FROM pg_tables WHERE schemaname = 'public'")}
        for table in sorted(owner):
            if table not in live:
                raise SystemExit(f"{table} is seeded but missing from {DB}")
            text, rows = table_page(conn, table, owner[table])
            (HERE / f"{table}.md").write_text(text)
            by_file.setdefault(owner[table], []).append((table, rows))

    n = sum(len(v) for v in by_file.values())
    out = ["# Table schemas", "",
           f"Column definitions, constraints, foreign keys and indexes for the {n} tables",
           "carried by the research dataset, generated from the live",
           f"`api_gateway_erp_v2_research` database by [`generate.py`](generate.py).", "",
           "Row counts are the research dataset's, not a schema property.", "", "---"]
    for f in sorted(by_file):
        out += ["", f"## [`{f}`](../sql/{f})", "", "| Table | Rows |", "|---|---:|"]
        out += [f"| [`{t}`]({t}.md) | {r} |" for t, r in by_file[f]]
    (HERE / "README.md").write_text("\n".join(out) + "\n")
    print(f"{n} tables written")


if __name__ == "__main__":
    main()
