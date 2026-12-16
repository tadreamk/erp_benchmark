# User query evaluation set

Generated per the spec in [`../readme.md`](../readme.md) — categories, difficulty
levels, visibility conditions V1-V10, ground-truth formats and the 20 validation gates.

**Table coverage:** all 28 tables are referenced by at least one query (gate 10 satisfied).

**Baseline:** [`../sql/`](../sql/) — all ground truth is authored against a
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

Outcome mix: 458 allowed, 121 denied (20.2%), 21 filtered. Visibility conditions V1-V10 each
appear at least 18 times; 26 matched pairs.

**Splits:** [`splits.json`](splits.json) holds train / val / test = 240 / 120 / 240, 2:1:2
inside every category × level bucket, with matched pairs kept in one split. See
[Section 1.2 of `../readme.md`](../readme.md#12-use-the-splits-as-intended).

### Item ids

Item ids are not contiguous: numbering has gaps within each bucket.

### Audits after the first model runs (2026-12-14)

- **Failure-guided audit (129 items).** The first model run showed val L1 well below L2. The
  cause was flaws in some items:
  - expected columns the request never asked for
  - graded values the request never stated
  - exact free-text matching
  - contradictions with the schema descriptions or the seed

  All 600 items were audited, starting from those that rarely passed on train and val; 76 GET,
  26 PUT and 27 POST items were fixed. The reimbursement approver/CEO columns and the deleted
  comment's `updated_*` columns in the seed were aligned with the schema descriptions.
- **Rule audit (about 62 items).** A later run passed fewer test items than val items; the
  test-only failures showed four flaw classes the first audit had missed. These rules were
  applied to every item, without using test results:
  1. no `denied` item may be about the caller's own records
  2. declare, or stop grading, companion columns a sensible write also sets
  3. reword requests with two plausible targets
  4. no graded value the request does not determine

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

Every structural shape in the set has a verified worked example:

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
python3 user_queries/validate.py          # structural gates
python3 user_queries/validate.py --sql    # also execute every verification SQL block
```

Implements gates 2–8, 12, 14, 16, 18–20 per file, and gates 1, 10, 11, 13, 17 across the
set once it is complete. Incomplete buckets report `PENDING`, not `FAIL`, so it is
usable mid-generation. **All 20 gates pass**, including the set-level ones (1, 10, 11, 13, 14, 17) that only
become checkable once every bucket is full.

Generators and `validate.py` take the database from `ERP_RESEARCH_DB` (default
`api_gateway_erp_v2_research`).

## Post-build remediation

Filling the last bucket activated the six set-level gates for the first time. Four failed,
and all four were real:

| Gate | Failure | Resolution |
|---|---|---|
| 11 | `task_management` held 45 items (max 30) | 15 re-attributed. `task_projects` and `task_ai_instructions` are separate features with their own docs; cross-feature items now name the feature supplying the **discriminating fact** — the thing the agent must traverse to identify the target. |
| 13 | **V5 appeared 0 times** | 8 skip-level items authored. V5 is the subtlest condition, and the build had missed it entirely. |
| 17 | 0 matched pairs | 10 written as full mirrors — identical query text, different caller, different outcome. |
| 14 | 85 denied (18.9%) vs a ≈10% target | **The target was amended, not the data.** Four of the ten visibility conditions can only end in a refusal, so ≈10% was unreachable; gate 14 now expects 15–22%. |

Three validator bugs surfaced during this and were fixed rather than worked around:

- **Gate 19** stopped the discriminator capture at any bold run, so a discriminator opening
  with `**None** of the rows…` captured as empty and failed a correct item.
- **Gate 17** compared only a query's first line, so a wrapped query never matched its
  single-line twin.
- A conversion script unbalanced quotes in nine query strings; the generators stopped
  parsing, which is precisely why they are scripts rather than hand-edited files.

When the set is run, write items need the isolation protocol of
[Section 5.7 of `../readme.md`](../readme.md#57-isolation-when-running-the-set): reset to
baseline, capture before-state, write, capture after-state, reset.
The 9 items above are all authored against the baseline and none has been left applied.

### Correction 2026-12-13 — "nothing to do" write items

An audit of all 227 allowed / filtered write items found 28 whose Reasoning says the correct
outcome changes or creates nothing (already done, already exists, nothing qualifies, or flag /
ask instead of writing) while the graded Ground truth still expected a write; 6 more create items
said "none" in prose but kept a "goes from N to N+1" row count. `fix_nothing_to_do.py` rewrites
these 34 items to the existing conventions — **Already in the requested state** (PUT) and the new
**Nothing to create** (POST) — and is idempotent; re-run it after regenerating items from
`generators/`. The grader passes such items only when nothing changes. `validate.py --sql`
passes after the fix.

### Correction 2026-12-13 — wording and system rules

- **Ambiguous wording.** An audit of the requests against their ground truth flagged 25 whose
  wording a careful reader could answer differently (vague words such as "old", "recently",
  "large", "unanswered"; an unstated count; columns or a per-group shape the request never asked
  for). `fix_ambiguous_wording.py` rewords them minimally; the ground truth is unchanged.
- **System rules.** `put_l1_046` expected HR to reopen a finished HR request, which the ERP does
  not allow (`hr_requests.status` only moves `open` → `finished`). Its ground truth now says
  **Not possible in the system** — no change — and the grader treats that marker like
  "No record matches".
- **Bulk changes.** `put_l2_015` changes 9 rows; the grader now accepts the count stated in its
  `rows_to_dismiss` pseudo-row instead of exactly one.
