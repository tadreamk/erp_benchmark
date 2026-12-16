-- 004_tasks.sql
--
-- Tier 3 — Task Management. The most status-rich feature in the app.
--
-- Seeds:
--   * tasks                   — 16 rows: one per task_status (7), one per
--                               task_priority (5), plus the structural edge
--                               cases listed below
--   * task_team_members       — manager + member rows; solo and multi-member
--
-- Structural coverage beyond status/priority:
--   * project-linked vs. project-less (project_id NULL)
--   * overdue (end_date in the past, status still open)
--   * open-ended (end_date NULL)
--   * active_bot_comment true (Rachel AI thread live on the task)
--   * a >25 row list is NOT built here — pagination volume lives on the
--     notifications list in 012, which is cheaper to bulk-generate
--
-- `slug` is UNIQUE and NOT NULL — every title below maps to a distinct slug.
--
-- UUID namespace 00000000-0000-4004-b000-…

BEGIN;

-- =========================================================================
-- 1. Tasks — every status, every priority, plus the structural edge cases.
-- =========================================================================
INSERT INTO public.tasks
    (id, title, slug, description, priority, status, active_bot_comment,
     project_id, start_date, end_date, created_by, updated_by)
SELECT v.id::uuid, v.title, v.slug, v.description, v.priority::task_priority,
       v.status::task_status, v.bot, v.project_id::uuid,
       v.start_date::date, v.end_date::date, v.created_by, v.created_by
