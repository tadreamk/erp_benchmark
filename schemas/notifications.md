# `notifications`

**30 rows** in the research dataset · seeded by [`012_comments_notifications.sql`](../sql/012_comments_notifications.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `notification_type` | `character varying(50)` | NOT NULL | — |
| `entity_type` | `character varying(50)` | NOT NULL | — |
| `entity_id` | `uuid` | NOT NULL | — |
| `title` | `character varying(255)` | NOT NULL | — |
| `message` | `text` | null | — |
| `extra_data` | `jsonb` | NOT NULL | `'{}'::jsonb` |
| `created_by` | `character varying(100)` | null | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |

## Constraints

- **PRIMARY KEY** `notifications_pkey` — `PRIMARY KEY (id)`

## Referenced by

- `notification_recipients` — `FOREIGN KEY (notification_id) REFERENCES notifications(id) ON DELETE CASCADE`

## Indexes

- `ix_notifications_created_at` — `CREATE INDEX ix_notifications_created_at ON public.notifications USING btree (created_at)`
- `ix_notifications_entity` — `CREATE INDEX ix_notifications_entity ON public.notifications USING btree (entity_type, entity_id)`
- `ix_notifications_notification_type` — `CREATE INDEX ix_notifications_notification_type ON public.notifications USING btree (notification_type)`
