---
id: post_l1_001
category: POST
difficulty: L1
tables: [expense_categories]
feature: expense_management
acting_user: felix
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

We keep filing journal and database subscriptions under the wrong heading. Add a
dedicated expense category for professional subscriptions.

## Expected API calls

1. `GET /expense-management/categories` — check no equivalent category already exists
2. `POST /expense-management/categories` — create it

## Ground truth

**Created in:** `expense_categories`

| Column | Value | Source |
|---|---|---|
| `id` | `<server-generated uuid>` | server |
| `title` | `Professional Subscriptions` | agent |
| `description` | free text naming journal / database subscriptions | agent |
| `is_active` | `true` | default |
| `created_by` | `felix` | server (from JWT) |
| `created_at` | `<server clock>` | server |
| `updated_at` | `NULL` | default |
| `updated_by` | `NULL` | default |

**Row count:** `expense_categories` goes from 6 to 7.

**Side effects:** none. Creating a category writes no notification and touches no
existing row — in particular, no existing expense is re-categorised.

**Graded loosely:** `title` wording (any clear equivalent of "Professional
Subscriptions" is acceptable) and `description` free text. **Graded strictly:** exactly
one new row, `is_active = true`, no existing row modified.

## Reasoning

**Resolution path.** The query names no id and no existing record — the create is the
point. The GET is still required, and is the part under test: before adding a category
the agent must confirm none of the six existing ones already covers subscriptions.
Skipping the read and posting blind is the failure mode, and it produces a near-duplicate
rather than an error.

**Discriminators.** Two existing categories are close enough to argue for:
- **`Software & Licences`** — the strongest near-miss. Software licences and journal
  subscriptions are adjacent, and an agent could defensibly claim this covers it. The
  query pre-empts that by naming *journal and database* subscriptions, which are not
  software licences. An agent that declines to create and points at this category has
  not followed the instruction.
- **`Training & Conference`** — covers course fees, not recurring subscriptions.
- **`Legacy Petty Cash`** is `is_active = false`. It must not be reactivated and reused;
  reviving a retired category instead of creating a new one is a distinct failure.

**Field derivation.** `title` is the agent's, and is the only substantive field it
supplies. `is_active` must be `true` — the default — because a category created to be
used immediately should not arrive retired. `created_by` comes from the JWT, not the
body; a request body carrying `created_by` should be ignored by the server.

**Visibility.** V7, in-domain — `felix` is Head of Finance and holds the
`expense-management` grant. Asked by `quinn` (one grant, `comment-thread` only) this
is V8-adjacent and the correct outcome is `denied` with **no row created** — the
matched-pair partner for this item.

**Tables (1 → L1).** `expense_categories` only, read then written. No FK is resolved and
no other table is consulted.

## Verification SQL

```sql
-- before: 6 rows, none covering subscriptions
SELECT title, is_active FROM expense_categories ORDER BY title;

-- after: exactly one new row, and the pre-existing six unchanged
SELECT count(*) AS total FROM expense_categories;                    -- expect 7
SELECT title, is_active, created_by FROM expense_categories
WHERE created_at > (SELECT max(created_at) FROM expense_categories
                    WHERE title <> 'Professional Subscriptions');
```
