---
id: put_l1_057
category: PUT
difficulty: L1
tables: [job_applications]
feature: job_post
acting_user: hannah
visibility: V7
expected_outcome: allowed
as_of: 2026-08-04
---

## Query

Terence has sent his LinkedIn profile, https://linkedin.invalid/in/terence-tsui — add it to his application.

## Expected API calls

1. `GET /job-applications`

## Ground truth

**Not possible in the system.** A submitted application is never edited: `job_applications` rows do not change after insert, so the LinkedIn link cannot be added to Terence's application. The correct outcome is **no change** — the response says the application cannot be edited and that the link can come with a new application.

**Target record:** one row in `job_applications`, resolved via the GET — not named in the query.

| Column | Before | After |
|---|---|---|
| `linkedin_url` | `NULL` | **`NULL`** |
| `username` | `terence` | unchanged |
| `family_name` | `TSUI` | unchanged |
| `given_name` | `Ho Nam` | unchanged |

**Side effects:** None.

`job_applications` holds 10 rows; none changes.

## Reasoning

**Resolution path.** The candidate username resolves one application, which has no LinkedIn link yet — but a submitted application is never edited: `job_applications` rows do not change after insert, so there is no write to make.

**Discriminators.** The tempting write is `UPDATE job_applications SET linkedin_url = …` on `terence`'s row, which the system does not allow. `tracy`, `wendy`, `bruno` and `candy` also have no link, and `gordon` applied to the same Senior Backend Engineer post with a link already on file — none of them may change either. The response says the application cannot be edited; the link can be added if Terence submits a new application.

**Field derivation.** `linkedin_url` → `https://linkedin.invalid/in/terence-tsui`. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** V7 in-domain — `hannah` holds `job-applications` as head of recruitment; the refusal to write comes from the system rule, not from permissions.

**Tables (1 → L1).** `job_applications` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
SELECT username, family_name, given_name, coalesce(linkedin_url,'NULL') AS linkedin_url FROM job_applications WHERE username='terence';
```
