# `reimbursement_requests`

**8 rows** in the research dataset · seeded by [`006_finance_workflows.sql`](../sql/006_finance_workflows.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `gen_random_uuid()` |
| `employee_username` | `character varying(100)` | NOT NULL | — |
| `manager_username` | `character varying(100)` | NOT NULL | — |
| `approver_username` | `character varying(100)` | null | — |
| `ceo_username` | `character varying(100)` | null | — |
| `title` | `character varying(80)` | NOT NULL | — |
| `reason` | `text` | NOT NULL | — |
| `estimated_amount` | `numeric(12,2)` | NOT NULL | — |
| `total_value` | `numeric(12,2)` | null | — |
| `expense_category_id` | `uuid` | null | — |
| `status` | `reimbursement_status` | NOT NULL | `'pending_pre_approval'::reimbursement_status` |
| `file_urls` | `jsonb` | NOT NULL | `'[]'::jsonb` |
| `employee_note` | `text` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `now()` |
| `updated_at` | `timestamp with time zone` | NOT NULL | `now()` |
| `funding_allocation` | `jsonb` | NOT NULL | `'[]'::jsonb` |
| `linked_expense_id` | `uuid` | null | — |

## Constraints

- **PRIMARY KEY** `reimbursement_requests_pkey` — `PRIMARY KEY (id)`
- **CHECK** `reimbursement_requests_amount_chk` — `CHECK ((estimated_amount > (0)::numeric))`

## Foreign keys

- `reimbursement_requests_expense_category_id_fkey` — `FOREIGN KEY (expense_category_id) REFERENCES expense_categories(id) ON DELETE RESTRICT`
- `reimbursement_requests_linked_expense_id_fkey` — `FOREIGN KEY (linked_expense_id) REFERENCES expenses(id) ON DELETE SET NULL`

## Indexes

- `idx_reimbursement_requests_category` — `CREATE INDEX idx_reimbursement_requests_category ON public.reimbursement_requests USING btree (expense_category_id)`
- `idx_reimbursement_requests_employee` — `CREATE INDEX idx_reimbursement_requests_employee ON public.reimbursement_requests USING btree (employee_username, is_active)`
- `idx_reimbursement_requests_linked_expense` — `CREATE INDEX idx_reimbursement_requests_linked_expense ON public.reimbursement_requests USING btree (linked_expense_id) WHERE (linked_expense_id IS NOT NULL)`
- `idx_reimbursement_requests_manager_pending` — `CREATE INDEX idx_reimbursement_requests_manager_pending ON public.reimbursement_requests USING btree (manager_username, status, is_active) WHERE ((status = 'pending_pre_approval'::reimbursement_status) AND is_active)`
- `idx_reimbursement_requests_status` — `CREATE INDEX idx_reimbursement_requests_status ON public.reimbursement_requests USING btree (status, is_active)`
