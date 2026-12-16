# `notification_recipients`

**31 rows** in the research dataset · seeded by [`012_comments_notifications.sql`](../sql/012_comments_notifications.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `notification_id` | `uuid` | NOT NULL | — |
| `username` | `character varying(100)` | NOT NULL | — |
| `is_read` | `boolean` | NOT NULL | `false` |
| `read_at` | `timestamp with time zone` | null | — |
| `is_dismissed` | `boolean` | NOT NULL | `false` |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |

## Constraints

- **PRIMARY KEY** `notification_recipients_pkey` — `PRIMARY KEY (id)`
- **UNIQUE** `uq_notification_recipient` — `UNIQUE (notification_id, username)`

## Foreign keys

- `notification_recipients_notification_id_fkey` — `FOREIGN KEY (notification_id) REFERENCES notifications(id) ON DELETE CASCADE`

## Indexes

- `ix_notification_recipients_notification_id` — `CREATE INDEX ix_notification_recipients_notification_id ON public.notification_recipients USING btree (notification_id)`
- `ix_notification_recipients_unread` — `CREATE INDEX ix_notification_recipients_unread ON public.notification_recipients USING btree (username, is_read, is_dismissed)`
- `ix_notification_recipients_username` — `CREATE INDEX ix_notification_recipients_username ON public.notification_recipients USING btree (username)`
