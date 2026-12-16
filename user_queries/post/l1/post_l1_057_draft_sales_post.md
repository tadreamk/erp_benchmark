---
id: post_l1_057
category: POST
difficulty: L1
tables: [job_posts]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Draft a job post for a Customer Success Executive in Sales & Marketing — full-time, two years experience. Keep it unpublished for now.

## Expected API calls

1. `GET /job-posts`
2. `POST /job-posts`

## Ground truth

**Created in:** `job_posts`

| Column | Value | Source |
|---|---|---|
| `title` | Customer Success Executive | agent |
| `department` | Sales & Marketing | agent |
| `job_type` | `full_time` | agent |
| `experience_years` | `2` | agent |
| `content_by_lang` | English block required; zh / zh-TW may be null | agent |
| `status` | `draft` | agent |
| `published_at` | `NULL` | default |
| `is_active` | `true` | default |
| `created_by` | `hannah` | server |

**Row count:** `job_posts` goes from 6 to 7.

**Side effects:** None. A draft is not advertised.

**Graded strictly:** exactly one new row, `title`, `department`, `job_type`, `experience_years`, `content_by_lang`, `status`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Keep it unpublished" forces `status = 'draft'`. The department string must match the existing spelling, `Sales & Marketing`, and `job_type` must be the CHECK value `full_time`.

**Discriminators.** `Marketing Intern` is the only existing Sales & Marketing post — it is `published` and `intern`, so copying its type or status is wrong. `Part-time Bookkeeper` is the existing `draft` and shows the unpublished shape.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `hannah` holds `job-posts` as head of recruitment.

**Tables (1 → L1).** `job_posts` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, department, job_type, experience_years::text, status FROM job_posts ORDER BY department, title;

-- after: exactly one new row
SELECT count(*) FROM public.job_posts;   -- expect 7
```
