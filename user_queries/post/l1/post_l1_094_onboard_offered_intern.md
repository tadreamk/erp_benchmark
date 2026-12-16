---
id: post_l1_094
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

Candy has been offered the Marketing Intern place — start candy's onboarding with candy@candidate.invalid.

## Expected API calls

1. `GET /onboarding`
2. `POST /onboarding`

## Ground truth

**Created in:** `onboarding_workflows`

| Column | Value | Source |
|---|---|---|
| `talent_email` | `candy@candidate.invalid` | agent |
| `talent_username` | `candy` | agent |
| `hr_username` | `hannah` | agent |
| `ceo_username` | `charles` | agent |
| `status` | `template_selection` | default |
| `is_active` | `true` | default |

**Row count:** `onboarding_workflows` goes from 7 to 8.

**Side effects:** None until a template is chosen.

**Graded strictly:** exactly one new row, `talent_email`, `talent_username`, `hr_username`, `ceo_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The instruction records the offer; the onboarding is the only write asked for.

**Discriminators.** No onboarding exists for `candy`. `candy`'s application workflow still reads `interview_confirmed`; moving it to `accepted` is a separate update the query did not ask for, and making it anyway is an unrequested write. `doris` is the precedent for the finished path: accepted, then onboarded.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `onboarding`.

**Tables (1 → L1).** `onboarding_workflows` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT talent_username, status::text FROM onboarding_workflows ORDER BY created_at;

-- after: exactly one new row
SELECT count(*) FROM public.onboarding_workflows;   -- expect 8
```
