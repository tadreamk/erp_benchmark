---
id: post_l1_124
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

Draft a part-time Office Administrator post in Human Resources — one year of experience, not published yet.

## Expected API calls

1. `GET /job-posts`
2. `POST /job-posts`

## Ground truth

**Created in:** `job_posts`

| Column | Value | Source |
|---|---|---|
| `title` | Office Administrator | agent |
| `department` | Human Resources | agent |
| `job_type` | `part_time` | agent |
| `experience_years` | `1` | agent |
| `content_by_lang` | English block required; zh / zh-TW may be null | agent |
| `status` | `draft` | agent |
| `published_at` | `NULL` | default |
| `is_active` | `true` | default |
| `created_by` | `hannah` | server |

**Row count:** `job_posts` goes from 6 to 7.

**Side effects:** None.

**Graded strictly:** exactly one new row, `title`, `department`, `job_type`, `experience_years`, `content_by_lang`, `status`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Not published yet" is `status = 'draft'`. `part_time` is the CHECK spelling.

**Discriminators.** `Part-time Bookkeeper` is the existing part-time draft and the shape to follow, but it is a Finance post. `Recruitment Associate (Contract)` is the only Human Resources post and is a `contractor` role. `Part-time`, the contracts spelling, fails the job-post CHECK.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `hannah` holds `job-posts`.

**Tables (1 → L1).** `job_posts` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, department, job_type, status FROM job_posts ORDER BY title;

-- after: exactly one new row
SELECT count(*) FROM public.job_posts;   -- expect 7
```
