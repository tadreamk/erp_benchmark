# `employee_personal_particular`

**8 rows** in the research dataset · seeded by [`003_employee_satellites.sql`](../sql/003_employee_satellites.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `username` | `character varying(100)` | NOT NULL | — |
| `family_name_english` | `character varying(100)` | null | — |
| `first_name_english` | `character varying(100)` | null | — |
| `full_name_chinese` | `character varying(200)` | null | — |
| `hkid` | `character varying(20)` | null | — |
| `date_of_birth` | `date` | null | — |
| `gender` | `character varying(20)` | null | — |
| `mobile_phone` | `character varying(50)` | null | — |
| `personal_email` | `character varying(200)` | null | — |
| `residential_address` | `text` | null | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `employee_personal_particular_pkey` — `PRIMARY KEY (id)`
- **UNIQUE** `employee_personal_particular_username_key` — `UNIQUE (username)`

## Foreign keys

- `fk_pp_username` — `FOREIGN KEY (username) REFERENCES employees(username) ON UPDATE CASCADE ON DELETE CASCADE`

## Indexes

- `ix_pp_family_first` — `CREATE INDEX ix_pp_family_first ON public.employee_personal_particular USING btree (family_name_english, first_name_english)`
- `ix_pp_full_name_chinese` — `CREATE INDEX ix_pp_full_name_chinese ON public.employee_personal_particular USING btree (full_name_chinese)`
- `ix_pp_username` — `CREATE INDEX ix_pp_username ON public.employee_personal_particular USING btree (username)`
