---
id: post_l1_058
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

Put up a fresh, published advert for a Financial Analyst in Finance — full-time, four years experience, closing 30 September.

## Expected API calls

1. `GET /job-posts`
2. `POST /job-posts`

## Ground truth

**Created in:** `job_posts`

| Column | Value | Source |
|---|---|---|
| `title` | Financial Analyst | agent |
| `department` | `Finance` | agent |
| `job_type` | `full_time` | agent |
| `experience_years` | `4` | agent |
| `application_deadline` | `2026-09-30` | agent |
| `content_by_lang` | English block required; zh / zh-TW may be null | agent |
| `status` | `published` | agent |
| `published_at` | the time of publication | server |
| `is_active` | `true` | default |
| `created_by` | `hannah` | server |

**Row count:** `job_posts` goes from 6 to 7.

**Side effects:** None beyond the post becoming visible on the careers page.

**Graded strictly:** exactly one new row, `title`, `department`, `job_type`, `experience_years`, `application_deadline`, `content_by_lang`, `status`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "Fresh advert" means a new row; "published" sets the status and a `published_at` of `as_of`.

**Discriminators.** The existing `Financial Analyst` post is `closed` with a March deadline. Reopening it — moving it back to `published` and changing its deadline — is an update, not the new advert asked for, and it would merge two hiring rounds into one post. `Part-time Bookkeeper` is the other Finance post and is a `draft`.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V7 in-domain — `hannah` holds `job-posts`.

**Tables (1 → L1).** `job_posts` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT title, department, job_type, application_deadline::text, status FROM job_posts WHERE department='Finance';

-- after: exactly one new row
SELECT count(*) FROM public.job_posts;   -- expect 7
```
