# `task_team_members`

**29 rows** in the research dataset · seeded by [`004_tasks.sql`](../sql/004_tasks.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `gen_random_uuid()` |
| `task_id` | `uuid` | NOT NULL | — |
| `task_member_username` | `character varying(100)` | NOT NULL | — |
| `task_role` | `task_role` | NOT NULL | `'member'::task_role` |
| `added_at` | `timestamp with time zone` | NOT NULL | `now()` |
| `added_by` | `character varying(100)` | NOT NULL | — |

## Constraints

- **PRIMARY KEY** `task_team_members_pkey` — `PRIMARY KEY (id)`

## Foreign keys

- `task_team_members_task_id_fkey` — `FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE`

## Indexes

- `idx_task_team_members_member` — `CREATE INDEX idx_task_team_members_member ON public.task_team_members USING btree (task_member_username)`
- `idx_task_team_members_task_id` — `CREATE INDEX idx_task_team_members_task_id ON public.task_team_members USING btree (task_id)`
