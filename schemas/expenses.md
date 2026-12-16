# `expenses`

**6 rows** in the research dataset · seeded by [`006_finance_workflows.sql`](../sql/006_finance_workflows.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `title` | `character varying(255)` | NOT NULL | — |
| `expense_category_id` | `uuid` | NOT NULL | — |
| `total_value` | `numeric(15,2)` | NOT NULL | — |
| `note` | `text` | null | — |
| `file_urls` | `jsonb` | NOT NULL | `'[]'::jsonb` |
| `funding_allocation` | `jsonb` | NOT NULL | `'[]'::jsonb` |
| `status` | `character varying(20)` | NOT NULL | `'pending'::character varying` |
| `approved_at` | `timestamp with time zone` | null | — |
| `approved_by` | `character varying(100)` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `expenses_pkey` — `PRIMARY KEY (id)`
- **CHECK** `expenses_status_check` — `CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'ceo_approval'::character varying, 'finished'::character varying])::text[])))`

## Foreign keys

- `expenses_expense_category_id_fkey` — `FOREIGN KEY (expense_category_id) REFERENCES expense_categories(id) ON DELETE RESTRICT`

## Referenced by

- `payslip_workflow` — `FOREIGN KEY (linked_expense_id) REFERENCES expenses(id) ON DELETE SET NULL`
- `reimbursement_requests` — `FOREIGN KEY (linked_expense_id) REFERENCES expenses(id) ON DELETE SET NULL`

## Indexes

- `idx_expenses_category` — `CREATE INDEX idx_expenses_category ON public.expenses USING btree (expense_category_id)`
- `idx_expenses_created_at` — `CREATE INDEX idx_expenses_created_at ON public.expenses USING btree (created_at DESC)`
- `idx_expenses_created_by_status` — `CREATE INDEX idx_expenses_created_by_status ON public.expenses USING btree (created_by, status) WHERE (is_active = true)`
- `idx_expenses_status_active` — `CREATE INDEX idx_expenses_status_active ON public.expenses USING btree (status) WHERE (is_active = true)`
