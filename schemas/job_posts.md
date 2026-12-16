# `job_posts`

**6 rows** in the research dataset · seeded by [`007_recruitment.sql`](../sql/007_recruitment.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `title` | `character varying(200)` | NOT NULL | — |
| `department` | `character varying(100)` | NOT NULL | — |
| `job_type` | `character varying(20)` | NOT NULL | — |
| `location` | `character varying(200)` | null | — |
| `experience_years` | `integer` | null | — |
| `application_deadline` | `date` | null | — |
| `content_by_lang` | `jsonb` | NOT NULL | `'{}'::jsonb` |
| `status` | `character varying(20)` | NOT NULL | `'draft'::character varying` |
| `published_at` | `timestamp with time zone` | null | — |
| `closed_at` | `timestamp with time zone` | null | — |
| `is_active` | `boolean` | NOT NULL | `true` |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `job_posts_pkey` — `PRIMARY KEY (id)`
- **CHECK** `job_posts_experience_years_check` — `CHECK (((experience_years IS NULL) OR (experience_years >= 0)))`
- **CHECK** `job_posts_job_type_check` — `CHECK (((job_type)::text = ANY ((ARRAY['full_time'::character varying, 'part_time'::character varying, 'contractor'::character varying, 'intern'::character varying])::text[])))`
- **CHECK** `job_posts_status_check` — `CHECK (((status)::text = ANY ((ARRAY['draft'::character varying, 'published'::character varying, 'closed'::character varying])::text[])))`

## Referenced by

- `job_application_workflows` — `FOREIGN KEY (accepted_job_post_id) REFERENCES job_posts(id) ON DELETE SET NULL`
- `job_applications` — `FOREIGN KEY (job_post_id) REFERENCES job_posts(id) ON DELETE RESTRICT`

## Indexes

- `ix_job_posts_department` — `CREATE INDEX ix_job_posts_department ON public.job_posts USING btree (department)`
- `ix_job_posts_job_type` — `CREATE INDEX ix_job_posts_job_type ON public.job_posts USING btree (job_type)`
- `ix_job_posts_status_is_active` — `CREATE INDEX ix_job_posts_status_is_active ON public.job_posts USING btree (status, is_active)`
