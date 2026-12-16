# `contracts`

**10 rows** in the research dataset · seeded by [`003_employee_satellites.sql`](../sql/003_employee_satellites.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `username` | `character varying(100)` | NOT NULL | — |
| `candidate_title` | `character varying(10)` | null | — |
| `candidate_first_name` | `character varying(100)` | null | — |
| `candidate_last_name` | `character varying(100)` | null | — |
| `address` | `text` | null | — |
| `position` | `character varying(200)` | null | — |
| `work_location` | `character varying(200)` | null | — |
| `employment_type` | `character varying(50)` | null | — |
| `start_date` | `date` | null | — |
| `employment_end_date` | `date` | null | — |
| `probation_end_date` | `date` | null | — |
| `contract_pay_type` | `character varying(20)` | NOT NULL | `'monthly'::character varying` |
| `monthly_salary` | `numeric(12,2)` | null | — |
| `hourly_rate` | `numeric(12,2)` | null | — |
| `living_allowance` | `numeric(12,2)` | null | — |
| `annual_leave_days` | `integer` | null | — |
| `remote_work_days` | `integer` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `contracts_pkey` — `PRIMARY KEY (id)`
- **CHECK** `contracts_contract_pay_type_check` — `CHECK (((contract_pay_type)::text = ANY ((ARRAY['monthly'::character varying, 'hourly'::character varying])::text[])))`
- **CHECK** `contracts_employment_type_check` — `CHECK (((employment_type IS NULL) OR ((employment_type)::text = ANY ((ARRAY['Full-time'::character varying, 'Part-time'::character varying, 'Contractor'::character varying, 'Intern'::character varying])::text[]))))`

## Foreign keys

- `fk_contract_username` — `FOREIGN KEY (username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`

## Indexes

- `ix_contracts_active_start_date_desc` — `CREATE INDEX ix_contracts_active_start_date_desc ON public.contracts USING btree (is_active, start_date DESC)`
- `ix_contracts_username_start_date_desc` — `CREATE INDEX ix_contracts_username_start_date_desc ON public.contracts USING btree (username, start_date DESC)`
- `uq_contracts_active_username` — `CREATE UNIQUE INDEX uq_contracts_active_username ON public.contracts USING btree (username) WHERE (is_active = true)`
