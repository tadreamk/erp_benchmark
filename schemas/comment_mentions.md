# `comment_mentions`

**4 rows** in the research dataset · seeded by [`012_comments_notifications.sql`](../sql/012_comments_notifications.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `comment_id` | `uuid` | NOT NULL | — |
| `mentioned_username` | `character varying(100)` | NOT NULL | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |

## Constraints

- **PRIMARY KEY** `comment_mentions_pkey` — `PRIMARY KEY (id)`
- **UNIQUE** `uq_comment_mention` — `UNIQUE (comment_id, mentioned_username)`

## Foreign keys

- `comment_mentions_comment_id_fkey` — `FOREIGN KEY (comment_id) REFERENCES comments(id) ON DELETE CASCADE`

## Indexes

- `ix_comment_mentions_comment_id` — `CREATE INDEX ix_comment_mentions_comment_id ON public.comment_mentions USING btree (comment_id)`
- `ix_comment_mentions_username` — `CREATE INDEX ix_comment_mentions_username ON public.comment_mentions USING btree (mentioned_username)`
