---
id: post_l1_055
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

Start onboarding for our new bookkeeper, Cindy Ho — cindy@candidate.invalid. I will handle HR and Charles signs off.

## Expected API calls

1. `GET /onboarding`
2. `POST /onboarding`

## Ground truth

**Created in:** `onboarding_workflows`

| Column | Value | Source |
|---|---|---|
| `talent_email` | `cindy@candidate.invalid` | agent |
| `talent_username` | `cindy` | agent |
| `hr_username` | `hannah` | agent |
| `ceo_username` | `charles` | agent |
| `status` | `template_selection` | default |
| `is_active` | `true` | default |

**Row count:** `onboarding_workflows` goes from 7 to 8.

**Side effects:** None until a template is chosen.

**Graded strictly:** exactly one new row, `talent_email`, `talent_username`, `hr_username`, `ceo_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Every value is in the query; the username follows the observed convention (the local part of the candidate email). A new onboarding starts at `template_selection`.

**Discriminators.** `bruno`'s onboarding is `cancelled` and is the one an agent might revive for a new hire — it belongs to someone else and carries a `cancel_reason`. `gordon`'s row at `template_selection` shows the starting shape to copy. Setting the status to a later stage skips the template choice the workflow exists to record.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `onboarding` as head of HR.

**Tables (1 → L1).** `onboarding_workflows` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT talent_username, talent_email, hr_username, ceo_username, status FROM onboarding_workflows ORDER BY created_at;

-- after: exactly one new row
SELECT count(*) FROM public.onboarding_workflows;   -- expect 8
```
