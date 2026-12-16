# `timesheet_workflows`

**6 rows** in the research dataset · seeded by [`006_finance_workflows.sql`](../sql/006_finance_workflows.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `gen_random_uuid()` |
| `employee_username` | `character varying(100)` | NOT NULL | — |
| `created_by_username` | `character varying(100)` | NOT NULL | — |
| `period_start_date` | `date` | NOT NULL | — |
| `period_end_date` | `date` | NOT NULL | — |
| `period_month` | `character varying(7)` | NOT NULL | — |
| `submission_deadline` | `date` | null | — |
| `hourly_rate` | `numeric(12,2)` | NOT NULL | — |
| `status` | `timesheet_status` | NOT NULL | `'pending_entry'::timesheet_status` |
| `entries` | `jsonb` | NOT NULL | `'[]'::jsonb` |
| `weekly_summaries` | `jsonb` | NOT NULL | `'[]'::jsonb` |
| `total_hours` | `numeric(8,2)` | NOT NULL | `0` |
| `approved_by_username` | `character varying(100)` | null | — |
| `approved_at` | `timestamp with time zone` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `now()` |
| `updated_at` | `timestamp with time zone` | NOT NULL | `now()` |

## Constraints

- **PRIMARY KEY** `timesheet_workflows_pkey` — `PRIMARY KEY (id)`
- **CHECK** `timesheet_workflows_hourly_rate_chk` — `CHECK ((hourly_rate > (0)::numeric))`
- **CHECK** `timesheet_workflows_period_chk` — `CHECK ((period_end_date >= period_start_date))`

## Referenced by

- `payslip_workflow` — `FOREIGN KEY (timesheet_workflow_id) REFERENCES timesheet_workflows(id) ON DELETE SET NULL`

## Indexes

- `idx_timesheet_workflows_employee_start_active` — `CREATE UNIQUE INDEX idx_timesheet_workflows_employee_start_active ON public.timesheet_workflows USING btree (employee_username, period_start_date) WHERE (is_active = true)`
- `idx_timesheet_workflows_employee_status` — `CREATE INDEX idx_timesheet_workflows_employee_status ON public.timesheet_workflows USING btree (employee_username, status) WHERE (is_active = true)`
- `idx_timesheet_workflows_period_month` — `CREATE INDEX idx_timesheet_workflows_period_month ON public.timesheet_workflows USING btree (period_month) WHERE (is_active = true)`
- `idx_timesheet_workflows_status_created` — `CREATE INDEX idx_timesheet_workflows_status_created ON public.timesheet_workflows USING btree (status, created_at DESC) WHERE (is_active = true)`
