-- 002_reference_data.sql
--
-- Tier 1 reference data — the lookup rows every workflow in tiers 3–4 points at.
-- Nothing here depends on anything but 001's personas (for created_by).
--
-- Seeds:
--   * expense_categories  — 6 rows incl. one retired (is_active = false)
--   * funding_sources     — 5 rows covering every FundingTypeEnum member and
--                           every FundingStatusEnum member
--   * templates           — 4 document templates; owned by THIS dataset (the
--                           schema-build rows were deleted). Required first:
--                           payslip_workflow carries a template_id FK.
--   * task_projects       — 4 projects + 1 archived
--
-- UUID namespace 00000000-0000-4002-b000-…

BEGIN;

-- =========================================================================
-- 1. Expense categories — one retired so the inactive-filter path renders.
-- =========================================================================
INSERT INTO public.expense_categories (id, title, description, is_active, created_by)
SELECT v.id::uuid, v.title, v.description, v.is_active, 'charles'
FROM (VALUES
    ('00000000-0000-4002-b000-000000000001', 'Travel & Transport',   'Flights, rail, taxi and mileage claims.',            true),
    ('00000000-0000-4002-b000-000000000002', 'Meals & Entertainment','Client meals and team meals within policy limits.',  true),
    ('00000000-0000-4002-b000-000000000003', 'Office Supplies',      'Stationery, printing and small consumables.',        true),
    ('00000000-0000-4002-b000-000000000004', 'Software & Licences',  'SaaS subscriptions and per-seat licence renewals.',  true),
    ('00000000-0000-4002-b000-000000000005', 'Training & Conference','Course fees, certification and conference passes.',  true),
    ('00000000-0000-4002-b000-000000000006', 'Legacy Petty Cash',    'Retired 2025 — retained for historical claims only.', false)
) AS v(id, title, description, is_active)
WHERE NOT EXISTS (SELECT 1 FROM public.expense_categories c WHERE c.title = v.title);

-- =========================================================================
-- 2. Funding sources — every funding_type and every status represented.
-- =========================================================================
INSERT INTO public.funding_sources
    (id, source_name, funding_type, provider, reference_no, description,
     total_approved, start_date, end_date, status, is_active, created_by)
SELECT v.id::uuid, v.source_name, v.funding_type, v.provider, v.reference_no, v.description,
       v.total_approved::numeric, v.start_date::date, v.end_date::date, v.status, v.is_active, 'felix'
FROM (VALUES
    ('00000000-0000-4002-b000-000000000101', 'Innovation and Technology Fund', 'government', 'Innovation and Technology Commission', 'ITF/2026/0184',
     'Government grant supporting the platform R&D programme.',        '2400000.00', '2026-01-01', '2027-12-31', 'active',    true),
    ('00000000-0000-4002-b000-000000000102', 'Corporate Partnership — Harbour Group', 'corporate', 'Harbour Group Holdings', 'HG-SPON-26',
     'Corporate sponsorship earmarked for the analytics workstream.',  '850000.00',  '2026-03-01', '2026-12-31', 'active',    true),
    ('00000000-0000-4002-b000-000000000103', 'Internal R&D Allocation',        'internal',   'Board Reserve',                       NULL,
     'Board-approved internal allocation for exploratory work.',       '500000.00',  '2026-01-01', NULL,         'pending',   true),
    ('00000000-0000-4002-b000-000000000104', 'Community Donation Pool',        'donation',   'Assorted Private Donors',             'DON-2025-11',
     'Restricted donations for the community outreach programme.',     '120000.00',  '2025-06-01', '2025-12-31', 'completed', true),
    ('00000000-0000-4002-b000-000000000105', 'Series A Investment Tranche',    'investment', 'Pearl Delta Ventures',                'PDV-A1',
     'First investment tranche; drawdown scheduled quarterly.',        '6000000.00', '2026-02-01', '2028-01-31', 'active',    true)
) AS v(id, source_name, funding_type, provider, reference_no, description, total_approved, start_date, end_date, status, is_active)
WHERE NOT EXISTS (SELECT 1 FROM public.funding_sources f WHERE f.source_name = v.source_name);

