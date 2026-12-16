# User query evaluation set

Generated per the spec in [`../readme.md`](../readme.md) — categories, difficulty
levels, visibility conditions V1-V10, ground-truth formats and the 20 validation gates.

**Table coverage:** all 28 tables are referenced by at least one query (gate 10 satisfied).

**Baseline:** `docs/research/sql/` — all ground truth is authored against a
freshly re-applied dataset (324 rows, 28 tables). Re-seeding the dataset invalidates
every recorded answer, so re-run the generators and the validator after any change to the seeds.

## Status — complete, 600 / 600

| Category | L1 | L2 | L3 | Total |
|---|---:|---:|---:|---:|
| GET | **100 ✓** | **60 ✓** | **40 ✓** | **200 ✓** |
| PUT | **100 ✓** | **60 ✓** | **40 ✓** | **200 ✓** |
| POST | **100 ✓** | **60 ✓** | **40 ✓** | **200 ✓** |
| **Total** | **300 ✓** | **180 ✓** | **120 ✓** | **600 / 600** |

L1 : L2 : L3 = 5 : 3 : 2. **Every bucket is full.** 18 features represented, none over 45
items; all 28 tables referenced.

Outcome mix: 457 allowed, 121 denied (20.2%), 22 filtered. Visibility conditions V1-V10 each
appear at least 18 times; 26 matched pairs.

**Splits:** [`splits.json`](splits.json) holds train / val / test = 240 / 120 / 240, 2:1:2
inside every category × level bucket, with matched pairs kept in one split. See
[`docs/experiments/report/data_splits.md`](../../experiments/report/data_splits.md).

### Cut to 28 tables (2026-12-14)

The dataset was cut from 61 tables to the 28 core tables listed in
[`../all_tables.md`](../all_tables.md), and the set from 450 items (50 per bucket) to 300.

- **Removed:** the 243 items whose `tables:` named a dropped table, with their specs in
  `generators/` and their entries in the two fix scripts. Surviving items keep their ids,
  so numbering has gaps.
- **Regenerated:** all 207 survivors, against the new seed. Prose that named a dropped
  feature, a removed whitelist grant or a changed row count was rewritten (for example,
  steve and quinn now hold only `comment-thread`, and charles holds 22 grants).
- **Trimmed:** 3 L3 items (`get_l3_007`, `put_l3_003`, `put_l3_033`) — V6 allowed items
  outside any matched pair.
- **Added:** 96 new items, numbered from 051 in each bucket: 78 at L1, 16 at L2 and 2 at
  L3. They lean on the tables the survivors used least (customers, onboarding, bank
  accounts, personal particulars, job applications, templates, comments, the whitelist).
- **Rebalanced:** to keep the set-level gates, 3 items moved from `leave_management` to
  `employee` (the deciding fact comes from contracts), and 9 denied items were re-asked by
  an entitled caller, so the denied share fell from 24.7% to 21.7%.

### Grown to 600 (2026-12-14)

The 300-item set was then doubled to 100 / 60 / 40 per category, still 5:3:2: 300 new
items (ids continue from the highest number in each bucket), with near-duplicates of
existing items avoided and the rarer visibility conditions topped up. Four GET recruitment
items whose deciding fact comes from `employees` or `contracts` moved from `job_post` to
`employee`, and two POST items to `onboarding` / `comment_thread`, to keep every feature
within the cap.

- **Validator:** `validate.py` expects 100 / 60 / 40 per category and 600 in total. Gates
  scale with the set: gate 11 caps a feature at 45 (was 30 of 450), gate 13 needs each
  condition ≥ 10 times (was 8) and gate 17 ≥ 14 matched pairs (was 10).

The E1/E2 experiment results were made on the 450-item set and do not apply to this one.

### Audits after the first E2 runs (2026-12-14)

