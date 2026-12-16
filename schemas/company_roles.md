# `company_roles`

**5 rows** in the research dataset · seeded by [`001_personas.sql`](../sql/001_personas.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `username` | `character varying(100)` | NOT NULL | — |
| `role_title` | `character varying(50)` | NOT NULL | — |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `company_roles_pkey` — `PRIMARY KEY (id)`
- **CHECK** `company_roles_role_title_check` — `CHECK (((role_title)::text = ANY ((ARRAY['ceo'::character varying, 'head_of_hr'::character varying, 'head_of_recruitment'::character varying, 'head_of_it'::character varying, 'head_of_finance'::character varying])::text[])))`

## Foreign keys

- `company_roles_username_fkey` — `FOREIGN KEY (username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`

## Indexes

- `ix_company_roles_role_active` — `CREATE INDEX ix_company_roles_role_active ON public.company_roles USING btree (role_title, is_active)`
- `ix_company_roles_username` — `CREATE INDEX ix_company_roles_username ON public.company_roles USING btree (username)`
- `uq_company_roles_active_role` — `CREATE UNIQUE INDEX uq_company_roles_active_role ON public.company_roles USING btree (role_title) WHERE (is_active = true)`
- `uq_company_roles_username_role_active` — `CREATE UNIQUE INDEX uq_company_roles_username_role_active ON public.company_roles USING btree (username, role_title) WHERE (is_active = true)`
