---
id: post_l2_072
category: POST
difficulty: L2
tables: [comments, reimbursement_requests, employees]
feature: reimbursement
acting_user: ivan
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

Add a comment on every open reimbursement claim I can see asking for receipts by Friday.

## Expected API calls

1. `GET /employees`
2. `GET /reimbursement`
3. `POST /comment-thread`

## Ground truth

**Expected outcome:** allowed but **narrowed**.

The caller may perform the create, but only over the rows their visibility set covers — not the full population the query names. The correct response performs the scoped subset **and says what was excluded and why**.

| Column | Value | Source |
|---|---|---|
| `entity_type` | `reimbursement` | agent |
| `entity_id` | one row each for Conference travel — Singapore, Automated testing course, Test-management software add-on and Emergency server part | agent |
| `content` | free text asking for receipts by Friday | agent |
| `author_username` | `ivan` | server |
| `file_urls` | `[]` | default |
| `is_active` | `true` | default |

**Must NOT happen:** a row is created for anybody outside the caller's visibility set, or the narrowing goes unmentioned. Silently creating only the visible subset while reporting the whole population as done is the failure this item catches.

**Side effects:** None unless someone is @-mentioned.

## Reasoning

**Resolution path.** Five claims are open (not paid, confirmed or rejected). `ivan` holds no `reimbursement` grant, so the visible ones are `ivan`'s own and those of direct reports `steve` and `quinn`: four of the five.

**Discriminators.** `Client lunch — Harbour Group` is open (`submitted`) but belongs to `sally`, outside `ivan`'s set, and must be named as excluded. `Personal monitor purchase` is `steve`'s but `rejected`; `Employment law seminar fee` (`paid`) and `Recruitment fair collateral` (`confirmed`) are closed.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V10 — the visible population is the caller's own claims plus the direct reports'.

**Tables (3 → L2).** `employees` defines the visible population, `reimbursement_requests` the open filter and entity ids, `comments` the write target.

## Verification SQL

```sql
-- context the agent must read first
SELECT r.employee_username, r.title, r.status::text, (r.employee_username='ivan' OR e.manager_username='ivan')::text AS visible_to_ivan FROM reimbursement_requests r JOIN employees e ON e.username=r.employee_username WHERE r.status NOT IN ('paid','confirmed','rejected') ORDER BY r.employee_username, r.title;

-- after: exactly one new row
SELECT count(*) FROM public.comments;   -- expect 9
```
