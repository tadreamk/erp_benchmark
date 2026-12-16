# `job_application_workflows`

**10 rows** in the research dataset · seeded by [`007_recruitment.sql`](../sql/007_recruitment.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `gen_random_uuid()` |
| `job_application_ids` | `jsonb` | NOT NULL | `'[]'::jsonb` |
| `username` | `character varying(100)` | NOT NULL | — |
| `status` | `character varying(50)` | NOT NULL | `'submitted'::character varying` |
| `exercise_github_url` | `character varying(500)` | null | — |
| `exercise_report_url` | `character varying(500)` | null | — |
| `exercise_score` | `integer` | null | — |
| `exercise_scored_by` | `character varying(100)` | null | — |
| `exercise_scored_at` | `timestamp with time zone` | null | — |
| `interview_slots_proposed` | `jsonb` | null | — |
| `interview_slot_final` | `character varying(50)` | null | — |
| `interview_url` | `character varying(500)` | null | — |
| `interview_score` | `integer` | null | — |
| `interview_scored_by` | `character varying(100)` | null | — |
| `interview_scored_at` | `timestamp with time zone` | null | — |
| `interviewers` | `jsonb` | null | — |
| `accepted_job_post_id` | `uuid` | null | — |
| `bookmark` | `boolean` | NOT NULL | `false` |
| `final_decision_by` | `character varying(100)` | null | — |
| `final_decision_at` | `timestamp with time zone` | null | — |
| `rejection_reason` | `text` | null | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `now()` |
| `updated_at` | `timestamp with time zone` | NOT NULL | `now()` |

## Constraints

- **PRIMARY KEY** `job_application_workflows_pkey` — `PRIMARY KEY (id)`

## Foreign keys

- `job_application_workflows_accepted_job_post_id_fkey` — `FOREIGN KEY (accepted_job_post_id) REFERENCES job_posts(id) ON DELETE SET NULL`

## Indexes

- `ix_job_application_workflows_accepted_job_post_id` — `CREATE INDEX ix_job_application_workflows_accepted_job_post_id ON public.job_application_workflows USING btree (accepted_job_post_id) WHERE (accepted_job_post_id IS NOT NULL)`
- `ix_job_application_workflows_status` — `CREATE INDEX ix_job_application_workflows_status ON public.job_application_workflows USING btree (status)`
- `ix_job_application_workflows_username` — `CREATE INDEX ix_job_application_workflows_username ON public.job_application_workflows USING btree (username)`
