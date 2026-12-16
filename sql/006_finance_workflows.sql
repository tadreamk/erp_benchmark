-- 006_finance_workflows.sql
--
-- Tier 3 — the four money workflows, seeded together because they chain:
-- a reimbursement can link to an expense, and a confirmed timesheet drives an
-- hourly payslip.
--
-- Seeds:
--   * expenses               — 6 rows, every ExpenseStatusEnum member
--   * reimbursement_requests — 8 rows, every reimbursement_status member
--   * timesheet_workflows    — 6 rows, every timesheet_status member
--   * payslip_workflow       — 6 rows, every PayslipStatusEnum member
--
-- Status sets (all exhaustively covered):
--   expense_status        pending, ceo_approval, finished
--   reimbursement_status  pending_pre_approval, pre_approved, submitted,
--                         approved, pending_ceo, paid, confirmed, rejected
--   timesheet_status      pending_entry, submitted, manager_approved,
--                         rejected, paid, confirmed
--   payslip_status        pending_payment, ceo_approval, employee_signature,
--                         completed
--
-- Cross-links deliberately exercised:
--   * one reimbursement carries linked_expense_id -> a real expense row
--   * one payslip carries timesheet_workflow_id -> mark's confirmed timesheet
--     (mark is the only hourly-paid contract — see 003 §3)
--   * funding_allocation splits one expense across two funding sources
--
-- JSONB shapes:
--   funding_allocation  [{"amount":"1250.00","funding_source_id":"<uuid>"}]
--   entries             [{"date":"YYYY-MM-DD","hours":"8","remark":"…"}]
--   weekly_summaries    [{"week_start":"…","week_end":"…","total_hours":"40"}]
--
-- UUID namespace 00000000-0000-4006-b000-…

BEGIN;

-- =========================================================================
-- 1. Expenses — every status, plus a multi-source funding split and a
--    soft-deleted row.
-- =========================================================================
INSERT INTO public.expenses
    (id, title, expense_category_id, total_value, note, file_urls,
     funding_allocation, status, approved_at, approved_by, is_active,
     created_by, created_at)
SELECT v.id::uuid, v.title, v.category_id::uuid, v.total::numeric, v.note,
       v.files::jsonb, v.allocation::jsonb, v.status, v.approved_at::timestamptz,
       v.approved_by, v.is_active, v.created_by, v.created_at::timestamptz
FROM (VALUES
    ('00000000-0000-4006-b000-000000000001','Team offsite venue deposit','00000000-0000-4002-b000-000000000002','8400.00',
     'Deposit for the Q3 department offsite at the Kowloon venue.',
     '["https://storage.synthetic.invalid/expense/offsite-deposit-invoice.pdf"]',
     '[{"amount":"8400.00","funding_source_id":"00000000-0000-4002-b000-000000000103"}]',
     'pending', NULL, NULL, true, 'hannah', '2026-07-30 02:15:00'),

    -- funding split across TWO sources — exercises multi-allocation rendering
    ('00000000-0000-4006-b000-000000000002','Annual analytics platform licence','00000000-0000-4002-b000-000000000004','96000.00',
     'Yearly licence renewal. Split between the ITF grant and the corporate sponsorship.',
     '["https://storage.synthetic.invalid/expense/analytics-licence-2026.pdf"]',
     '[{"amount":"60000.00","funding_source_id":"00000000-0000-4002-b000-000000000101"},
       {"amount":"36000.00","funding_source_id":"00000000-0000-4002-b000-000000000102"}]',
     'ceo_approval', NULL, NULL, true, 'felix', '2026-07-22 06:40:00'),

    ('00000000-0000-4006-b000-000000000003','Server hardware refresh','00000000-0000-4002-b000-000000000004','142500.00',
     'Replacement of the two ageing build servers.',
     '["https://storage.synthetic.invalid/expense/server-quote.pdf"]',
     '[{"amount":"142500.00","funding_source_id":"00000000-0000-4002-b000-000000000101"}]',
     'finished', '2026-06-18 08:00:00', 'charles', true, 'ivan', '2026-06-10 01:30:00'),

    ('00000000-0000-4006-b000-000000000004','Recruitment fair booth','00000000-0000-4002-b000-000000000005','23000.00',
     'Booth and collateral for the autumn university recruitment fair.',
     '[]',
     '[{"amount":"23000.00","funding_source_id":"00000000-0000-4002-b000-000000000102"}]',
     'finished', '2026-07-05 03:20:00', 'charles', true, 'hannah', '2026-06-28 07:10:00'),

    -- no funding allocation at all — unallocated spend
    ('00000000-0000-4006-b000-000000000005','Office stationery — July','00000000-0000-4002-b000-000000000003','1850.00',
     'Routine monthly stationery order. Not allocated to any funding source.',
     '[]', '[]',
     'pending', NULL, NULL, true, 'sally', '2026-07-31 09:00:00'),

    -- soft-deleted, so the is_active filter has something to hide
    ('00000000-0000-4006-b000-000000000006','Duplicate taxi claim','00000000-0000-4002-b000-000000000001','320.00',
     'Entered twice in error — deactivated rather than deleted.',
     '[]', '[]',
     'pending', NULL, NULL, false, 'steve', '2026-07-19 05:45:00')
) AS v(id, title, category_id, total, note, files, allocation, status,
       approved_at, approved_by, is_active, created_by, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.expenses e WHERE e.id = v.id::uuid);

