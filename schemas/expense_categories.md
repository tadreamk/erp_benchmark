# `expense_categories`

**6 rows** in the research dataset · seeded by [`002_reference_data.sql`](../sql/002_reference_data.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `title` | `character varying(255)` | NOT NULL | — |
| `description` | `text` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `expense_categories_pkey` — `PRIMARY KEY (id)`
- **UNIQUE** `expense_categories_title_key` — `UNIQUE (title)`

## Referenced by

- `expenses` — `FOREIGN KEY (expense_category_id) REFERENCES expense_categories(id) ON DELETE RESTRICT`
- `reimbursement_requests` — `FOREIGN KEY (expense_category_id) REFERENCES expense_categories(id) ON DELETE RESTRICT`

## Indexes

- `idx_expense_categories_is_active` — `CREATE INDEX idx_expense_categories_is_active ON public.expense_categories USING btree (is_active) WHERE (is_active = true)`
