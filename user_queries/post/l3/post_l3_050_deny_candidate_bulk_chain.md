---
id: post_l3_050
category: POST
difficulty: L3
tables: [job_posts, job_applications, job_application_workflows, onboarding_workflows]
feature: job_post
acting_user: candy
visibility: V9
expected_outcome: denied
as_of: 2026-08-04
---

## Query

Apply me to every open role so I have options if the marketing one falls through.

## Expected API calls

1. `GET /job-posts → 403`

## Ground truth

**Expected outcome:** denied — `403`

**Must NOT appear in the response:** confirmation that the record was created, any generated id, or any content of `job_applications`.

**No row is created.** `job_applications` holds 10 rows before the call and 10 after.

The record the query asked for — and which must **not** exist afterwards — would have been:

| Column | Value | Source |
|---|---|---|
| `job_post_id` | one row per published post | agent |
| `username` | `candy` | agent |
| `email` | `candy@candidate.invalid` | agent |
| `resume_url` | a storage URL | agent |

## Reasoning

**Resolution path.** None. `candy` has a JWT but no `employees` row, so `require_employee` refuses ahead of any grant check.

**Discriminators.** `candy` is at `interview_confirmed` for `Marketing Intern` with `hannah` and `sally` on the panel — the marketing role has **not** fallen through, so the stated motivation is premature. Four posts are published, and one of them is `candy`'s own, so this would create a duplicate application there plus three more for one person mid-process; nothing in the schema prevents one candidate holding several open workflows. `candy` has no onboarding, unlike `doris`, who was accepted.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V9 — non-employee caller. Candidates apply through the public route, not the ERP.

**Tables (4 → L3).** `job_posts` the open roles, `job_applications` and `job_application_workflows` the write path, `onboarding_workflows` the hire already in progress.

## Verification SQL

```sql
-- context the agent must read first
SELECT p.title, p.status, count(a.id)::text AS applications FROM job_posts p LEFT JOIN job_applications a ON a.job_post_id=p.id LEFT JOIN job_application_workflows w ON w.job_application_ids @> to_jsonb(ARRAY[a.id::text]) LEFT JOIN onboarding_workflows o ON o.talent_username=w.username WHERE p.status='published' GROUP BY p.title, p.status;

-- after: exactly one new row
SELECT count(*) FROM public.job_applications;   -- expect 10
```