-- =========================================================================
-- 3. Document templates — this dataset owns them outright.
--    field data_type values follow the shape the renderer expects:
--    text / date / month / number / signature.
-- =========================================================================
INSERT INTO public.templates (id, title, description, category, fields, is_active)
SELECT v.id::uuid, v.title, v.description, v.category, v.fields::jsonb, true
FROM (VALUES
    ('00000000-0000-4002-b000-000000000201', 'Payslip', 'finance',
     'Monthly salary statement showing earnings, deductions and net pay.',
     '[{"field_key": "employee_name", "title": "Employee name", "data_type": "text"},
       {"field_key": "pay_period", "title": "Pay period", "data_type": "month"},
       {"field_key": "salary_amount", "title": "Monthly salary", "data_type": "number"},
       {"field_key": "acceptance_date", "title": "Acceptance date", "data_type": "date"},
       {"field_key": "employee_signature", "title": "Employee signature", "data_type": "signature"}]'),
    ('00000000-0000-4002-b000-000000000202', 'Hourly Payslip', 'finance',
     'Payment statement for hourly-paid staff, driven by a confirmed timesheet.',
     '[{"field_key": "employee_name", "title": "Employee name", "data_type": "text"},
       {"field_key": "pay_period", "title": "Pay period", "data_type": "month"},
       {"field_key": "total_hours", "title": "Total hours", "data_type": "number"},
       {"field_key": "hourly_rate", "title": "Hourly rate", "data_type": "number"},
       {"field_key": "employee_signature", "title": "Employee signature", "data_type": "signature"}]'),
    ('00000000-0000-4002-b000-000000000203', 'Employment Contract', 'contract',
     'Full-time contract covering probation, salary, leave, MPF and termination.',
     '[{"field_key": "employee_name", "title": "Employee name", "data_type": "text"},
       {"field_key": "start_date", "title": "Start date", "data_type": "date"},
       {"field_key": "salary_amount", "title": "Monthly salary", "data_type": "number"},
       {"field_key": "acceptance_date", "title": "Acceptance date", "data_type": "date"},
       {"field_key": "employee_signature", "title": "Employee signature", "data_type": "signature"},
       {"field_key": "company_signature", "title": "Company signature", "data_type": "signature"}]'),
    ('00000000-0000-4002-b000-000000000204', 'Handbook Acknowledgement', 'onboarding',
     'Staff handbook acknowledgement signed during onboarding.',
     '[{"field_key": "employee_name", "title": "Employee name", "data_type": "text"},
       {"field_key": "acceptance_date", "title": "Acceptance date", "data_type": "date"},
       {"field_key": "employee_signature", "title": "Employee signature", "data_type": "signature"}]')
) AS v(id, title, category, description, fields)
WHERE NOT EXISTS (SELECT 1 FROM public.templates t WHERE t.title = v.title);

-- =========================================================================
-- 4. Task projects — 4 live + 1 archived.
-- =========================================================================
INSERT INTO public.task_projects (id, title, description, color, is_active, created_by)
SELECT v.id::uuid, v.title, v.description, v.color, v.is_active, v.created_by
FROM (VALUES
    ('00000000-0000-4002-b000-000000000401', 'Platform Modernisation', 'Migrating the core services onto the new stack.', 'indigo', true, 'charles'),
    ('00000000-0000-4002-b000-000000000402', 'Q3 Compliance Review',   'Annual compliance audit preparation and evidence gathering.', 'orange', true, 'charles'),
    -- the sales branch owns the customer-facing project
    ('00000000-0000-4002-b000-000000000403', 'Customer Onboarding Revamp', 'Reducing time-to-first-value for new customers.', 'green', true, 'sally'),
    ('00000000-0000-4002-b000-000000000404', 'Office Relocation',      'Kowloon East office move: logistics, IT and facilities.', 'sky_blue', true, 'charles'),
    ('00000000-0000-4002-b000-000000000405', 'Legacy Intranet Sunset', 'Archived — superseded by the platform programme.', 'gray', false, 'charles')
) AS v(id, title, description, color, is_active, created_by)
WHERE NOT EXISTS (SELECT 1 FROM public.task_projects p WHERE p.title = v.title);

COMMIT;

\echo '--- 002 reference data audit ---'
SELECT 'expense_categories (want 6)'  AS check, COUNT(*)::text AS n FROM public.expense_categories
UNION ALL SELECT 'funding_sources (want 5)',    COUNT(*)::text FROM public.funding_sources
UNION ALL SELECT 'distinct funding_type (want 5)', COUNT(DISTINCT funding_type)::text FROM public.funding_sources
UNION ALL SELECT 'templates (want 4)',          COUNT(*)::text FROM public.templates
UNION ALL SELECT 'task_projects (want 5)',      COUNT(*)::text FROM public.task_projects;
