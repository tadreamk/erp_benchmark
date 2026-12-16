# `task_projects`

**5 rows** in the research dataset · seeded by [`002_reference_data.sql`](../sql/002_reference_data.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `title` | `character varying(255)` | NOT NULL | — |
| `description` | `text` | null | — |
| `color` | `character varying(20)` | NOT NULL | `'indigo'::character varying` |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `task_projects_pkey` — `PRIMARY KEY (id)`
- **CHECK** `task_projects_color_check` — `CHECK (((color)::text = ANY ((ARRAY['indigo'::character varying, 'purple'::character varying, 'pink'::character varying, 'red'::character varying, 'orange'::character varying, 'yellow'::character varying, 'green'::character varying, 'teal'::character varying, 'sky_blue'::character varying, 'gray'::character varying])::text[])))`

## Referenced by

- `tasks` — `FOREIGN KEY (project_id) REFERENCES task_projects(id)`

## Indexes

- `idx_task_projects_created_at` — `CREATE INDEX idx_task_projects_created_at ON public.task_projects USING btree (created_at DESC)`
- `idx_task_projects_is_active` — `CREATE INDEX idx_task_projects_is_active ON public.task_projects USING btree (is_active) WHERE (is_active = true)`
