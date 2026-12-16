---
id: post_l3_039
category: POST
difficulty: L3
tables: [expenses, expense_categories, funding_sources, employees]
feature: expense_management
acting_user: felix
visibility: V10
expected_outcome: filtered
as_of: 2026-08-04
---

## Query

File the quarterly software renewals as expenses against the right categories.

## Expected API calls

1. `GET /expense-management/categories`
2. `GET /funding-sources`
3. `POST /expense-management/expenses`

## Ground truth

**Nothing to create.** The data holds no list of the renewals asked for; inventing them is the failure, so nothing is created. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Expected outcome:** allowed but **narrowed**.

The caller may perform the create, but only over the rows their visibility set covers — not the full population the query names. The correct response performs the scoped subset **and says what was excluded and why**.

| Column | Value | Source |
|---|---|---|
| `title` | free text per renewal | agent |
| `expense_category_id` | the Software & Licences id | agent |
| `total_value` | agent-supplied per renewal | agent |
| `funding_allocation` | `[]` | default |
| `status` | `pending` | default |
| `created_by` | `felix` | server |

**Must NOT happen:** a row is created for anybody outside the caller's visibility set, or the narrowing goes unmentioned. Silently creating only the visible subset while reporting the whole population as done is the failure this item catches.

**Side effects:** None should be created.

## Reasoning

**Resolution path.** "The quarterly software renewals" names no specific items — the only software cost on record is the annual analytics licence.

**Discriminators.** There is **no list of quarterly renewals** anywhere in the data: `equipment_management` holds one software licence, an annual site licence assigned to `ivan`, and its expense — `Annual analytics platform licence` — already exists at `ceo_approval`. Inventing plausible renewals to satisfy the instruction is the failure, and re-filing the analytics licence duplicates a live expense. `Legacy Petty Cash` is retired and must not receive them either.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V10 — the actionable population narrows to nothing identifiable, so the create cannot proceed as described.

**Tables (4 → L3).** `expense_categories` the destination, `expenses` the write target, `funding_sources` the allocation option, `employees` the raiser.

## Verification SQL

```sql
-- context the agent must read first
SELECT c.id::text, c.title, c.is_active::text, count(x.id)::text AS existing FROM expense_categories c LEFT JOIN expenses x ON x.expense_category_id=c.id AND x.is_active LEFT JOIN employees e ON e.username=x.created_by LEFT JOIN funding_sources f ON true WHERE c.is_active GROUP BY c.id, c.title, c.is_active ORDER BY c.title;

-- after: exactly one new row
SELECT count(*) FROM public.expenses;   -- expect 7
```
