# `onboarding_workflows`

**7 rows** in the research dataset · seeded by [`008_onboarding.sql`](../sql/008_onboarding.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `gen_random_uuid()` |
| `talent_email` | `character varying(255)` | NOT NULL | — |
| `talent_username` | `character varying(255)` | NOT NULL | — |
| `hr_username` | `character varying(255)` | NOT NULL | — |
| `ceo_username` | `character varying(255)` | NOT NULL | — |
| `status` | `onboarding_status` | NOT NULL | `'template_selection'::onboarding_status` |
| `talent_submitted_at` | `timestamp with time zone` | null | — |
| `sent_to_ceo_at` | `timestamp with time zone` | null | — |
| `cancel_reason` | `text` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `now()` |
| `updated_at` | `timestamp with time zone` | NOT NULL | `now()` |

## Constraints

- **PRIMARY KEY** `onboarding_workflows_pkey` — `PRIMARY KEY (id)`

## Indexes

- `idx_onboarding_workflows_created_at` — `CREATE INDEX idx_onboarding_workflows_created_at ON public.onboarding_workflows USING btree (created_at)`
- `idx_onboarding_workflows_hr_username` — `CREATE INDEX idx_onboarding_workflows_hr_username ON public.onboarding_workflows USING btree (hr_username)`
- `idx_onboarding_workflows_status` — `CREATE INDEX idx_onboarding_workflows_status ON public.onboarding_workflows USING btree (status, is_active)`
- `idx_onboarding_workflows_talent_email` — `CREATE INDEX idx_onboarding_workflows_talent_email ON public.onboarding_workflows USING btree (talent_email)`
- `idx_onboarding_workflows_talent_username` — `CREATE INDEX idx_onboarding_workflows_talent_username ON public.onboarding_workflows USING btree (talent_username)`