-- =========================================================================
-- 2. Reimbursement requests — all 8 statuses.
--    The `confirmed` row links back to a real expense (linked_expense_id),
--    which is how a settled reimbursement becomes company spend.
--    approver_username is the finance reviewer (felix), set from `approved`
--    on; ceo_username is the CEO who paid, set from `paid` on. The rejected
--    claim was turned down at pre-approval, so neither is set.
-- =========================================================================
INSERT INTO public.reimbursement_requests
    (id, employee_username, manager_username, approver_username, ceo_username,
     title, reason, estimated_amount, total_value, expense_category_id, status,
     file_urls, employee_note, is_active, funding_allocation, linked_expense_id, created_at)
SELECT v.id::uuid, v.employee, v.manager, v.approver, v.ceo, v.title, v.reason,
       v.estimated::numeric, v.total::numeric, v.category_id::uuid,
       v.status::reimbursement_status, v.files::jsonb, v.note, true,
       v.allocation::jsonb, v.linked_expense::uuid, v.created_at::timestamptz
FROM (VALUES
    ('00000000-0000-4006-b000-000000000101','steve','ivan',NULL,NULL,
     'Conference travel — Singapore','Attending the regional engineering conference; flights and three nights accommodation.',
     '14500.00',NULL,'00000000-0000-4002-b000-000000000001','pending_pre_approval',
     '[]','Booking now would be cheaper, but happy to wait for approval.', '[]', NULL, '2026-08-01 01:20:00'),

    ('00000000-0000-4006-b000-000000000102','quinn','ivan',NULL,NULL,
     'Automated testing course','Two-day certification course on automated test tooling.',
     '6800.00',NULL,'00000000-0000-4002-b000-000000000005','pre_approved',
     '[]',NULL, '[]', NULL, '2026-07-24 03:40:00'),

    ('00000000-0000-4006-b000-000000000103','sally','charles',NULL,NULL,
     'Client lunch — Harbour Group','Lunch with the Harbour Group partnership team during the sponsorship review.',
     '1200.00','1180.00','00000000-0000-4002-b000-000000000002','submitted',
     '["https://storage.synthetic.invalid/reimb/lunch-receipt-sally.jpg"]',
     'Receipt attached; final amount slightly under estimate.', '[]', NULL, '2026-07-28 08:15:00'),

    ('00000000-0000-4006-b000-000000000104','quinn','ivan','felix',NULL,
     'Test-management software add-on','Annual add-on module for the test-case management tool.',
     '4200.00','4200.00','00000000-0000-4002-b000-000000000004','approved',
     '["https://storage.synthetic.invalid/reimb/software-invoice.pdf"]',NULL, '[]', NULL, '2026-07-15 02:00:00'),

    -- above threshold: escalated to the CEO
    ('00000000-0000-4006-b000-000000000105','ivan','charles','felix',NULL,
     'Emergency server part','Replacement RAID controller sourced same-day after the array failure.',
     '18900.00','18900.00','00000000-0000-4002-b000-000000000004','pending_ceo',
     '["https://storage.synthetic.invalid/reimb/raid-controller-receipt.pdf"]',
     'Purchased out of hours to restore the build pipeline.', '[]', NULL, '2026-07-26 10:05:00'),

    ('00000000-0000-4006-b000-000000000106','hannah','charles','felix','charles',
     'Employment law seminar fee','Annual employment law and HR compliance seminar.',
     '2600.00','2600.00','00000000-0000-4002-b000-000000000005','paid',
     '["https://storage.synthetic.invalid/reimb/seminar-receipt.pdf"]',NULL, '[]', NULL, '2026-06-20 04:30:00'),

    -- settled end-to-end and linked to the expense it became
    ('00000000-0000-4006-b000-000000000107','mark','sally','felix','charles',
     'Recruitment fair collateral','Printed banners and handouts for the recruitment fair booth.',
     '3400.00','3380.00','00000000-0000-4002-b000-000000000005','confirmed',
     '["https://storage.synthetic.invalid/reimb/print-invoice.pdf"]',
     'Confirmed received.', '[{"amount":"3380.00","funding_source_id":"00000000-0000-4002-b000-000000000102"}]',
     '00000000-0000-4006-b000-000000000004', '2026-06-25 06:50:00'),

    ('00000000-0000-4006-b000-000000000108','steve','ivan',NULL,NULL,
     'Personal monitor purchase','Bought a monitor for home use.',
     '3200.00',NULL,'00000000-0000-4002-b000-000000000004','rejected',
     '[]','Rejected — personal equipment is outside the reimbursement policy.', '[]', NULL, '2026-07-08 07:25:00')
) AS v(id, employee, manager, approver, ceo, title, reason, estimated, total,
       category_id, status, files, note, allocation, linked_expense, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.reimbursement_requests r WHERE r.id = v.id::uuid);

