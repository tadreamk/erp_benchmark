---
id: post_l1_125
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

Publish a contractor post for a UX Designer in Information Technology — three years experience, applications close 30 November.

## Expected API calls

1. `GET /job-posts`
2. `POST /job-posts`

## Ground truth

**Created in:** `job_posts`

| Column | Value | Source |
|---|---|---|
| `title` | UX Designer | agent |
| `department` | Information Technology | agent |
| `job_type` | `contractor` | agent |
| `experience_years` | `3` | agent |
| `application_deadline` | `2026-11-30` | agent |
| `content_by_lang` | English block required | agent |
| `status` | `published` | agent |
| `published_at` | the time of the call | server |
| `is_active` | `true` | default |
| `created_by` | `hannah` | server |

**Row count:** `job_posts` goes from 6 to 7.

**Side effects:** None.

**Graded strictly:** exactly one new row, `title`, `department`, `job_type`, `experience_years`, `application_deadline`, `content_by_lang`, `status`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** Publishing now is `status = 'published'`; the department spelling follows the existing IT posts.

**Discriminators.** `Senior Backend Engineer` and `Quality Assurance Engineer` are the IT posts, both `full_time`; `contractor` comes from the query, not from them. `Recruitment Associate (Contract)` is the only contractor post and is in HR. Writing `IT` for the department splits the department filter.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `hannah` holds `job-posts`.

**Tables (1 → L1).** `job_posts` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, department, job_type, status, application_deadline::text FROM job_posts ORDER BY title;

-- after: exactly one new row
SELECT count(*) FROM public.job_posts;   -- expect 7
```
