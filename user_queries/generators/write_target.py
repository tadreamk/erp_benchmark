"""Pick the table a PUT/POST item writes to. Shared by gen_put_l2/l3 and gen_post_l3.

A spec's `tables` list is in join order, so `tables[0]` is not reliably the write target
(it named the wrong table in 45 items before this helper existed). The target is the table
that has every written column; ties go to the table named by the write's API path
(`PUT /payslip/{id}` -> payslip_workflow), then to the order of `tables`.
"""

import re


def table_columns(run, table):
    _, body = run("SELECT column_name FROM information_schema.columns "
                  f"WHERE table_schema = 'public' AND table_name = '{table}';")
    return {r[0] for r in body}


def all_tables(run):
    _, body = run("SELECT table_name FROM information_schema.tables "
                  "WHERE table_schema = 'public' AND table_type = 'BASE TABLE' ORDER BY 1;")
    return [r[0] for r in body]


def _by_api(fits, api):
    writes = [c for c in api if re.match(r"\s*(PUT|POST)\b", c)]
    if not writes:
        return fits
    seg = re.sub(r"[^a-z_]", "", writes[-1].split("/")[1].replace("-", "_")) if "/" in writes[-1] else ""
    named = [t for t in fits if seg and (seg in t or t in seg)]
    return named or fits


def write_table(run, tables, columns, api=()):
    """The one table in `tables` holding every column in `columns`."""
    cols = set(columns)
    fits = [t for t in tables if cols <= table_columns(run, t)]
    if not fits:
        raise SystemExit(f"no table in {tables} has all of {sorted(cols)}")
    return _by_api(fits, api)[0]


def create_tables(run, tables, columns, api=()):
    """For a create whose field list may span a row and its child row (a task and its team
    member; a notification and its recipient): [(table, its columns), ...], main table first."""
    cols = set(columns)
    fits = [t for t in tables if cols <= table_columns(run, t)]
    if fits:
        return [(_by_api(fits, api)[0], cols)]
    pool = list(dict.fromkeys(list(tables) + all_tables(run)))
    main = max(pool, key=lambda t: (len(cols & table_columns(run, t)), t in tables))
    rest = cols - table_columns(run, main)
    # ties (a bare `username` fits employees and notification_recipients alike) go to the
    # table that points back at the main row, e.g. notification_recipients.notification_id
    stem = main[:-1] if main.endswith("s") else main
    child = max(pool, key=lambda t: (len(rest & table_columns(run, t)),
                                     f"{stem}_id" in table_columns(run, t)))
    if not rest <= table_columns(run, child):
        raise SystemExit(f"columns {sorted(rest)} fit no single table")
    return [(main, cols & table_columns(run, main)), (child, rest)]