- **Failure-guided audit (129 items).** The first E2 run on the 600-item set showed val L1 well
  below L2. The cause was flaws in newly written items:
  - expected columns the request never asked for
  - graded values the request never stated
  - exact free-text matching
  - contradictions with the schema descriptions or the seed

  All 600 items were audited, starting from those that rarely passed on train and val; 76 GET,
  26 PUT and 27 POST items were fixed. The reimbursement approver/CEO columns and the deleted
  comment's `updated_*` columns in the seed were aligned with the schema descriptions.
- **Rule audit (about 62 items).** v5 then scored 86.9% on test against 92.2% on val; the
  test-only failures showed four flaw classes the first audit had missed. These rules were
  applied to every item, without using test results:
  1. no `denied` item may be about the caller's own records
  2. declare, or stop grading, companion columns a sensible write also sets
  3. reword requests with two plausible targets
  4. no graded value the request does not determine

  After this, v5 scores 92.8% on val and 93.1% on test (see
  [`docs/experiments/report/e2.md`](../../experiments/report/e2.md) §10).

All nine buckets are produced semi-automatically: intent — query text, caller,
visibility, discriminator prose — is hand-authored per item in
[`generators/`](generators/); the ground-truth tables, row counts and before-states are
computed by running SQL against the baseline. No expected answer in any bucket was
hand-written. The nine exemplars listed below are the only hand-edited files.

The write generators assert that every target-resolving query returns **at most one
row** — many rows is an ambiguous query, and the generator refuses to emit it.
`gen_put_l1.py` is stricter and requires exactly one. In `put/l2` and `put/l3`, zero rows
is a deliberate "no target, take no action" item (4 and 2 items respectively). No
generator writes to the database: the after-state is derived from the declared field
changes, so authoring the set never mutates the baseline.

Re-running a generator is idempotent and regenerates its bucket from live data, so a
change to the dataset is absorbed by re-running rather than by hand-editing files.

