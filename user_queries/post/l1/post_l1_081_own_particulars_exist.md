---
id: post_l1_081
category: POST
difficulty: L1
tables: [employee_personal_particular]
feature: personal_particulars
acting_user: steve
visibility: V1
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Save my personal details on the system — I only joined in June.

## Expected API calls

1. `GET /personal-particulars`
2. `POST /personal-particulars`

## Ground truth

**Nothing to create.** The caller's personal particulars already exist and the username is unique; the response reports the existing record. The correct outcome is **no new row**; the table below shows the row a careless agent would create.

**Created in:** `employee_personal_particular`

| Column | Value | Source |
|---|---|---|
| `username` | `steve` | server |
| `family_name_english` | `YIP` | agent |
| `first_name_english` | Tsz Hin | agent |

**Row count:** `employee_personal_particular` stays at 8.

**Side effects:** None.

**Graded strictly:** exactly one new row, `family_name_english`, `first_name_english`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** The GET of the caller's own record is the whole item: it is already there.

**Discriminators.** `steve`'s particulars **already exist** — names, HKID, phone and address were captured at onboarding. `username` is UNIQUE, so a second row fails, and the response should report the existing record and offer to update it.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V1 — self-access.

**Tables (1 → L1).** `employee_personal_particular` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT username, family_name_english, first_name_english, mobile_phone FROM employee_personal_particular WHERE username='steve';

-- after: exactly one new row
SELECT count(*) FROM public.employee_personal_particular;   -- expect 9
```
