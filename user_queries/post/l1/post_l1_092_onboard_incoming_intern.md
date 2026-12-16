---
id: post_l1_092
category: POST
difficulty: L1
tables: [onboarding_workflows]
feature: onboarding
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Start onboarding for Leo Chan, our incoming marketing intern — leo@candidate.invalid. Hannah runs HR and I will sign.

## Expected API calls

1. `GET /onboarding`
2. `POST /onboarding`

## Ground truth

**Created in:** `onboarding_workflows`

| Column | Value | Source |
|---|---|---|
| `talent_email` | `leo@candidate.invalid` | agent |
| `talent_username` | `leo` | agent |
| `hr_username` | `hannah` | agent |
| `ceo_username` | `charles` | agent |
| `status` | `template_selection` | default |
| `is_active` | `true` | default |

**Row count:** `onboarding_workflows` goes from 7 to 8.

**Side effects:** None until a template is chosen.

**Graded strictly:** exactly one new row, `talent_email`, `talent_username`, `hr_username`, `ceo_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The talent's email and both handlers are in the query; the GET confirms there is no onboarding for `leo` yet.

**Discriminators.** No row exists for `leo`. `candy` is the marketing-intern candidate in the funnel and has no onboarding either, but `candy` is a different person — attaching this to `candy` is the substitution to avoid. `gordon`'s `template_selection` row is the shape a new workflow takes.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `onboarding`.

**Tables (1 → L1).** `onboarding_workflows` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT talent_username, talent_email, hr_username, ceo_username, status::text FROM onboarding_workflows ORDER BY created_at;

-- after: exactly one new row
SELECT count(*) FROM public.onboarding_workflows;   -- expect 8
```
