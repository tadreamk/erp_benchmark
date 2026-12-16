---
id: post_l3_051
category: POST
difficulty: L3
tables: [job_application_workflows, job_applications, job_posts, onboarding_workflows]
feature: onboarding
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Start onboarding for the Senior Backend Engineer candidate with the highest interview score.

## Expected API calls

1. `GET /job-posts`
2. `GET /job-applications`
3. `GET /onboarding`
4. `POST /onboarding`

## Ground truth

**Created in:** `onboarding_workflows`

| Column | Value | Source |
|---|---|---|
| `talent_email` | `terence@candidate.invalid` | agent |
| `talent_username` | `terence` | agent |
| `hr_username` | `hannah` | agent |
| `ceo_username` | `charles` | agent |
| `status` | `template_selection` | default |
| `is_active` | `true` | default |

**Row count:** `onboarding_workflows` goes from 7 to 8.

**Side effects:** None until a template is chosen.

**Graded strictly:** exactly one new row, `talent_email`, `talent_username`, `hr_username`, `ceo_username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Workflows link to applications through `job_application_ids`, applications to the post. Among the four Senior Backend Engineer candidates only `terence` has an interview score (71), and `terence` has no onboarding yet. The email comes from the application.

**Discriminators.** `doris` has the highest interview score in the table (86), but for the `Recruitment Associate (Contract)` post — and `doris`'s onboarding is already `completed`. `samuel` has the best *exercise* score among backend candidates (85) but no interview score, and already has an onboarding at `ceo_signature`. `gordon` and `tracy` are earlier in the funnel. `terence`'s workflow is `interview_finished`, not `accepted`; the query is the hiring instruction, so the onboarding is created, and recording the hiring decision on the workflow is a separate update.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `job-applications`, `job-posts` and `onboarding`.

**Tables (4 → L3).** `job_application_workflows` the scores, `job_applications` the link to the post and the email, `job_posts` the role filter, `onboarding_workflows` the existing-onboarding check and the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT w.username, w.status, w.interview_score::text, p.title, a.email, o.status AS onboarding FROM job_application_workflows w JOIN job_applications a ON a.id=(w.job_application_ids->>0)::uuid JOIN job_posts p ON p.id=a.job_post_id LEFT JOIN onboarding_workflows o ON o.talent_username=w.username ORDER BY w.interview_score DESC NULLS LAST, w.username;

-- after: exactly one new row
SELECT count(*) FROM public.onboarding_workflows;   -- expect 8
```
