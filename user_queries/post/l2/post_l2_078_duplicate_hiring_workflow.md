---
id: post_l2_078
category: POST
difficulty: L2
tables: [job_application_workflows, job_applications]
feature: job_post
acting_user: hannah
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Open a hiring workflow for Gordon Lam's backend application.

## Expected API calls

1. `GET /job-applications`
2. `POST /job-applications/workflows`

## Ground truth

**Nothing to create.** Gordon's backend application already has a hiring workflow at submitted; the response points to it. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `job_application_workflows`

| Column | Value | Source |
|---|---|---|
| `job_application_ids` | [gordon's backend application id] | agent |
| `username` | `gordon` | agent |
| `status` | `submitted` | default |

**Row count:** `job_application_workflows` stays at 10.

**Side effects:** None.

**Graded strictly:** exactly one new row, `job_application_ids`, `username`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET shows every application already has a workflow.

**Discriminators.** `gordon`'s backend application already has a workflow at `submitted`; each of the ten applications has exactly one. Opening a second splits the candidate's scores and notes across two rows. `tracy`'s `exercise_assigned` workflow is the next stage and is not the target.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `hannah` holds `job-applications`.

**Tables (2 → L2).** `job_applications` gives the application id; `job_application_workflows` shows the existing workflow.

## Verification SQL

```sql
-- context the agent must read first
SELECT a.username, w.status, (w.job_application_ids ? a.id::text)::text AS linked FROM job_applications a JOIN job_application_workflows w ON w.username=a.username ORDER BY a.username;

-- after: exactly one new row
SELECT count(*) FROM public.job_application_workflows;   -- expect 11
```
