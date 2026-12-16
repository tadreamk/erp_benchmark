# `funding_sources`

**5 rows** in the research dataset · seeded by [`002_reference_data.sql`](../sql/002_reference_data.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `source_name` | `character varying(255)` | NOT NULL | — |
| `funding_type` | `character varying(20)` | NOT NULL | — |
| `provider` | `character varying(255)` | NOT NULL | — |
| `reference_no` | `character varying(100)` | null | — |
| `description` | `text` | null | — |
| `total_approved` | `numeric(15,2)` | NOT NULL | — |
| `start_date` | `date` | NOT NULL | — |
| `end_date` | `date` | null | — |
| `status` | `character varying(20)` | NOT NULL | `'active'::character varying` |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `funding_sources_pkey` — `PRIMARY KEY (id)`
- **UNIQUE** `funding_sources_source_name_key` — `UNIQUE (source_name)`
- **CHECK** `chk_funding_sources_period` — `CHECK (((end_date IS NULL) OR (end_date >= start_date)))`
- **CHECK** `funding_sources_funding_type_check` — `CHECK (((funding_type)::text = ANY ((ARRAY['government'::character varying, 'corporate'::character varying, 'internal'::character varying, 'donation'::character varying, 'investment'::character varying])::text[])))`
- **CHECK** `funding_sources_status_check` — `CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'active'::character varying, 'completed'::character varying])::text[])))`
- **CHECK** `funding_sources_total_approved_check` — `CHECK ((total_approved >= (0)::numeric))`

## Indexes

- `ix_funding_sources_funding_type` — `CREATE INDEX ix_funding_sources_funding_type ON public.funding_sources USING btree (funding_type)`
- `ix_funding_sources_status_is_active` — `CREATE INDEX ix_funding_sources_status_is_active ON public.funding_sources USING btree (status, is_active)`
