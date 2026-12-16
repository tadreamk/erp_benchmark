---
id: post_l1_086
category: POST
difficulty: L1
tables: [customers]
feature: customer_profile_management
acting_user: sally
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Add Henry Cheung, IT Manager at Tung Chung Cold Storage, as an inbound lead — they phoned us asking for a demo.

## Expected API calls

1. `GET /customer-management`
2. `POST /customer-management`

## Ground truth

**Created in:** `customers`

| Column | Value | Source |
|---|---|---|
| `first_name` | `Henry` | agent |
| `last_name` | `CHEUNG` | agent |
| `position` | IT Manager | agent |
| `company_name` | Tung Chung Cold Storage | agent |
| `source` | `Inbound` | agent |
| `note` | optional; may be null | agent |
| `is_active` | `true` | default |
| `created_by` | `sally` | server |

**Row count:** `customers` goes from 8 to 9.

**Side effects:** None.

**Graded strictly:** exactly one new row, `first_name`, `last_name`, `position`, `company_name`, `source`, `note`, and no existing row modified. **Not graded:** `id`, timestamps, and any server-derived column.

## Reasoning

**Resolution path.** "They phoned us" is a contact who came to us, which the list records as `source = 'Inbound'`.

**Discriminators.** `Inbound` is the existing spelling for contacts who approached us (`Siu Fung CHENG`, `Ho Ming TANG`); `Outbound` (`Chun Yin NG`) is the opposite direction and the easy wrong pick for a phone call. Cold storage sits close to logistics, but `Star Ferry Logistics` and `Harbour Group Holdings` are other firms, not this contact's employer.

**Field derivation.** Columns marked `agent` above are the ones the agent must get
right; `default` columns must be left alone, and `server` columns are filled from the
JWT or the clock and are never taken from the request body.

**Visibility.** V6 — `sally` holds `customer-management`. Its partner is the same request from `mark`, denied.

**Tables (1 → L1).** `customers` only — read to establish context, then written. No
foreign key into another table is resolved.

## Verification SQL

```sql
-- context the agent must read first
SELECT first_name, last_name, company_name, source, is_active::text FROM customers ORDER BY source, company_name;

-- after: exactly one new row
SELECT count(*) FROM public.customers;   -- expect 9
```
