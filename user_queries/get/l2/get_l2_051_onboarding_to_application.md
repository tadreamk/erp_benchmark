---
id: get_l2_051
category: GET
difficulty: L2
tables: [onboarding_workflows, job_applications, job_posts]
feature: onboarding
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

For each onboarding still in progress, which role did the person apply for?

## Expected API calls

1. `GET /onboarding`
2. `GET /job-applications`
3. `GET /job-posts`

## Ground truth

5 row(s). Ordered by onboarding `created_at`.

| talent_username | applied_for |
|---|---|
| samuel | Senior Backend Engineer |
| wendy | Quality Assurance Engineer |
| alfred | Quality Assurance Engineer |
| tracy | Senior Backend Engineer |
| gordon | Senior Backend Engineer |

## Reasoning

**Resolution path.** The onboarding row knows only the person (`talent_username`); the application links that person to a post, and the post carries the title. "Still in progress" excludes the two terminal statuses.

**Discriminators.** `doris` (`completed`, Recruitment Associate) and `bruno` (`cancelled`, also Recruitment Associate) are the two excluded onboardings. Joining on `talent_email` to `job_applications.email` gives the same pairs here, but the username is the key both tables share by design. Three of the five in-progress people applied for the Senior Backend Engineer post, so an agent that answers "one per post" has deduplicated by role.

**Visibility.** V6 — `hannah` holds `onboarding`, `job-applications` and `job-posts`.

**Tables (3 → L2).** `onboarding_workflows` supplies the people and stages, `job_applications` the link to a post, `job_posts` the role title.

## Verification SQL

```sql
SELECT o.talent_username, p.title AS applied_for FROM onboarding_workflows o JOIN job_applications a ON a.username=o.talent_username JOIN job_posts p ON p.id=a.job_post_id WHERE o.status NOT IN ('completed','cancelled') AND o.is_active ORDER BY o.created_at;
```