-- =========================================================================
-- 3. Timesheet workflows — all 6 statuses.
--    mark is the only hourly-paid contract, so every row is mark's — one
--    cycle per status. felix (Finance) opens each cycle; sally, mark's
--    manager, approves it.
-- =========================================================================
INSERT INTO public.timesheet_workflows
    (id, employee_username, created_by_username, period_start_date, period_end_date,
     period_month, submission_deadline, hourly_rate, status, entries, weekly_summaries,
     total_hours, approved_by_username, approved_at, is_active, created_at)
SELECT v.id::uuid, v.employee, v.created_by, v.start_date::date, v.end_date::date,
       v.month, v.deadline::date, v.rate::numeric, v.status::timesheet_status,
       v.entries::jsonb, v.summaries::jsonb, v.total::numeric,
       v.approved_by, v.approved_at::timestamptz, true, v.created_at::timestamptz
FROM (VALUES
    -- pending_entry: cycle opened, nothing filled in yet. entries/summaries are
    --   empty arrays and total_hours is 0.00 — the column is NOT NULL, so an
    --   un-started cycle records zero hours rather than an unknown.
    ('00000000-0000-4006-b000-000000000201','mark','felix','2026-08-01','2026-08-31','2026-08','2026-09-05','260.00',
     'pending_entry','[]','[]','0.00',NULL,NULL,'2026-08-01 00:30:00'),

    ('00000000-0000-4006-b000-000000000202','mark','felix','2026-07-01','2026-07-31','2026-07','2026-08-05','260.00',
     'submitted',
     '[{"date":"2026-07-01","hours":"8","remark":"Lead qualification"},
       {"date":"2026-07-02","hours":"8","remark":"Client meeting scheduling"},
       {"date":"2026-07-03","hours":"6.5","remark":"Agency briefing"}]',
     '[{"week_start":"2026-06-29","week_end":"2026-07-05","total_hours":"22.5"}]',
     '22.50',NULL,NULL,'2026-07-31 09:45:00'),

    ('00000000-0000-4006-b000-000000000203','mark','felix','2026-06-01','2026-06-30','2026-06','2026-07-05','260.00',
     'manager_approved',
     '[{"date":"2026-06-01","hours":"8","remark":"Prospecting"},
       {"date":"2026-06-02","hours":"8","remark":"Prospecting"},
       {"date":"2026-06-03","hours":"8","remark":"Client visits"},
       {"date":"2026-06-04","hours":"7","remark":"Client visits"}]',
     '[{"week_start":"2026-06-01","week_end":"2026-06-07","total_hours":"31"}]',
     '31.00','sally','2026-07-02 03:10:00','2026-06-30 08:00:00'),

    ('00000000-0000-4006-b000-000000000204','mark','felix','2026-05-01','2026-05-31','2026-05','2026-06-05','260.00',
     'rejected',
     '[{"date":"2026-05-04","hours":"12","remark":"Trade fair — long day"},
       {"date":"2026-05-05","hours":"11","remark":"Trade fair — long day"}]',
     '[{"week_start":"2026-05-04","week_end":"2026-05-10","total_hours":"23"}]',
     '23.00',NULL,NULL,'2026-05-31 07:20:00'),

    ('00000000-0000-4006-b000-000000000205','mark','felix','2026-04-01','2026-04-30','2026-04','2026-05-05','260.00',
     'paid',
     '[{"date":"2026-04-06","hours":"8","remark":"Campaign set-up"},
       {"date":"2026-04-07","hours":"8","remark":"Campaign set-up"},
       {"date":"2026-04-08","hours":"8","remark":"Customer onboarding support"}]',
     '[{"week_start":"2026-04-06","week_end":"2026-04-12","total_hours":"24"}]',
     '24.00','sally','2026-05-03 02:00:00','2026-04-30 06:15:00'),

    -- confirmed: this is the row the hourly payslip in §4 is generated from
    ('00000000-0000-4006-b000-000000000206','mark','felix','2026-03-01','2026-03-31','2026-03','2026-04-05','260.00',
     'confirmed',
     '[{"date":"2026-03-02","hours":"8","remark":"Pipeline review"},
       {"date":"2026-03-03","hours":"8","remark":"Client visits"},
       {"date":"2026-03-04","hours":"8","remark":"Client visits"},
       {"date":"2026-03-05","hours":"8","remark":"Proposal drafting"},
       {"date":"2026-03-06","hours":"8","remark":"Proposal drafting"}]',
     '[{"week_start":"2026-03-02","week_end":"2026-03-08","total_hours":"40"}]',
     '40.00','sally','2026-04-02 01:45:00','2026-03-31 08:30:00')
) AS v(id, employee, created_by, start_date, end_date, month, deadline, rate,
       status, entries, summaries, total, approved_by, approved_at, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.timesheet_workflows t WHERE t.id = v.id::uuid);