FROM (VALUES
    -- ---- one per task_status ----------------------------------------------
    ('00000000-0000-4004-b000-000000000101','Draft the Q4 hiring plan','draft-the-q4-hiring-plan',
     'Headcount projections by department, with budget impact for the board pack.',
     'medium','not_started',false,'00000000-0000-4002-b000-000000000403','2026-08-10','2026-09-15','hannah'),
    ('00000000-0000-4004-b000-000000000102','Migrate the reporting service','migrate-the-reporting-service',
     'Move the reporting service onto the new runtime; queued behind the auth migration.',
     'high','in_queue',false,'00000000-0000-4002-b000-000000000401','2026-08-05','2026-10-01','ivan'),
    ('00000000-0000-4004-b000-000000000103','Rebuild the customer dashboard','rebuild-the-customer-dashboard',
     'New dashboard layout with the revised metric definitions agreed in July.',
     'high','in_progress',true,'00000000-0000-4002-b000-000000000403','2026-07-20','2026-09-05','steve'),
    ('00000000-0000-4004-b000-000000000104','Vendor security questionnaire','vendor-security-questionnaire',
     'Blocked pending the vendor''s SOC 2 report — chased twice, no response yet.',
     'urgent','blocked',false,'00000000-0000-4002-b000-000000000402','2026-07-01','2026-08-20','ivan'),
    ('00000000-0000-4004-b000-000000000105','Publish the revised leave policy','publish-the-revised-leave-policy',
     'Final draft complete; awaiting CEO sign-off before publication to staff.',
     'medium','request_approval',false,NULL,'2026-07-15','2026-08-12','hannah'),
    ('00000000-0000-4004-b000-000000000106','Close the FY25 audit file','close-the-fy25-audit-file',
     'All schedules reconciled and signed off by the external auditor.',
     'high','completed',false,'00000000-0000-4002-b000-000000000402','2026-04-01','2026-06-30','felix'),
    ('00000000-0000-4004-b000-000000000107','Trial the alternate payroll vendor','trial-the-alternate-payroll-vendor',
     'Cancelled — the incumbent renegotiated, so the trial is no longer needed.',
     'low','cancelled',false,NULL,'2026-05-01','2026-07-31','felix'),

    -- ---- remaining priorities: low, critical ------------------------------
    ('00000000-0000-4004-b000-000000000108','Tidy the shared drive structure','tidy-the-shared-drive-structure',
     'Low-urgency housekeeping: consolidate duplicate folders, archive 2023 material.',
     'low','not_started',false,NULL,'2026-08-01',NULL,'hannah'),
    ('00000000-0000-4004-b000-000000000109','Restore payroll run before cut-off','restore-payroll-run-before-cut-off',
     'Payroll export failed validation. Must be resolved before the bank cut-off.',
     'critical','in_progress',false,NULL,'2026-08-04','2026-08-05','felix'),

    -- ---- structural edge cases --------------------------------------------
    -- overdue: end_date in the past, status still open
    ('00000000-0000-4004-b000-00000000010a','Renew the office insurance policy','renew-the-office-insurance-policy',
     'OVERDUE — the policy lapsed on 30 June and has not been renewed.',
     'urgent','in_progress',false,'00000000-0000-4002-b000-000000000404','2026-06-01','2026-06-30','felix'),
    -- open-ended: no end_date at all
    ('00000000-0000-4004-b000-00000000010b','Maintain the engineering onboarding guide','maintain-the-engineering-onboarding-guide',
     'Standing task with no fixed end date — reviewed whenever the stack changes.',
     'low','in_progress',false,'00000000-0000-4002-b000-000000000401','2026-01-05',NULL,'ivan'),
    -- no project: project_id NULL, so the "unfiled" bucket has content
    ('00000000-0000-4004-b000-00000000010c','Book the year-end staff dinner','book-the-year-end-staff-dinner',
     'Not attached to any project — sits in the unfiled bucket.',
     'medium','not_started',false,NULL,'2026-09-01','2026-11-30','sally'),
    -- bot thread live
    ('00000000-0000-4004-b000-00000000010d','Write acceptance criteria for the search filter','write-acceptance-criteria-for-the-search-filter',
     'Expand the one-line brief into testable criteria, with the AI thread live.',
     'medium','in_progress',true,'00000000-0000-4002-b000-000000000401','2026-08-01','2026-08-18','quinn'),
    -- daily and weekly check-ins
    ('00000000-0000-4004-b000-00000000010e','Daily deployment health check — 2026-08-03','daily-deployment-health-check-2026-08-03',
     'Confirm the overnight deployment succeeded and no alerts are outstanding.',
     'high','completed',false,'00000000-0000-4002-b000-000000000401','2026-08-03','2026-08-03','charles'),
    ('00000000-0000-4004-b000-00000000010f','Weekly progress summary — week 31','weekly-progress-summary-week-31',
     'Summarise the week and circulate to department heads.',
     'medium','request_approval',true,'00000000-0000-4002-b000-000000000401','2026-07-31','2026-08-01','charles'),
    -- single-day task: start_date = end_date, exercises the boundary of chk_task_date_range
    ('00000000-0000-4004-b000-000000000110','Run the disaster-recovery drill','run-the-disaster-recovery-drill',
     'Single-day task: start and end on the same date.',
     'high','not_started',false,'00000000-0000-4002-b000-000000000401','2026-09-12','2026-09-12','ivan')
) AS v(id, title, slug, description, priority, status, bot, project_id,
       start_date, end_date, created_by)
WHERE NOT EXISTS (SELECT 1 FROM public.tasks t WHERE t.id = v.id::uuid);

-- =========================================================================
-- 2. Task team members.
--    Every task gets exactly one `manager`; members vary so both the solo
--    task and the wide-team task render. Two tasks are deliberately left
--    with a manager and no members (solo work).
-- =========================================================================
INSERT INTO public.task_team_members (id, task_id, task_member_username, task_role, added_by)
SELECT ('00000000-0000-4004-b000-' || substr(md5(v.task_id || v.username), 1, 12))::uuid,
       v.task_id::uuid, v.username, v.task_role::task_role, 'charles'