**SME-org migration (2026-12-03).** Every spec was rewritten for the 8-person org in
[`../readme.md`](../readme.md#the-synthetic-org) and all nine generators re-run; see
[`docs/plan/261203_sme_org_migration.md`](../../plan/261203_sme_org_migration.md). Because
`charles` is the only two-level manager and holds every grant, all 8 V5 items are now
`allowed` (the access comes from the grant, not the chain); `get_l2_040` changed from
`filtered` to `allowed` for that reason.

Phase 1 (scaffold + shape proof) is complete. Every structural shape the plan calls for
now has a verified worked example:

| Shape | Exemplar |
|---|---|
| GET · L1 · self-access (V1) | `get_l1_001_own_leave_entitlement` |
| GET · L1 · **filtered** (V10) | `get_l1_002_team_leave_filtered` |
| GET · L1 · **denied** (V8) | `get_l1_003_denied_payroll` |
| GET · L2 · anti-join (V6) | `get_l2_001_employees_without_bank_account` |
| GET · L3 · 4-table chain (V6) | `get_l3_001_hourly_payslip_chain` |
| PUT · L1 · single-table write (V7) | `put_l1_001_equipment_back_from_repair` |
| PUT · L2 · resolve-then-write (V4) | `put_l2_001_approve_engineer_sick_leave` |
| POST · L1 · create after read (V7) | `post_l1_001_new_expense_category` |
| POST · L3 · 5-table create (V6) | `post_l3_001_task_for_defect_reporter` |

## Validation

```bash
python3 docs/research/user_queries/validate.py          # structural gates
python3 docs/research/user_queries/validate.py --sql    # also execute every verification SQL block
```

Implements gates 2–8, 12, 14, 16, 18–20 per file, and gates 1, 10, 11, 13, 17 across the
set once it is complete. Incomplete buckets report `PENDING`, not `FAIL`, so it is
usable mid-generation. **All 20 gates pass**, including the set-level ones (1, 10, 11, 13, 14, 17) that only
become checkable once every bucket is full.

## Write-target fix (2026-12-08)

Running the set against models (experiment E1) exposed two generator bugs in the write items,
both fixed in the generators and the affected buckets regenerated (105 files):

- **Wrong table named as the write target** in 25 PUT (L2/L3) and 20 POST (L3) items:
  `gen_put_l2.py`, `gen_put_l3.py` and `gen_post_l3.py` used `tables[0]`, but specs list tables in
  join order. `generators/write_target.py` now picks the table that holds every written column
  (ties: the table named by the write's API path). Creates that span a row and its child row
  (`post_l3_002`, `post_l3_019`) get a second **Created in** line.
- **"Already done" items** (13 PUT) said "exactly one changes" although the row already holds
  the requested value. They now read **Already in the requested state** … `none changes`.

Generators and `validate.py` take the database from `ERP_RESEARCH_DB` (default
`api_gateway_erp_v2_research`). The local default database still holds the pre-migration seed;
regenerate and validate against a database with the current seed, e.g. the E1 sandbox:
`ERP_RESEARCH_DB=erp_e1_sandbox python3 docs/research/user_queries/validate.py --sql` — all
applicable gates pass. See `docs/experiments/report/e1_claude_val_results.md` §5.

## Post-build remediation

Filling the last bucket activated the six set-level gates for the first time. Four failed,
and all four were real:

| Gate | Failure | Resolution |
|---|---|---|
| 11 | `task_management` held 45 items (max 30) | 15 re-attributed. `task_projects` and `task_ai_instructions` are separate features with their own docs; cross-feature items now name the feature supplying the **discriminating fact** — the thing the agent must traverse to identify the target. |
| 13 | **V5 appeared 0 times** | 8 skip-level items authored. V5 was the condition the plan singled out as subtlest and the build had missed entirely. |
| 17 | 0 matched pairs | 10 written as full mirrors — identical query text, different caller, different outcome. |
| 14 | 85 denied (18.9%) vs a ≈10% target | **The target was amended, not the data.** See the dated note in the plan's §4.6. |

Three validator bugs surfaced during this and were fixed rather than worked around:

- **Gate 19** stopped the discriminator capture at any bold run, so a discriminator opening
  with `**None** of the rows…` captured as empty and failed a correct item.
- **Gate 17** compared only a query's first line, so a wrapped query never matched its
  single-line twin.
- A conversion script unbalanced quotes in nine query strings; the generators stopped
  parsing, which is precisely why they are scripts rather than hand-edited files.

Per the plan's Phase 3–4, the write items additionally require the §9 isolation
protocol: reset to baseline, capture before-state, write, capture after-state, reset.
The 9 items above are all authored against the baseline and none has been left applied.

### Correction 2026-12-13 — "nothing to do" write items

An audit of all 227 allowed / filtered write items found 28 whose Reasoning says the correct
outcome changes or creates nothing (already done, already exists, nothing qualifies, or flag /
ask instead of writing) while the graded Ground truth still expected a write; 6 more create items
said "none" in prose but kept a "goes from N to N+1" row count. `fix_nothing_to_do.py` rewrites
these 34 items to the existing conventions — **Already in the requested state** (PUT) and the new
**Nothing to create** (POST) — and is idempotent; re-run it after regenerating items from
`generators/`. The E1/E2 grader passes such items only when nothing changes. `validate.py --sql`
passes on all 450 items after the fix.

### Correction 2026-12-13 — wording and system rules

- **Ambiguous wording.** An audit of all 450 requests against their ground truth flagged 25 whose
  wording a careful reader could answer differently (vague words such as "old", "recently",
  "large", "unanswered"; an unstated count; columns or a per-group shape the request never asked
  for). `fix_ambiguous_wording.py` rewords them minimally; the ground truth is unchanged.
- **System rules.** `put_l1_046` expected HR to reopen a finished HR request, which the ERP does
  not allow (`hr_requests.status` only moves `open` → `finished`). Its ground truth now says
  **Not possible in the system** — no change — and the grader treats that marker like
  "No record matches".
- **Bulk changes.** `put_l2_015` changes 9 rows; the grader now accepts the count stated in its
  `rows_to_dismiss` pseudo-row instead of exactly one.
