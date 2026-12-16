# `leave_entitlements`

**17 rows** in the research dataset · seeded by [`003_employee_satellites.sql`](../sql/003_employee_satellites.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `bigint` | NOT NULL | `nextval('leave_entitlements_id_seq'::regclass)` |
| `employee_username` | `character varying(100)` | NOT NULL | — |
| `leave_type` | `character varying(20)` | NOT NULL | — |
| `from_date` | `date` | NOT NULL | — |
| `end_date` | `date` | NOT NULL | — |
| `amount` | `numeric(6,2)` | NOT NULL | — |
| `notes` | `text` | null | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `leave_entitlements_pkey` — `PRIMARY KEY (id)`
- **CHECK** `chk_leave_entitlements_period` — `CHECK ((end_date >= from_date))`

## Foreign keys

- `fk_leave_entitlements_employee_username` — `FOREIGN KEY (employee_username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`

## Indexes

- `ix_leave_entitlements_employee_type_window` — `CREATE INDEX ix_leave_entitlements_employee_type_window ON public.leave_entitlements USING btree (employee_username, leave_type, from_date, end_date)`