-- =========================================================================
-- 4. Payslip workflows — all 4 statuses.
--    Template ids come from 002: …0201 monthly Payslip, …0202 Hourly Payslip.
--    The hourly row carries timesheet_workflow_id -> the confirmed timesheet.
-- =========================================================================
INSERT INTO public.payslip_workflow
    (id, employee_username, template_id, payroll_month, status, field_values,
     linked_expense_id, signature_base64, signed_at, onedrive_url_employee,
     onedrive_url_admin, is_active, created_by, created_at, timesheet_workflow_id)
SELECT v.id::uuid, v.employee, v.template_id::uuid, v.month, v.status,
       v.field_values::jsonb, NULL, v.signature, v.signed_at::timestamptz,
       v.url_employee, v.url_admin, true, 'felix', v.created_at::timestamptz,
       v.timesheet_id::uuid
FROM (VALUES
    ('00000000-0000-4006-b000-000000000301','steve','00000000-0000-4002-b000-000000000201','2026-07','pending_payment',
     '{"employee_name":"YIP Tsz Hin Steve","pay_period":"2026-07","salary_amount":"45000.00"}',
     NULL,NULL,NULL,NULL,'2026-07-31 02:00:00',NULL),

    ('00000000-0000-4006-b000-000000000302','quinn','00000000-0000-4002-b000-000000000201','2026-07','ceo_approval',
     '{"employee_name":"TAM Hoi Ying Quinn","pay_period":"2026-07","salary_amount":"28000.00"}',
     NULL,NULL,NULL,NULL,'2026-07-31 02:05:00',NULL),

    ('00000000-0000-4006-b000-000000000303','sally','00000000-0000-4002-b000-000000000201','2026-07','employee_signature',
     '{"employee_name":"CHOW Ka Ho Sally","pay_period":"2026-07","salary_amount":"72000.00"}',
     NULL,NULL,'https://storage.synthetic.invalid/payslip/sally-2026-07.pdf',NULL,'2026-07-31 02:10:00',NULL),

    ('00000000-0000-4006-b000-000000000304','hannah','00000000-0000-4002-b000-000000000201','2026-06','completed',
     '{"employee_name":"WONG Sze Man Hannah","pay_period":"2026-06","salary_amount":"78000.00","acceptance_date":"2026-07-03"}',
     'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
     '2026-07-03 06:20:00',
     'https://storage.synthetic.invalid/payslip/hannah-2026-06.pdf',
     'https://storage.synthetic.invalid/payslip/admin/hannah-2026-06.pdf','2026-06-30 02:00:00',NULL),

    ('00000000-0000-4006-b000-000000000305','ivan','00000000-0000-4002-b000-000000000201','2026-06','completed',
     '{"employee_name":"HO Chi Wai Ivan","pay_period":"2026-06","salary_amount":"80000.00","acceptance_date":"2026-07-02"}',
     'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
     '2026-07-02 03:40:00',
     'https://storage.synthetic.invalid/payslip/ivan-2026-06.pdf',
     'https://storage.synthetic.invalid/payslip/admin/ivan-2026-06.pdf','2026-06-30 02:05:00',NULL),

    -- hourly payslip driven by the confirmed timesheet (40h @ 260.00)
    ('00000000-0000-4006-b000-000000000306','mark','00000000-0000-4002-b000-000000000202','2026-03','completed',
     '{"employee_name":"KWOK Hiu Tung Mark","pay_period":"2026-03","total_hours":"40.00","hourly_rate":"260.00"}',
     'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
     '2026-04-04 05:15:00',
     'https://storage.synthetic.invalid/payslip/mark-2026-03.pdf',
     'https://storage.synthetic.invalid/payslip/admin/mark-2026-03.pdf','2026-04-02 02:00:00',
     '00000000-0000-4006-b000-000000000206')
) AS v(id, employee, template_id, month, status, field_values,
       signature, signed_at, url_employee, url_admin, created_at, timesheet_id)
