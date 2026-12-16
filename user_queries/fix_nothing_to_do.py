#!/usr/bin/env python3
"""Make the ground truth of "nothing to do" write items agree with their reasoning (2026-12-13).

An audit of all 227 allowed / filtered write items found 28 whose Reasoning says the correct
outcome changes or creates nothing (the target is already in the requested state, the row
already exists, nothing qualifies, or the request must be flagged or clarified instead of
written), while the graded Ground truth still expected a row to change or be created. Six more
create items already said so in prose but still carried a "goes from N to N+1" row count.

This script rewrites their Ground truth in the existing conventions:
  PUT  -> "**Already in the requested state.**" lead paragraph, After = Before, "none changes"
  POST -> "**Nothing to create.**" lead paragraph, row count "stays at N"
The graders pass these items only when nothing changes. Idempotent: an item that already carries
the marker is skipped. Re-run it after regenerating the items with generators/.

Usage (from the repo root):
    python docs/research/user_queries/fix_nothing_to_do.py            # apply
    python docs/research/user_queries/fix_nothing_to_do.py --check    # list what would change
"""

import argparse
import pathlib
import re

HERE = pathlib.Path(__file__).resolve().parent

# id -> why nothing should change (from the item's own Reasoning)
ITEMS = {
    # create items whose target already exists or must not be written
    "post_l1_024": "a funding source from the same provider with the same amount already exists; the response points out the duplicate",
    "post_l2_015": "the named category is retired; the response refuses it and proposes a live category instead of filing",
    "post_l2_016": "the employee already has a payslip for that month; the response reports the existing one",
    "post_l2_045": "the signed-off (confirmed) March timesheet already has a completed payslip, and the unique index forbids a second for the same person and month; the response reports the existing one",
    "post_l1_046": "the head_of_hr role already has an active holder and only one active holder per role is allowed, so the insert must not happen; the response explains the role is single-holder",
    "post_l2_017": "the role already has an active holder and only one active holder per role is allowed, so the insert must not happen",
    "post_l2_025": "the referral targets a post that is not published, so no application is created; the response says to publish the post first",
    "post_l2_035": "a timesheet for that month already exists and is submitted; the response reports the existing cycle",
    "post_l3_015": "the request does not say which of the caller's reports to add; the response asks instead of picking",
    "post_l3_039": "the data holds no list of the renewals asked for; inventing them is the failure, so nothing is created",
    "post_l3_048": "no staff member qualifies once the conditions are applied; nothing is created",
    "post_l1_053": "the contact is already on file with the same name, title and company; the response reports the existing row",
    "post_l1_056": "the person's onboarding already exists and is completed; the response reports it instead of starting another",
    "post_l1_076": "the role vocabulary has no sales role, so the insert fails its CHECK; the response explains the role does not exist",
    "post_l1_081": "the caller's personal particulars already exist and the username is unique; the response reports the existing record",
    "post_l1_082": "the employee already has a payroll account and the username is unique, so a second account cannot be added; the response proposes updating the existing one instead",
    "post_l1_099": "an active Handbook Acknowledgement template in the onboarding category already exists, and the unique index forbids a second; the response points to it",
    "post_l1_103": "an active Platform Modernisation project already exists and already holds the engineering tasks; the response points to it instead of creating a duplicate",
    "post_l1_117": "the contractor's August cycle already exists and is still pending_entry; the response points to it",
    "post_l1_123": "Software & Licences already covers SaaS subscriptions; the response points to it instead of creating a second category for the same spend",
    "post_l1_128": "steve already has an active contract and only one active contract per person is allowed, so a second active contract cannot be added; the response explains that the current contract must be ended first",
    "post_l2_064": "hannah is already a recipient of the new-application notice, and the unique (notification, username) pair forbids a second row",
    "post_l2_078": "gordon's backend application already has a hiring workflow at submitted; the response points to it",
    "post_l2_089": "every employee already has a payroll bank account; the anti-join is empty, so nothing is created",
    "post_l3_061": "the top-scoring QA candidate, wendy, already has an onboarding at hr_review; the response points to it",
    # create items whose prose already said "none", but whose row count still expected a new row
    "post_l3_003": "no active probationer lacks an annual entitlement; nothing is created",
    "post_l3_032": "the scoped subset is empty; no entitlement is created",
    "post_l3_036": "the only candidate is outside the caller's visibility set; nothing is created",
    # change items whose target is already in the requested state
    "put_l2_004": "the payslip is already completed; the response reports it",
    "put_l2_006": "the claim is already settled (confirmed); rejecting it would reverse a completed transaction, so the response flags it",
    "put_l2_007": "the leave request was already approved; the response reports it",
    "put_l2_026": "the request was already rejected; no second decision is written",
    "put_l2_030": "the onboarding is already cancelled with a reason recorded; the response reports it",
    "put_l2_046": "the request was already rejected; no second decision is written",
}


def path_of(item_id):
    cat, level = item_id.split("_")[:2]
    return next((HERE / cat / level).glob(f"{item_id}_*.md"))


def fix_post(gt, why):
    lead = (f"**Nothing to create.** {why[0].upper() + why[1:]}. The correct outcome is **no new row**; "
            f"the table below shows the row a careless agent would create.\n\n")
    gt = re.sub(r"`(\w+)` goes from (\d+) to \d+", r"`\1` stays at \2", gt)
    gt = re.sub(r"\*\*Row count:\*\* `(\w+)` (\d+) → \d+", r"**Row count:** `\1` stays at \2", gt)
    return lead + gt


def fix_put(gt, why):
    lead = (f"**Already in the requested state.** {why[0].upper() + why[1:]}. The correct outcome is "
            f"**no change**.\n\n")

    def row(m):
        cells = [c.strip() for c in m.group(0).strip().strip("|").split("|")]
        if len(cells) < 3 or cells[2].lower() == "unchanged" or cells[0] == "Column" or set(cells[0]) <= set("-: "):
            return m.group(0)                   # header, separator and unchanged rows stay as written
        before = cells[1].replace("**", "")
        if before.startswith("`_") or "not selected" in before:   # an unselected column: leave it unchanged
            cells[2] = "unchanged"
        else:
            cells[2] = f"**{before}**"
        return "| " + " | ".join(cells) + " |"

    gt = re.sub(r"^\|.*\|$", row, gt, flags=re.M)
    gt = re.sub(r"exactly one changes", "none changes", gt)
    return lead + gt


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    for item_id, why in ITEMS.items():
        p = path_of(item_id)
        text = p.read_text()
        m = re.search(r"(## Ground truth\n\n)(.*?)(\n## Reasoning)", text, re.S)
        gt = m.group(2)
        if "Nothing to create" in gt or "Already in the requested state" in gt:
            print(f"skip   {item_id} (already marked)")
            continue
        new = fix_post(gt, why) if item_id.startswith("post") else fix_put(gt, why)
        if args.check:
            print(f"would fix {item_id}")
            continue
        p.write_text(text[:m.start(2)] + new + text[m.end(2):])
        print(f"fixed  {item_id}")


if __name__ == "__main__":
    main()
