#!/usr/bin/env python3
"""Validate the user-query evaluation set against the gates documented in
docs/research/readme.md ("Running and validating").

Usage:
    python docs/research/user_queries/validate.py            # structural gates only
    python docs/research/user_queries/validate.py --sql      # also run verification SQL

Exit code 0 when every gate passes, 1 otherwise. Gates that cannot yet be
evaluated because the set is incomplete (file-count quotas) are reported as
PENDING rather than FAIL, so this is useful mid-generation.
"""

import os
import argparse
import collections
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent
SCHEMAS = ROOT.parent / "schemas"
DB = ["psql", "-h", "127.0.0.1", "-U", "alan", "-d", os.environ.get("ERP_RESEARCH_DB", "api_gateway_erp_v2_research"),
      "-v", "ON_ERROR_STOP=1", "-tA", "-c"]

CATEGORIES = ("get", "put", "post")
LEVELS = ("l1", "l2", "l3")
# per-level bucket size; L1:L2:L3 = 5:3:2 (was 50/50/50 until 2026-12-14)
TARGET_PER_BUCKET = {"l1": 100, "l2": 60, "l3": 40}
TARGET_TOTAL = sum(TARGET_PER_BUCKET.values()) * 3
MIN_PER_VISIBILITY = 10
MIN_MATCHED_PAIRS = 14
MAX_PER_FEATURE = 45
VISIBILITY = {f"V{i}" for i in range(1, 11)}
OUTCOMES = {"allowed", "filtered", "denied"}
UUID_RE = re.compile(r"\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b", re.I)

# reasoning parts required per category
REQUIRED_PARTS = {
    "GET":  ["Resolution path", "Discriminators", "Visibility", "Tables"],
    "PUT":  ["Resolution path", "Discriminators", "Field derivation", "Visibility", "Tables"],
    "POST": ["Resolution path", "Discriminators", "Field derivation", "Visibility", "Tables"],
}

failures, warnings, pending = [], [], []


def fail(gate, msg):
    failures.append(f"[gate {gate}] {msg}")


def warn(msg):
    warnings.append(msg)


def parse(path):
    text = path.read_text()
    if not text.startswith("---"):
        fail(2, f"{path.name}: no front matter")
        return None
    _, fm, body = text.split("---", 2)
    meta = {}
    for line in fm.strip().splitlines():
        if ":" not in line:
            continue
        k, v = line.split(":", 1)
        v = v.split("#")[0].strip()
        if v.startswith("[") and v.endswith("]"):
            v = [t.strip() for t in v[1:-1].split(",") if t.strip()]
        meta[k.strip()] = v
    return meta, body


