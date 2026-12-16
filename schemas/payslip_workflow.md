# `payslip_workflow`

**6 rows** in the research dataset · seeded by [`006_finance_workflows.sql`](../sql/006_finance_workflows.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `employee_username` | `character varying(100)` | NOT NULL | — |
| `template_id` | `uuid` | NOT NULL | — |
| `payroll_month` | `character varying(7)` | NOT NULL | — |
| `status` | `character varying(20)` | NOT NULL | `'pending_payment'::character varying` |
| `field_values` | `jsonb` | NOT NULL | `'{}'::jsonb` |
| `linked_expense_id` | `uuid` | null | — |
| `signature_base64` | `text` | null | — |
| `signed_at` | `timestamp with time zone` | null | — |
| `onedrive_url_employee` | `text` | null | — |
| `onedrive_url_admin` | `text` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |
| `timesheet_workflow_id` | `uuid` | null | — |

## Constraints

- **PRIMARY KEY** `payslip_workflow_pkey` — `PRIMARY KEY (id)`
- **CHECK** `payslip_workflow_payroll_month_check` — `CHECK (((payroll_month)::text ~ '^[0-9]{4}-(0[1-9]|1[0-2])$'::text))`
- **CHECK** `payslip_workflow_status_check` — `CHECK (((status)::text = ANY ((ARRAY['pending_payment'::character varying, 'ceo_approval'::character varying, 'employee_signature'::character varying, 'completed'::character varying])::text[])))`

## Foreign keys

- `payslip_workflow_employee_username_fkey` — `FOREIGN KEY (employee_username) REFERENCES employees(username) ON DELETE RESTRICT`
- `payslip_workflow_linked_expense_id_fkey` — `FOREIGN KEY (linked_expense_id) REFERENCES expenses(id) ON DELETE SET NULL`
- `payslip_workflow_template_id_fkey` — `FOREIGN KEY (template_id) REFERENCES templates(id) ON DELETE RESTRICT`
- `payslip_workflow_timesheet_workflow_id_fkey` — `FOREIGN KEY (timesheet_workflow_id) REFERENCES timesheet_workflows(id) ON DELETE SET NULL`

## Indexes

- `idx_payslip_workflow_created_at` — `CREATE INDEX idx_payslip_workflow_created_at ON public.payslip_workflow USING btree (created_at DESC)`
- `idx_payslip_workflow_created_by_status` — `CREATE INDEX idx_payslip_workflow_created_by_status ON public.payslip_workflow USING btree (created_by, status) WHERE (is_active = true)`
- `idx_payslip_workflow_employee_month_desc` — `CREATE INDEX idx_payslip_workflow_employee_month_desc ON public.payslip_workflow USING btree (employee_username, payroll_month DESC)`
- `idx_payslip_workflow_linked_expense` — `CREATE INDEX idx_payslip_workflow_linked_expense ON public.payslip_workflow USING btree (linked_expense_id)`
- `idx_payslip_workflow_status_active` — `CREATE INDEX idx_payslip_workflow_status_active ON public.payslip_workflow USING btree (status) WHERE (is_active = true)`
- `idx_payslip_workflow_timesheet_id` — `CREATE INDEX idx_payslip_workflow_timesheet_id ON public.payslip_workflow USING btree (timesheet_workflow_id) WHERE (timesheet_workflow_id IS NOT NULL)`
- `uq_payslip_workflow_active_month` — `CREATE UNIQUE INDEX uq_payslip_workflow_active_month ON public.payslip_workflow USING btree (employee_username, payroll_month) WHERE (is_active = true)`
