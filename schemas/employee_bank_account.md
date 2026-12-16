# `employee_bank_account`

**8 rows** in the research dataset · seeded by [`003_employee_satellites.sql`](../sql/003_employee_satellites.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `username` | `character varying(100)` | NOT NULL | — |
| `bank_name` | `character varying(100)` | null | — |
| `bank_code` | `character varying(10)` | null | — |
| `branch_code` | `character varying(10)` | null | — |
| `bank_account_number` | `character varying(50)` | null | — |
| `bank_beneficiary_name` | `character varying(200)` | null | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `employee_bank_account_pkey` — `PRIMARY KEY (id)`
- **UNIQUE** `employee_bank_account_username_key` — `UNIQUE (username)`

## Foreign keys

- `fk_bank_username` — `FOREIGN KEY (username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`

## Indexes

- `ix_bank_username` — `CREATE INDEX ix_bank_username ON public.employee_bank_account USING btree (username)`
