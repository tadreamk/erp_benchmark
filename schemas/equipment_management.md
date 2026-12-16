# `equipment_management`

**10 rows** in the research dataset · seeded by [`009_customers_and_equipment.sql`](../sql/009_customers_and_equipment.sql)

## Columns

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | `uuid` | NOT NULL | `uuid_generate_v4()` |
| `category` | `character varying(20)` | NOT NULL | — |
| `description` | `text` | NOT NULL | — |
| `serial_number` | `character varying(255)` | null | — |
| `purchase_date` | `date` | null | — |
| `warranty_expiry` | `date` | null | — |
| `purchase_price` | `numeric(12,2)` | null | — |
| `status` | `character varying(20)` | NOT NULL | `'available'::character varying` |
| `assigned_username` | `character varying(255)` | null | — |
| `assigned_date` | `date` | null | — |
| `license_key` | `text` | null | — |
| `total_seats` | `integer` | null | — |
| `renewal_date` | `date` | null | — |
| `created_at` | `timestamp with time zone` | NOT NULL | `(now() AT TIME ZONE 'utc'::text)` |
| `created_by` | `character varying(100)` | NOT NULL | — |
| `updated_at` | `timestamp with time zone` | null | — |
| `updated_by` | `character varying(100)` | null | — |

## Constraints

- **PRIMARY KEY** `equipment_management_pkey` — `PRIMARY KEY (id)`
- **CHECK** `equipment_management_purchase_price_check` — `CHECK (((purchase_price IS NULL) OR (purchase_price >= (0)::numeric)))`
- **CHECK** `equipment_management_status_check` — `CHECK (((status)::text = ANY ((ARRAY['available'::character varying, 'assigned'::character varying, 'in_repair'::character varying, 'reserved'::character varying, 'retired'::character varying, 'lost'::character varying])::text[])))`
- **CHECK** `equipment_management_total_seats_check` — `CHECK (((total_seats IS NULL) OR (total_seats > 0)))`

## Indexes

- `ix_equipment_management_assigned_username` — `CREATE INDEX ix_equipment_management_assigned_username ON public.equipment_management USING btree (assigned_username)`
- `ix_equipment_management_category` — `CREATE INDEX ix_equipment_management_category ON public.equipment_management USING btree (category)`
- `ix_equipment_management_renewal_due` — `CREATE INDEX ix_equipment_management_renewal_due ON public.equipment_management USING btree (renewal_date) WHERE (((category)::text = 'software'::text) AND (renewal_date IS NOT NULL))`
- `ix_equipment_management_status_category` — `CREATE INDEX ix_equipment_management_status_category ON public.equipment_management USING btree (status, category)`
