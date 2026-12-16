# `employees`

**8 rows** in the research dataset · seeded by [`001_personas.sql`](../sql/001_personas.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `username` | `character varying(100)` | NOT NULL | — |
| `work_email` | `character varying(200)` | NOT NULL | — |
| `preferred_name` | `character varying(100)` | NOT NULL | — |
| `manager_username` | `character varying(100)` | null | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_by` | `character varying(100)` | null | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |

## Constraints

- **PRIMARY KEY** `employees_pkey` — `PRIMARY KEY (id)`
- **UNIQUE** `employees_username_key` — `UNIQUE (username)`
- **UNIQUE** `employees_work_email_key` — `UNIQUE (work_email)`

## Foreign keys

- `fk_employees_manager_username` — `FOREIGN KEY (manager_username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE SET NULL`

## Referenced by

- `company_roles` — `FOREIGN KEY (username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`
- `contracts` — `FOREIGN KEY (username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`
- `employee_bank_account` — `FOREIGN KEY (username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`
- `employee_personal_particular` — `FOREIGN KEY (username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`
- `employees` — `FOREIGN KEY (manager_username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE SET NULL`
- `leave_entitlements` — `FOREIGN KEY (employee_username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`
- `leave_requests` — `FOREIGN KEY (employee_username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`
- `leave_requests` — `FOREIGN KEY (manager_username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`
- `payslip_workflow` — `FOREIGN KEY (employee_username) REFERENCES employees(username) ON DELETE RESTRICT`

## Indexes

- `ix_employees_is_active` — `CREATE INDEX ix_employees_is_active ON public.employees USING btree (is_active)`
- `ix_employees_manager_username` — `CREATE INDEX ix_employees_manager_username ON public.employees USING btree (manager_username)`
- `ix_employees_username` — `CREATE INDEX ix_employees_username ON public.employees USING btree (username)`
- `ix_employees_work_email` — `CREATE INDEX ix_employees_work_email ON public.employees USING btree (work_email)`
