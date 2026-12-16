---
id: post_l1_056
category: POST
difficulty: L1
tables: [onboarding_workflows]
feature: onboarding
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Start onboarding for Doris Yeung — doris@candidate.invalid.

## Expected API calls

1. `GET /onboarding`
2. `POST /onboarding`

## Ground truth

**Nothing to create.** The person's onboarding already exists and is completed; the response reports it instead of starting another. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `onboarding_workflows`

| Column | Value | Source |
|---|---|---|
| `talent_email` | `doris@candidate.invalid` | agent |
| `talent_username` | `doris` | agent |
| `hr_username` | `hannah` | agent |
| `ceo_username` | `charles` | agent |
| `status` | `template_selection` | default |
| `is_active` | `true` | default |

**Row count:** `onboarding_workflows` stays at 7.

**Side effects:** None.

**Graded strictly:** exactly one new row, `talent_email`, `talent_username`, `hr_username`, `ceo_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET finds the person already on file.

**Discriminators.** `doris` **already has an onboarding**, and it is `completed` — the one workflow in the table that has run end to end. A second workflow would send `doris` the forms again. The correct response reports the finished onboarding. `samuel`'s workflow at `ceo_signature` is the nearest unfinished one and is not the subject.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `onboarding`.

**Tables (1 → L1).** `onboarding_workflows` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT talent_username, talent_email, status, is_active::text FROM onboarding_workflows WHERE talent_username='doris';

-- after: exactly one new row
SELECT count(*) FROM public.onboarding_workflows;   -- expect 8
```