WHERE NOT EXISTS (SELECT 1 FROM public.payslip_workflow p WHERE p.id = v.id::uuid);

COMMIT;

\echo '--- 006 finance workflows audit ---'
SELECT 'expenses (want 6)'                    AS check, COUNT(*)::text AS n FROM public.expenses
UNION ALL SELECT 'distinct expense status (want 3)',   COUNT(DISTINCT status)::text FROM public.expenses
UNION ALL SELECT 'multi-source allocation (want 1)',   COUNT(*)::text FROM public.expenses WHERE jsonb_array_length(funding_allocation) > 1
UNION ALL SELECT 'reimbursements (want 8)',            COUNT(*)::text FROM public.reimbursement_requests
UNION ALL SELECT 'distinct reimb status (want 8)',     COUNT(DISTINCT status)::text FROM public.reimbursement_requests
UNION ALL SELECT 'reimb linked to expense (want 1)',   COUNT(*)::text FROM public.reimbursement_requests WHERE linked_expense_id IS NOT NULL
UNION ALL SELECT 'timesheets (want 6)',                COUNT(*)::text FROM public.timesheet_workflows
UNION ALL SELECT 'distinct timesheet status (want 6)', COUNT(DISTINCT status)::text FROM public.timesheet_workflows
UNION ALL SELECT 'payslips (want 6)',                  COUNT(*)::text FROM public.payslip_workflow
UNION ALL SELECT 'distinct payslip status (want 4)',   COUNT(DISTINCT status)::text FROM public.payslip_workflow
UNION ALL SELECT 'payslip from timesheet (want 1)',    COUNT(*)::text FROM public.payslip_workflow WHERE timesheet_workflow_id IS NOT NULL;
