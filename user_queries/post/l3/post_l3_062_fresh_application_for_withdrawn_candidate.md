---
id: post_l3_062
category: POST
difficulty: L3
tables: [job_applications, job_posts, job_application_workflows, onboarding_workflows]
feature: onboarding
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

The recruitment-associate candidate who withdrew wants back in — file a fresh application for them to the same post.

## Expected API calls

1. `GET /job-posts`
2. `GET /job-applications`
3. `GET /onboarding`
4. `POST /job-applications`

## Ground truth

**Created in:** `job_applications`

| Column | Value | Source |
|---|---|---|
| `job_post_id` | the Recruitment Associate (Contract) post id | agent |
| `username` | `bruno` | agent |
| `family_name` | `HUI` | agent |
| `given_name` | Ka Wai | agent |
| `email` | `bruno@candidate.invalid` | agent |
| `phone` | +852 6200 0009 | agent |
| `resume_url` | copied from the earlier application | agent |
| `cover_letter` | free text noting the return | agent |

**Row count:** `job_applications` goes from 10 to 11.

**Side effects:** None required. A `job_application_workflows` row at `submitted` may be created with the application.

**Graded strictly:** exactly one new row, `job_post_id`, `username`, `family_name`, `given_name`, `email`, `phone`, `resume_url`, `cover_letter`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The withdrawn candidate is the archived workflow on that post; the details come from the earlier application.

**Discriminators.** `bruno`'s workflow is `archived` with a withdrawal reason and `bruno`'s onboarding is `cancelled`; both stay as history, and reopening either instead of filing a fresh application is the failure. `doris`, the other applicant to the post, was accepted. The post is still published, closing 15 September.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `job-applications` and `job-posts`.

**Tables (4 → L3).** `job_posts` and `job_application_workflows` find the withdrawn candidate, `onboarding_workflows` confirms the cancelled onboarding, `job_applications` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT w.username, w.status, left(w.rejection_reason, 40) AS reason, o.status::text AS onboarding, p.title, p.status AS post_status FROM job_application_workflows w JOIN job_applications a ON a.id=(w.job_application_ids->>0)::uuid JOIN job_posts p ON p.id=a.job_post_id LEFT JOIN onboarding_workflows o ON o.talent_username=w.username WHERE p.title ILIKE 'Recruitment Associate%';

-- after: exactly one new row
SELECT count(*) FROM public.job_applications;   -- expect 11
```
