# `leave_requests`

**9 rows** in the research dataset · seeded by [`005_leave.sql`](../sql/005_leave.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `employee_username` | `character varying(100)` | NOT NULL | — |
| `manager_username` | `character varying(100)` | NOT NULL | — |
| `leave_type` | `character varying(20)` | NOT NULL | — |
| `leave_periods` | `jsonb` | NOT NULL | — |
| `swap_work_periods` | `jsonb` | null | — |
| `swap_pair_id` | `uuid` | null | — |
| `supporting_document_urls` | `jsonb` | NOT NULL | `'[]'::jsonb` |
| `remarks` | `text` | null | — |
| `status` | `character varying(20)` | NOT NULL | `'pending'::character varying` |
| `reviewed_by` | `character varying(100)` | null | — |
| `reviewed_at` | `timestamp with time zone` | null | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `leave_requests_pkey` — `PRIMARY KEY (id)`
- **CHECK** `chk_leave_requests_status` — `CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'approved'::character varying, 'rejected'::character varying])::text[])))`

## Foreign keys

- `fk_leave_requests_employee_username` — `FOREIGN KEY (employee_username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`
- `fk_leave_requests_manager_username` — `FOREIGN KEY (manager_username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`

## Indexes

- `ix_leave_requests_employee_status` — `CREATE INDEX ix_leave_requests_employee_status ON public.leave_requests USING btree (employee_username, status)`
- `ix_leave_requests_manager_status` — `CREATE INDEX ix_leave_requests_manager_status ON public.leave_requests USING btree (manager_username, status)`
- `ix_leave_requests_status_created_at` — `CREATE INDEX ix_leave_requests_status_created_at ON public.leave_requests USING btree (status, created_at DESC)`
- `ix_leave_requests_swap_pair` — `CREATE INDEX ix_leave_requests_swap_pair ON public.leave_requests USING btree (swap_pair_id) WHERE (swap_pair_id IS NOT NULL)`
