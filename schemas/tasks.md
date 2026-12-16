# `tasks`

**16 rows** in the research dataset · seeded by [`004_tasks.sql`](../sql/004_tasks.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `gen_random_uuid()` |
| `title` | `character varying(500)` | NOT NULL | — |
| `slug` | `character varying(600)` | NOT NULL | — |
| `description` | `text` | null | — |
| `priority` | `task_priority` | NOT NULL | `'medium'::task_priority` |
| `status` | `task_status` | NOT NULL | `'not_started'::task_status` |
| `active_bot_comment` | `boolean` | NOT NULL | `false` |
| `project_id` | `uuid` | null | — |
| `start_date` | `date` | NOT NULL | `CURRENT_DATE` |
| `end_date` | `date` | null | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `now()` |
| `modified_at` | `timestamp with time zone` | NOT NULL | `now()` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_by` | `character varying(100)` | NOT NULL | — |

## Constraints

- **PRIMARY KEY** `tasks_pkey` — `PRIMARY KEY (id)`
- **UNIQUE** `tasks_slug_key` — `UNIQUE (slug)`
- **CHECK** `chk_task_date_range` — `CHECK (((end_date IS NULL) OR (end_date >= start_date)))`

## Foreign keys

- `tasks_project_id_fkey` — `FOREIGN KEY (project_id) REFERENCES task_projects(id)`

## Referenced by

- `task_team_members` — `FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE`

## Indexes

- `idx_tasks_created_at` — `CREATE INDEX idx_tasks_created_at ON public.tasks USING btree (created_at)`
- `idx_tasks_date_range` — `CREATE INDEX idx_tasks_date_range ON public.tasks USING btree (start_date, end_date)`
- `idx_tasks_end_date` — `CREATE INDEX idx_tasks_end_date ON public.tasks USING btree (end_date)`
- `idx_tasks_modified_at` — `CREATE INDEX idx_tasks_modified_at ON public.tasks USING btree (modified_at)`
- `idx_tasks_project_id` — `CREATE INDEX idx_tasks_project_id ON public.tasks USING btree (project_id)`
- `idx_tasks_slug` — `CREATE INDEX idx_tasks_slug ON public.tasks USING btree (slug)`
- `idx_tasks_start_date` — `CREATE INDEX idx_tasks_start_date ON public.tasks USING btree (start_date)`
- `idx_tasks_status` — `CREATE INDEX idx_tasks_status ON public.tasks USING btree (status)`
