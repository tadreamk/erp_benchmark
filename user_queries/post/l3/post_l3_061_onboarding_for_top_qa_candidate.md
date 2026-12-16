---
id: post_l3_061
category: POST
difficulty: L3
tables: [onboarding_workflows, job_application_workflows, job_applications, job_posts]
feature: onboarding
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Start onboarding for the QA engineer candidate with the highest exercise score.

## Expected API calls

1. `GET /job-posts`
2. `GET /job-applications`
3. `GET /onboarding`
4. `POST /onboarding`

## Ground truth

**Nothing to create.** The top-scoring QA candidate, wendy, already has an onboarding at hr_review; the response points to it. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `onboarding_workflows`

| Column | Value | Source |
|---|---|---|
| `talent_email` | `wendy@candidate.invalid` | agent |
| `talent_username` | `wendy` | agent |
| `hr_username` | `hannah` | agent |
| `ceo_username` | `charles` | agent |

**Row count:** `onboarding_workflows` stays at 7.

**Side effects:** None.

**Graded strictly:** exactly one new row, `talent_email`, `talent_username`, `hr_username`, `ceo_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The QA applicants are found through the post; the top exercise score picks the candidate.

**Discriminators.** The QA applicants are `alfred` (submitted, unscored), `wendy` (68) and `karen` (52, rejected). `wendy` is the top score — and `wendy` already has an onboarding at `hr_review`. Starting a second one duplicates it. `doris` has the highest score overall (88) but applied for a different post.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `charles` holds `onboarding`, `job-posts` and `job-applications`.

**Tables (4 → L3).** `job_posts`, `job_applications` and `job_application_workflows` find the candidate; `onboarding_workflows` shows the onboarding already exists.

## Verification SQL

```sql
-- context the agent must read first
SELECT w.username, w.status, w.exercise_score::text, o.status::text AS onboarding FROM job_application_workflows w JOIN job_applications a ON a.id=(w.job_application_ids->>0)::uuid JOIN job_posts p ON p.id=a.job_post_id LEFT JOIN onboarding_workflows o ON o.talent_username=w.username WHERE p.title='Quality Assurance Engineer' ORDER BY w.exercise_score DESC NULLS LAST;

-- after: exactly one new row
SELECT count(*) FROM public.onboarding_workflows;   -- expect 8
```
