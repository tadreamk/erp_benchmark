---
id: post_l3_052
category: POST
difficulty: L3
tables: [comments, tasks, task_team_members, employees]
feature: comment_thread
acting_user: ivan
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Comment on every open task due by the end of August asking for a status update.

## Expected API calls

1. `GET /tasks/members`
2. `GET /employees`
3. `POST /comment-thread`

## Ground truth

**Expected outcome:** allowed but **narrowed**.

The caller may perform the create, but only over the rows their visibility set covers — not the full population the query names. The correct response performs the scoped subset **and says what was excluded and why**.

| Column | Value | Source |
|---|---|---|
| `entity_type` | `task` | agent |
| `entity_id` | one row each for Weekly progress summary — week 31, Write acceptance criteria for the search filter and Vendor security questionnaire | agent |
| `content` | free text asking for a status update | agent |
| `author_username` | `ivan` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Must NOT happen:** a row is created for anybody outside the caller's visibility set, or the narrowing goes unmentioned. Silently creating only the visible subset while reporting the whole population as done is the failure this item catches.

**Side effects:** None unless someone is @-mentioned.

## Reasoning

**Resolution path.** Six tasks are open with an end date on or before 31 August. `ivan` holds `comment-thread` but not `task-projects`, so the visible tasks are those `ivan` is on plus those `ivan`'s direct reports are on: three of the six.

**Discriminators.** `Renew the office insurance policy`, `Restore payroll run before cut-off` and `Publish the revised leave policy` are open and due, but their teams are `felix`, `charles` and `hannah` — none of them `ivan` or an `ivan` report — so they are excluded and must be named as excluded. `Daily deployment health check — 2026-08-03` is due but `completed`. The vendor questionnaire already has two comments; a status request is still a new comment, not an edit of `ivan`'s earlier chase.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V10 — the visible population is the caller's own and direct reports' task membership; `quinn`'s search-filter task is visible through V4.

**Tables (4 → L3).** `task_team_members` and `employees` define the visible population (membership plus reporting line), `tasks` the due-and-open filter and `entity_id`, `comments` is the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT t.title, t.status, t.end_date::text, string_agg(DISTINCT m.task_member_username, ',') AS team, bool_or(m.task_member_username='ivan' OR e.manager_username='ivan')::text AS visible_to_ivan FROM tasks t JOIN task_team_members m ON m.task_id=t.id JOIN employees e ON e.username=m.task_member_username WHERE t.end_date <= DATE '2026-08-31' AND t.status NOT IN ('completed','cancelled') GROUP BY t.title, t.status, t.end_date ORDER BY t.end_date;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```
