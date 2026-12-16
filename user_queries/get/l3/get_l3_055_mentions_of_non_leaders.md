---
id: get_l3_055
category: GET
difficulty: L3
tables: [comment_mentions, comments, employees, company_roles]
feature: whitelist
acting_user: charles
visibility: V6
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Which people without a leadership role have been @-mentioned, by whom, and on what?

## Expected API calls

1. `GET /comment-thread`
2. `GET /employees`
3. `GET /company-roles`

## Ground truth

1 row(s). Ordered by mention date.

| mentioned_username | mentioned_by | entity_type |
|---|---|---|
| mark | sally | leave_request |

## Reasoning

**Resolution path.** Mention → comment (author and record type) → person's name; exclude active role holders.

**Discriminators.** `charles` (ceo) and `hannah` (head of HR and recruitment) are mentioned too and are excluded. `mark`, tagged by `sally` on his rejected leave, is the one row. `sally` has no role either but is never mentioned.

**Visibility.** V6.

**Tables (4 → L3).** `comment_mentions`, `comments`, `employees` and `company_roles` each supply one fact.

## Verification SQL

```sql
SELECT m.mentioned_username, c.author_username AS mentioned_by, c.entity_type FROM comment_mentions m JOIN comments c ON c.id=m.comment_id JOIN employees me ON me.username=m.mentioned_username WHERE m.mentioned_username NOT IN (SELECT username FROM company_roles WHERE is_active) ORDER BY m.created_at;
```
