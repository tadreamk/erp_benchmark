# `customers`

**8 rows** in the research dataset · seeded by [`009_customers_and_equipment.sql`](../sql/009_customers_and_equipment.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `title` | `character varying(20)` | null | — |
| `first_name` | `character varying(100)` | NOT NULL | — |
| `last_name` | `character varying(100)` | NOT NULL | — |
| `position` | `character varying(100)` | null | — |
| `company_name` | `character varying(255)` | null | — |
| `email` | `character varying(255)` | null | — |
| `phone` | `character varying(50)` | null | — |
| `address` | `text` | null | — |
| `country` | `character varying(100)` | null | — |
| `website` | `character varying(255)` | null | — |
| `linkedin` | `character varying(255)` | null | — |
| `industry` | `character varying(100)` | null | — |
| `source` | `character varying(100)` | null | — |
| `note` | `text` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `customers_pkey` — `PRIMARY KEY (id)`

## Indexes

- `ix_customers_company_active` — `CREATE INDEX ix_customers_company_active ON public.customers USING btree (company_name) WHERE is_active`
- `ix_customers_created_at_active` — `CREATE INDEX ix_customers_created_at_active ON public.customers USING btree (created_at DESC) WHERE is_active`
- `ix_customers_industry_active` — `CREATE INDEX ix_customers_industry_active ON public.customers USING btree (industry) WHERE is_active`
- `ix_customers_name_active` — `CREATE INDEX ix_customers_name_active ON public.customers USING btree (first_name, last_name) WHERE is_active`
- `ix_customers_source_active` — `CREATE INDEX ix_customers_source_active ON public.customers USING btree (source) WHERE is_active`
