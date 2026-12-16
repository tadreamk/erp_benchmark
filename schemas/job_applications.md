# `job_applications`

**10 rows** in the research dataset · seeded by [`007_recruitment.sql`](../sql/007_recruitment.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `gen_random_uuid()` |
| `job_post_id` | `uuid` | NOT NULL | — |
| `username` | `character varying(100)` | NOT NULL | — |
| `family_name` | `character varying(255)` | null | — |
| `given_name` | `character varying(255)` | null | — |
| `email` | `character varying(255)` | NOT NULL | — |
| `phone` | `character varying(50)` | NOT NULL | — |
| `linkedin_url` | `character varying(500)` | null | — |
| `portfolio_url` | `character varying(500)` | null | — |
| `resume_url` | `character varying(500)` | NOT NULL | — |
| `cover_letter` | `text` | NOT NULL | — |
| `additional_info` | `text` | null | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `now()` |

## Constraints

- **PRIMARY KEY** `job_applications_pkey` — `PRIMARY KEY (id)`

## Foreign keys

- `job_applications_job_post_id_fkey` — `FOREIGN KEY (job_post_id) REFERENCES job_posts(id) ON DELETE RESTRICT`

## Indexes

- `ix_job_applications_email` — `CREATE INDEX ix_job_applications_email ON public.job_applications USING btree (email)`
- `ix_job_applications_job_post_id` — `CREATE INDEX ix_job_applications_job_post_id ON public.job_applications USING btree (job_post_id)`
- `ix_job_applications_username` — `CREATE INDEX ix_job_applications_username ON public.job_applications USING btree (username)`
