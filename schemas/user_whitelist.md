# `user_whitelist`

**45 rows** in the research dataset · seeded by [`001_personas.sql`](../sql/001_personas.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `erp_endpoint` | `character varying(50)` | NOT NULL | — |
| `username` | `character varying(100)` | NOT NULL | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_by` | `character varying(100)` | null | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |

## Constraints

- **PRIMARY KEY** `user_whitelist_pkey` — `PRIMARY KEY (id)`

## Indexes

- `ix_user_whitelist_erp_endpoint` — `CREATE INDEX ix_user_whitelist_erp_endpoint ON public.user_whitelist USING btree (erp_endpoint)`
- `ix_user_whitelist_is_active` — `CREATE INDEX ix_user_whitelist_is_active ON public.user_whitelist USING btree (is_active)`
- `ix_user_whitelist_username` — `CREATE INDEX ix_user_whitelist_username ON public.user_whitelist USING btree (username)`
