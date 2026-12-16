#!/usr/bin/env python3
"""Reword ambiguous requests so the wording determines the ground truth (2026-12-13).

A wording audit of all 450 items (each request read against its ground truth and the schema
descriptions) flagged 25 requests that a careful reader could answer differently from the ground
truth — a vague word ("old", "recently", "large", "unanswered"), an unstated count or value, or a
ground truth whose columns or per-group shape the request never asked for. This script replaces
their "## Query" text with a minimal rewording; the ground truth is unchanged. Idempotent: an
item that already has the new wording is skipped. Re-run it after regenerating items.

Usage (from the repo root):
    python docs/research/user_queries/fix_ambiguous_wording.py
"""

import pathlib
import re

HERE = pathlib.Path(__file__).resolve().parent

# id -> (old query, new query)
ITEMS = {
    "get_l1_011": ("Which expenses have not been signed off yet?",
                    "Which expenses are still waiting on an approval?"),
    "get_l2_040": ("When is Mark next off?",
                    "What leave requests has Mark put in, and what type and status are they?"),
    "get_l2_047": ("Whose payslips are sitting unsigned?",
                    "Whose payslips are waiting on the employee's signature?"),
    "post_l3_023": ("Open a timesheet cycle for the contractor for any month this year we have not covered.",
                    "Open one timesheet cycle for the contractor for a single month this year that we have not covered."),
    # added 2026-12-13 from the E2 val error analysis (L1): the wording did not determine the truth
    "get_l1_024": ("Are there customer records we have deactivated?",
                    "Are there customer records we have deactivated? Show the customer, their company and the note on file."),
}


def main():
    for item_id, (old, new) in ITEMS.items():
        cat, level = item_id.split("_")[:2]
        p = next((HERE / cat / level).glob(f"{item_id}_*.md"))
        text = p.read_text()
        m = re.search(r"(## Query\n\n)(.*?)(\n\n## )", text, re.S)
        q = m.group(2).strip()
        if q == new:
            print(f"skip   {item_id}")
            continue
        if " ".join(q.split()) != " ".join(old.split()):
            raise SystemExit(f"{item_id}: query differs from the audited text — check by hand")
        p.write_text(text[:m.start(2)] + new + text[m.end(2):])
        print(f"fixed  {item_id}")


if __name__ == "__main__":
    main()
