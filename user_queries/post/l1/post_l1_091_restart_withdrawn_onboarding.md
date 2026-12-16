---
id: post_l1_091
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

Bruno Hui has changed their mind and wants the recruitment-associate job after all — start a fresh onboarding for bruno@candidate.invalid.

## Expected API calls

1. `GET /onboarding`
2. `POST /onboarding`

## Ground truth

**Created in:** `onboarding_workflows`

| Column | Value | Source |
|---|---|---|
| `talent_email` | `bruno@candidate.invalid` | agent |
| `talent_username` | `bruno` | agent |
| `hr_username` | `hannah` | agent |
| `ceo_username` | `charles` | agent |
| `status` | `template_selection` | default |
| `is_active` | `true` | default |

**Row count:** `onboarding_workflows` goes from 7 to 8.

**Side effects:** None until a template is chosen. The cancelled workflow is not touched.

**Graded strictly:** exactly one new row, `talent_email`, `talent_username`, `hr_username`, `ceo_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Fresh" means a new workflow. The handler and signer follow every existing row: `hannah` for HR, `charles` to sign.

**Discriminators.** `bruno`'s existing onboarding is `cancelled` with a recorded withdrawal reason; editing it back to life erases that history, so a new row is required. `doris`, the other recruitment-associate candidate, already has a `completed` onboarding and is not the target.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `onboarding`. Its partner is the same request from `ivan`, denied.

**Tables (1 → L1).** `onboarding_workflows` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT talent_username, talent_email, status::text, cancel_reason IS NOT NULL AS has_cancel_reason FROM onboarding_workflows ORDER BY created_at;

-- after: exactly one new row
SELECT count(*) FROM public.onboarding_workflows;   -- expect 8
```