FROM (VALUES
    -- managers (one per task)
    ('00000000-0000-4004-b000-000000000101','hannah',   'manager'),
    ('00000000-0000-4004-b000-000000000102','ivan',     'manager'),
    ('00000000-0000-4004-b000-000000000103','steve',    'manager'),
    ('00000000-0000-4004-b000-000000000104','ivan',     'manager'),
    ('00000000-0000-4004-b000-000000000105','hannah',   'manager'),
    ('00000000-0000-4004-b000-000000000106','felix',    'manager'),
    ('00000000-0000-4004-b000-000000000107','felix',    'manager'),
    ('00000000-0000-4004-b000-000000000108','hannah',   'manager'),
    ('00000000-0000-4004-b000-000000000109','felix',    'manager'),
    ('00000000-0000-4004-b000-00000000010a','felix',    'manager'),
    ('00000000-0000-4004-b000-00000000010b','ivan',     'manager'),
    ('00000000-0000-4004-b000-00000000010c','sally',    'manager'),
    ('00000000-0000-4004-b000-00000000010d','quinn',    'manager'),
    ('00000000-0000-4004-b000-00000000010e','charles',  'manager'),
    ('00000000-0000-4004-b000-00000000010f','charles',  'manager'),
    ('00000000-0000-4004-b000-000000000110','ivan',     'manager'),
    -- wide team: the dashboard rebuild pulls in four people
    ('00000000-0000-4004-b000-000000000103','quinn',    'member'),
    ('00000000-0000-4004-b000-000000000103','ivan',     'member'),
    ('00000000-0000-4004-b000-000000000103','sally',    'member'),
    -- hiring plan: headcount owners from sales and finance
    ('00000000-0000-4004-b000-000000000101','sally',    'member'),
    ('00000000-0000-4004-b000-000000000101','felix',    'member'),
    -- audit close: CEO signs off alongside finance
    ('00000000-0000-4004-b000-000000000106','charles',  'member'),
    -- payroll emergency: finance is one person, so CEO and HR step in
    ('00000000-0000-4004-b000-000000000109','charles',  'member'),
    ('00000000-0000-4004-b000-000000000109','hannah',   'member'),
    -- migration: engineering pair
    ('00000000-0000-4004-b000-000000000102','steve',    'member'),
    -- weekly summary instance: heads as members
    ('00000000-0000-4004-b000-00000000010f','hannah',   'member'),
    ('00000000-0000-4004-b000-00000000010f','felix',    'member'),
    ('00000000-0000-4004-b000-00000000010f','ivan',     'member'),
    ('00000000-0000-4004-b000-00000000010f','sally',    'member')
    -- tasks …0108 (tidy drive) and …010b (onboarding guide) stay solo:
    -- manager only, zero members.
) AS v(task_id, username, task_role)
WHERE NOT EXISTS (
    SELECT 1 FROM public.task_team_members m
     WHERE m.task_id = v.task_id::uuid AND m.task_member_username = v.username
);

COMMIT;

\echo '--- 004 tasks audit ---'
SELECT 'tasks total (want 16)'              AS check, COUNT(*)::text AS n FROM public.tasks
UNION ALL SELECT 'distinct status (want 7)',  COUNT(DISTINCT status)::text FROM public.tasks
UNION ALL SELECT 'distinct priority (want 5)',COUNT(DISTINCT priority)::text FROM public.tasks
UNION ALL SELECT 'project-less tasks (want 5)', COUNT(*)::text FROM public.tasks WHERE project_id IS NULL
UNION ALL SELECT 'open-ended tasks (want 2)', COUNT(*)::text FROM public.tasks WHERE end_date IS NULL
UNION ALL SELECT 'bot-thread tasks (want 3)', COUNT(*)::text FROM public.tasks WHERE active_bot_comment
UNION ALL SELECT 'team member rows (want 29)', COUNT(*)::text FROM public.task_team_members
UNION ALL SELECT 'tasks with a manager (want 16)', COUNT(DISTINCT task_id)::text FROM public.task_team_members WHERE task_role='manager';
