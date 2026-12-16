# `templates`

**4 rows** in the research dataset · seeded by [`002_reference_data.sql`](../sql/002_reference_data.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `title` | `character varying(200)` | NOT NULL | — |
| `description` | `text` | null | — |
| `category` | `character varying(50)` | NOT NULL | — |
| `fields` | `jsonb` | NOT NULL | `'[]'::jsonb` |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `updated_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `pdf_url` | `character varying(500)` | null | — |

## Constraints

- **PRIMARY KEY** `templates_pkey` — `PRIMARY KEY (id)`
- **CHECK** `templates_category_check` — `CHECK (((category)::text = ANY ((ARRAY['onboarding'::character varying, 'contract'::character varying, 'finance'::character varying])::text[])))`

## Referenced by

- `payslip_workflow` — `FOREIGN KEY (template_id) REFERENCES templates(id) ON DELETE RESTRICT`

## Indexes

- `idx_templates_category` — `CREATE INDEX idx_templates_category ON public.templates USING btree (category)`
- `idx_templates_is_active` — `CREATE INDEX idx_templates_is_active ON public.templates USING btree (is_active) WHERE (is_active = true)`
- `uq_templates_title_category_active` — `CREATE UNIQUE INDEX uq_templates_title_category_active ON public.templates USING btree (title, category) WHERE (is_active = true)`
