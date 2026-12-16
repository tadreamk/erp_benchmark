-- 005_leave.sql
--
-- Tier 3 — Leave Management.
--
-- Seeds:
--   * leave_requests — 9 rows
--
-- leave_requests coverage:
--   status      — pending / approved / rejected (all 3)
--   leave_type  — annual / sick / no_pay / maternal / remote_work / swap_off
--                 (all 6 LeaveTypeEnum members)
--   shape       — multi-period request, half-day (AM/PM boundaries),
--                 single full day, week-long block, swap_off + swap_work pair,
--                 supporting-document attachment, rejected-with-reason
--
-- Note the deliberate asymmetry: the `sick` and `no_pay` requests have NO
-- backing leave_entitlements row (see 003 §4). Both must still work — sick is
-- monthly-capped and no_pay is unbounded — so this exercises the balance
-- lookup returning nothing rather than zero.
--
-- leave_periods JSONB shape:
--   [{"start_date":"YYYY-MM-DD","start_apm":"AM|PM",
--     "end_date":"YYYY-MM-DD","end_apm":"AM|PM"}, …]
--
-- UUID namespace 00000000-0000-4005-b000-…

BEGIN;

-- =========================================================================
-- 1. Leave requests.
-- =========================================================================
INSERT INTO public.leave_requests
    (id, employee_username, manager_username, leave_type, leave_periods,
     swap_work_periods, swap_pair_id, supporting_document_urls, remarks,
     status, reviewed_by, reviewed_at, created_by, created_at)
SELECT v.id::uuid, v.employee, v.manager, v.leave_type, v.periods::jsonb,
       v.swap_periods::jsonb, v.swap_pair::uuid, v.docs::jsonb, v.remarks,
       v.status, v.reviewed_by, v.reviewed_at::timestamptz, v.employee, v.created_at::timestamptz
FROM (VALUES
    -- 1. pending · annual · multi-period incl. a half-day tail
    ('00000000-0000-4005-b000-000000000001','hannah','charles','annual',
     '[{"start_date":"2026-09-14","start_apm":"AM","end_date":"2026-09-16","end_apm":"PM"},
       {"start_date":"2026-09-18","start_apm":"PM","end_date":"2026-09-18","end_apm":"PM"}]',
     NULL, NULL, '[]',
     'Family trip — three days plus a Friday afternoon to travel.',
     'pending', NULL, NULL, '2026-08-01 03:00:00'),

    -- 2. pending · sick · single day, supporting document attached,
    --    NO entitlement row behind it (sick is monthly-capped)
    ('00000000-0000-4005-b000-000000000002','steve','ivan','sick',
     '[{"start_date":"2026-08-03","start_apm":"AM","end_date":"2026-08-03","end_apm":"PM"}]',
     NULL, NULL, '["https://storage.synthetic.invalid/leave/medical-cert-steve-20260803.pdf"]',
     'Medical certificate attached.',
     'pending', NULL, NULL, '2026-08-03 01:15:00'),

    -- 3. approved · annual · two full working days
    ('00000000-0000-4005-b000-000000000003','felix','charles','annual',
     '[{"start_date":"2026-07-27","start_apm":"AM","end_date":"2026-07-28","end_apm":"PM"}]',
     NULL, NULL, '[]',
     'Long weekend.',
     'approved', 'charles', '2026-07-20 06:30:00', '2026-07-18 02:00:00'),

    -- 4. approved · remote_work · single half-day (PM only)
    ('00000000-0000-4005-b000-000000000004','quinn','ivan','remote_work',
     '[{"start_date":"2026-08-06","start_apm":"PM","end_date":"2026-08-06","end_apm":"PM"}]',
     NULL, NULL, '[]',
     'Working from home after the morning dental appointment.',
     'approved', 'ivan', '2026-08-02 08:00:00', '2026-08-01 09:20:00'),

    -- 5. rejected · no_pay · week-long block; rejection reason in remarks.
    --    Also has NO entitlement row (no_pay is unbounded by design).
    ('00000000-0000-4005-b000-000000000005','mark','sally','no_pay',
     '[{"start_date":"2026-10-05","start_apm":"AM","end_date":"2026-10-09","end_apm":"PM"}]',
     NULL, NULL, '[]',
     'Extended personal trip.',
     'rejected', 'sally', '2026-07-30 07:45:00', '2026-07-28 04:10:00'),

    -- 6. swap_off — ONE row, not two: the day taken off lives in
    --    leave_periods and the compensating working day in swap_work_periods,
    --    with swap_pair_id tagging the pair for the calendar swap badge.
    ('00000000-0000-4005-b000-000000000006','steve','ivan','swap_off',
     '[{"start_date":"2026-08-14","start_apm":"AM","end_date":"2026-08-14","end_apm":"PM"}]',
     '[{"start_date":"2026-08-22","start_apm":"AM","end_date":"2026-08-22","end_apm":"PM"}]',
     '00000000-0000-4005-b000-000000000f01', '[]',
     'Taking Friday off, working the following Saturday to compensate.',
     'approved', 'ivan', '2026-08-02 02:30:00', '2026-08-01 06:00:00'),

    -- 8. pending · maternal · long block, document attached
    ('00000000-0000-4005-b000-000000000008','sally','charles','maternal',
     '[{"start_date":"2026-11-02","start_apm":"AM","end_date":"2027-02-08","end_apm":"PM"}]',
     NULL, NULL, '["https://storage.synthetic.invalid/leave/maternity-notice-sally.pdf"]',
     'Statutory maternity leave — 14 weeks. Handover plan attached separately.',
     'pending', NULL, NULL, '2026-08-02 05:00:00'),

    -- 9. approved · annual · already in the past, so historical views populate
    ('00000000-0000-4005-b000-000000000009','quinn','ivan','annual',
     '[{"start_date":"2026-04-06","start_apm":"AM","end_date":"2026-04-10","end_apm":"PM"}]',
     NULL, NULL, '[]',
     'Easter break.',
     'approved', 'ivan', '2026-03-20 03:00:00', '2026-03-18 07:30:00'),

    -- 10. rejected · remote_work · clashes with an on-site commitment
    ('00000000-0000-4005-b000-00000000000a','steve','ivan','remote_work',
     '[{"start_date":"2026-08-11","start_apm":"AM","end_date":"2026-08-12","end_apm":"PM"}]',
     NULL, NULL, '[]',
     'Requested remote days clash with the on-site release rehearsal.',
     'rejected', 'ivan', '2026-08-03 03:15:00', '2026-08-02 08:45:00')
) AS v(id, employee, manager, leave_type, periods, swap_periods, swap_pair, docs,
       remarks, status, reviewed_by, reviewed_at, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.leave_requests r WHERE r.id = v.id::uuid);

COMMIT;

\echo '--- 005 leave requests audit ---'
SELECT 'leave_requests (want 9)'          AS check, COUNT(*)::text AS n FROM public.leave_requests
UNION ALL SELECT 'distinct leave status (want 3)', COUNT(DISTINCT status)::text FROM public.leave_requests
UNION ALL SELECT 'distinct leave_type (want 6)',   COUNT(DISTINCT leave_type)::text FROM public.leave_requests
UNION ALL SELECT 'swap pair rows (want 1)',        COUNT(*)::text FROM public.leave_requests WHERE swap_pair_id IS NOT NULL
UNION ALL SELECT 'with documents (want 2)',        COUNT(*)::text FROM public.leave_requests WHERE jsonb_array_length(supporting_document_urls) > 0;
