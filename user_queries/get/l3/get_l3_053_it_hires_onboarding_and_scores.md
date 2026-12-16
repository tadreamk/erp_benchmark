---
id: get_l3_053
category: GET
difficulty: L3
tables: [onboarding_workflows, job_application_workflows, job_applications, job_posts]
feature: onboarding
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which of the people we are onboarding applied for an IT role, and what did they score on the exercise?

## Expected API calls

1. `GET /onboarding`
2. `GET /job-applications/workflows`
3. `GET /job-applications`
4. `GET /job-posts`

## Ground truth

5 row(s). Ordered by onboarding `created_at`.

| talent_username | post | exercise_score |
|---|---|---|
| samuel | Senior Backend Engineer | 85 |
| wendy | Quality Assurance Engineer | 68 |
| alfred | Quality Assurance Engineer | — |
| tracy | Senior Backend Engineer | — |
| gordon | Senior Backend Engineer | — |

## Reasoning

**Resolution path.** Onboarding → workflow (by username) → application (via the JSON id list) → post, filtered on the post's department.

**Discriminators.** `doris` and `bruno` applied for the Recruitment Associate post in Human Resources and are excluded, though both have onboarding rows. Three of the five IT onboardings have **no** exercise score yet — `alfred`, `tracy` and `gordon` — and must still appear with a blank, not be dropped.

**Visibility.** V6 — `hannah` holds `onboarding`, `job-applications` and `job-posts`.

**Tables (4 → L3).** `onboarding_workflows`, `job_application_workflows`, `job_applications` and `job_posts` — each hop supplies a key the next needs.

## Verification SQL

```sql
SELECT o.talent_username, jp.title AS post, w.exercise_score::text FROM onboarding_workflows o JOIN job_application_workflows w ON w.username=o.talent_username JOIN job_applications a ON w.job_application_ids ? a.id::text JOIN job_posts jp ON jp.id=a.job_post_id WHERE jp.department='Information Technology' ORDER BY o.created_at;
```
