---
id: put_l1_054
category: PUT
difficulty: L1
tables: [onboarding_workflows]
feature: onboarding
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Alfred has sent in his new-joiner details — move his onboarding on to HR review.

## Expected API calls

1. `GET /onboarding`
2. `PUT /onboarding/{id}`

## Ground truth

**Target record:** one row in `onboarding_workflows`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `status` | `talent_input` | **`hr_review`** |
| `talent_submitted_at` | `NULL` | **`<server clock at call time>`** |
| `talent_username` | `alfred` | unchanged |

**Side effects:** None. `talent_submitted_at` is stamped by the server, not taken from the request.

`onboarding_workflows` holds 7 rows; exactly one changes.

## Reasoning

**Resolution path.** The talent username resolves one workflow; it sits at `talent_input`, the stage just before `hr_review`.

**Discriminators.** `wendy`'s onboarding is **already** at `hr_review` and is the row an agent lands on if it searches by the target status instead of the person. `samuel` is one stage further on, at `ceo_signature`. Skipping straight to `ceo_signature` for `alfred` would bypass HR's own check.

**Field derivation.** `status` → `hr_review`, `talent_submitted_at` → `<server clock at call time>`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `onboarding` and is the HR handler on every workflow.

**Tables (1 → L1).** `onboarding_workflows` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT talent_username, status::text, coalesce(talent_submitted_at::text,'NULL') AS talent_submitted_at FROM onboarding_workflows WHERE talent_username='alfred';
```