def section(body, name):
    m = re.search(rf"^## {re.escape(name)}\s*$(.*?)(?=^## |\Z)", body, re.M | re.S)
    return m.group(1).strip() if m else None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sql", action="store_true", help="execute each verification SQL block")
    args = ap.parse_args()

    files = sorted(ROOT.glob("*/*/*.md"))
    if not files:
        print("no query files found")
        return 1

    known_tables = {p.stem for p in SCHEMAS.glob("*.md")} - {"README"}
    buckets = collections.Counter()
    ids, features, vis_counts = set(), collections.Counter(), collections.Counter()
    outcomes = collections.Counter()
    tables_used, texts_by_query = set(), collections.defaultdict(list)

    for path in files:
        cat_dir, lvl_dir = path.parent.parent.name, path.parent.name
        parsed = parse(path)
        if not parsed:
            continue
        meta, body = parsed
        buckets[(cat_dir, lvl_dir)] += 1

        # gate 2 — id unique, matches filename and directory
        qid = meta.get("id", "")
        if qid in ids:
            fail(2, f"{path.name}: duplicate id {qid}")
        ids.add(qid)
        if not path.name.startswith(qid + "_"):
            fail(2, f"{path.name}: filename does not start with id {qid}")
        if not qid.startswith(f"{cat_dir}_{lvl_dir}_"):
            fail(2, f"{path.name}: id {qid} does not match directory {cat_dir}/{lvl_dir}")
        if meta.get("category", "").lower() != cat_dir:
            fail(2, f"{path.name}: category {meta.get('category')} != directory {cat_dir}")
        if meta.get("difficulty", "").lower() != lvl_dir:
            fail(2, f"{path.name}: difficulty {meta.get('difficulty')} != directory {lvl_dir}")

        # gate 3 — tables exist
        tabs = meta.get("tables", [])
        if isinstance(tabs, str):
            tabs = [tabs]
        for t in tabs:
            if t not in known_tables:
                fail(3, f"{path.name}: unknown table {t}")
        tables_used.update(tabs)

        # gate 4 — table count matches difficulty
        n, lvl = len(tabs), lvl_dir
        if (lvl == "l1" and n != 1) or (lvl == "l2" and not 2 <= n <= 3) or (lvl == "l3" and n < 4):
            fail(4, f"{path.name}: {n} tables declared but level is {lvl.upper()}")

        query = section(body, "Query") or ""
        calls = section(body, "Expected API calls") or ""
        truth = section(body, "Ground truth") or ""
        reasoning = section(body, "Reasoning") or ""

        # gate 7 — no uuid in the query text
        if UUID_RE.search(query):
            fail(7, f"{path.name}: query text contains a uuid")

        # gate 8 — writes must GET first
        if cat_dir in ("put", "post"):
            order = re.findall(r"\b(GET|PUT|POST|DELETE)\b", calls)
            verb = cat_dir.upper()
            if "GET" not in order:
                fail(8, f"{path.name}: no GET before the {verb}")
            elif verb in order and order.index("GET") > order.index(verb):
                fail(8, f"{path.name}: {verb} precedes the first GET")

        # gate 12 — visibility + expected_outcome present and valid
        v, o = meta.get("visibility"), meta.get("expected_outcome")
        if v not in VISIBILITY:
            fail(12, f"{path.name}: visibility {v!r} not in V1-V10")
        else:
            vis_counts[v] += 1
        if o not in OUTCOMES:
            fail(12, f"{path.name}: expected_outcome {o!r} invalid")
        else:
            outcomes[o] += 1
        for req in ("acting_user", "as_of", "feature"):
            if not meta.get(req):
                fail(12, f"{path.name}: missing {req}")
        features[meta.get("feature", "?")] += 1

        # gate 14 — denied items must say what must not appear
        if o == "denied" and "must not" not in truth.lower():
            fail(14, f"{path.name}: denied item does not state what must NOT appear")

        # gate 16 — denied writes must assert the state did not move
        if o == "denied" and cat_dir in ("put", "post"):
            if not re.search(r"unchanged|no row is created|not created|before-state", truth, re.I):
                fail(16, f"{path.name}: denied write does not assert the state is unchanged")

        # gate 18 — reasoning present with all required parts
        if not reasoning:
            fail(18, f"{path.name}: no Reasoning block")
        else:
            for part in REQUIRED_PARTS[meta.get("category", "GET").upper()]:
                if part.lower() not in reasoning.lower():
                    fail(18, f"{path.name}: reasoning missing '{part}'")
            # gate 19 — at least one concrete rejected candidate, referenced by backtick
            # stop at the NEXT known section label, not at any bold run — a
            # discriminator legitimately opens with bold (e.g. "**None** of the
            # rows ..."), which a generic \*\*[A-Z] lookahead truncates to empty.
            disc = re.search(
                r"\*\*Discriminators\.?\*\*(.*?)"
                r"(?=\*\*(?:Field derivation|Visibility|Tables)\b|\Z)",
                reasoning, re.S)
            if not disc or len(re.findall(r"`[^`]+`", disc.group(1))) < 1:
                fail(19, f"{path.name}: discriminators name no concrete rejected candidate")
            # gate 20 — tables cited in reasoning match the front matter
            m = re.search(r"\*\*Tables \((\d+)", reasoning)
            if m and int(m.group(1)) != len(tabs):
                fail(20, f"{path.name}: reasoning says {m.group(1)} tables, front matter has {len(tabs)}")

        # normalise the whole Query section: a wrapped query and a single-line one
        # are the same question, and gate 17 must not be fooled by line breaks.
        norm = " ".join(query.split()).strip().lower()
        texts_by_query[norm].append((qid, meta.get("acting_user"), o))

        # optional: run the verification SQL
        if args.sql:
            for block in re.findall(r"```sql(.*?)```", body, re.S):
                r = subprocess.run(DB + [block], capture_output=True, text=True)
                if r.returncode:
                    fail(5, f"{path.name}: verification SQL failed — "
                            f"{r.stderr.strip().splitlines()[0] if r.stderr.strip() else '?'}")

    total = sum(buckets.values())

    # gate 1 — bucket counts
    for c in CATEGORIES:
        for l in LEVELS:
            got = buckets[(c, l)]
            if got != TARGET_PER_BUCKET[l]:
                pending.append(f"[gate 1] {c}/{l}: {got}/{TARGET_PER_BUCKET[l]}")

    # gates 10, 11, 13, 14, 17 — set-level, only meaningful once complete
    if total == TARGET_TOTAL:
        missing = known_tables - tables_used
        if missing:
            fail(10, f"{len(missing)} tables never referenced: {sorted(missing)[:8]}…")
        for f, n in features.items():
            if n > MAX_PER_FEATURE:
                fail(11, f"feature {f} has {n} queries (max {MAX_PER_FEATURE})")
        for v in sorted(VISIBILITY):
            if vis_counts[v] < MIN_PER_VISIBILITY:
                fail(13, f"{v} appears {vis_counts[v]} times (min {MIN_PER_VISIBILITY})")
        d = outcomes["denied"]
        # 15-22% per the quota in docs/research/readme.md — four of the ten
        # visibility conditions have refusal as their only correct outcome, which
        # sets a floor well above the original 10% figure.
        if not 0.15 * total <= d <= 0.22 * total:
            fail(14, f"{d} denied items ({d/total:.1%}) — expected 15-22% of {total}")
        pairs = sum(1 for q, items in texts_by_query.items()
                    if len({i[1] for i in items}) > 1 and len({i[2] for i in items}) > 1)
        if pairs < MIN_MATCHED_PAIRS:
            fail(17, f"{pairs} matched pairs (min {MIN_MATCHED_PAIRS})")
    else:
        pending.append(f"[gates 10,11,13,14,17] set-level gates deferred — {total}/{TARGET_TOTAL} written")

    print(f"queries: {total}/{TARGET_TOTAL}")
    for c in CATEGORIES:
        print("  " + c.upper().ljust(5) + " ".join(f"{l}={buckets[(c,l)]:>3}" for l in LEVELS))
    if vis_counts:
        print("  visibility: " + ", ".join(f"{k}={v}" for k, v in sorted(vis_counts.items())))
        print("  outcomes:   " + ", ".join(f"{k}={v}" for k, v in sorted(outcomes.items())))
    for w in warnings:
        print("WARN " + w)
    for p in pending:
        print("PENDING " + p)
    for f in failures:
        print("FAIL " + f)
    print(("FAILED — %d gate violation(s)" % len(failures)) if failures else "all applicable gates pass")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
