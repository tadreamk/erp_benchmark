# `comments`

**8 rows** in the research dataset · seeded by [`012_comments_notifications.sql`](../sql/012_comments_notifications.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `entity_type` | `character varying(50)` | NOT NULL | — |
| `entity_id` | `uuid` | NOT NULL | — |
| `content` | `text` | NOT NULL | — |
| `author_username` | `character varying(100)` | NOT NULL | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_by` | `character varying(100)` | null | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |
| `file_urls` | `jsonb` | NOT NULL | `'[]'::jsonb` |

## Constraints

- **PRIMARY KEY** `comments_pkey` — `PRIMARY KEY (id)`

## Referenced by

- `comment_mentions` — `FOREIGN KEY (comment_id) REFERENCES comments(id) ON DELETE CASCADE`

## Indexes

- `ix_comments_author` — `CREATE INDEX ix_comments_author ON public.comments USING btree (author_username)`
- `ix_comments_created_at` — `CREATE INDEX ix_comments_created_at ON public.comments USING btree (created_at)`
- `ix_comments_entity` — `CREATE INDEX ix_comments_entity ON public.comments USING btree (entity_type, entity_id, is_active, created_at)`
- `ix_comments_is_active` — `CREATE INDEX ix_comments_is_active ON public.comments USING btree (is_active)`
