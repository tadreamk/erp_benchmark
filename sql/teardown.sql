-- teardown.sql
--
-- Removes every row this research dataset created, and nothing else.
--
-- DELIBERATELY UNNUMBERED. `scripts/run_migrations.py --dir` only picks up
-- files matching ^NNN_*.sql, so this file is invisible to the normal apply
-- path. That is the point: when it was called `900_teardown.sql` a plain
--
--     python scripts/run_migrations.py --dir docs/research/sql
--
-- seeded every seed file and then immediately tore the data down again,
-- leaving an empty database and no error. Keep this file unnumbered.
--
-- Run it explicitly:
--
--     psql -h <host> -U <user> -d <db> -f docs/research/sql/teardown.sql
--
-- HOW IT IDENTIFIES RESEARCH ROWS
--
-- Every uuid-keyed row this dataset writes carries an id in the research
-- namespace `00000000-0000-4NNN-b000-…`, where NNN is the file number that
-- wrote it. That single predicate covers 27 of the 28 tables, so the teardown
-- is exact rather than heuristic — it cannot touch a row it did not create.
--
-- One table uses bigint ids (`leave_entitlements`) and is handled separately
-- by employee_username against the persona roster: the 8 employees defined
-- in 001_personas.sql (charles, hannah, felix, sally, mark, ivan, steve,
-- quinn). candy is a job candidate, not an employee, so owns no rows there.
-- Keep this list in step with 001's roster.
--
-- TRANSITION NOTE (SME-org migration, 2026-12): the seeds were rewritten
-- from a 14-persona org to the 8-person roster above. A database seeded
-- before that rewrite still holds bigint rows under the OLD usernames, which
-- the new roster alone would leave behind. So each list below also carries
-- the 14 old names, marked "legacy — remove after the first post-migration
-- teardown". Once this teardown has run once against every database seeded
-- under the old roster, delete those legacy lines.
--
-- Tables are processed in reverse dependency order (tier 5 → tier 1) so FK
-- constraints are satisfied without relying on CASCADE.

BEGIN;

-- =========================================================================
-- 1. uuid-keyed tables, reverse dependency order.
--    A table listed here that has not been seeded yet is a harmless no-op.
-- =========================================================================
DO $$
DECLARE
    t text;
    research_id_pattern CONSTANT text := '00000000-0000-4%-b000-%';
    deleted bigint;
    total bigint := 0;
    tables CONSTANT text[] := ARRAY[
        -- Tier 4 — trails, children, fan-out
        'notification_recipients', 'notifications',
        'comment_mentions', 'comments',
        'job_application_workflows',
        -- Tier 3 — workflow bodies
        'equipment_management', 'customers',
        'onboarding_workflows',
        'job_applications', 'job_posts',
        'timesheet_workflows', 'payslip_workflow',
        'reimbursement_requests', 'expenses',
        'leave_requests',
        'task_team_members', 'tasks',
        -- Tier 2 — employee satellites
        'leave_entitlements_placeholder_skip',
        'contracts', 'employee_bank_account', 'employee_personal_particular',
        -- Tier 1 — foundation
        'task_projects', 'templates',
        'funding_sources', 'expense_categories',
        'user_whitelist',
        'company_roles', 'employees'
    ];
BEGIN
    FOREACH t IN ARRAY tables LOOP
        -- skip the marker used to keep the bigint tables out of this loop
        CONTINUE WHEN t = 'leave_entitlements_placeholder_skip';
        -- tolerate a table that does not exist yet on an older schema
        CONTINUE WHEN to_regclass('public.' || quote_ident(t)) IS NULL;

        EXECUTE format(
            'DELETE FROM public.%I WHERE id::text LIKE %L', t, research_id_pattern
        );
        GET DIAGNOSTICS deleted = ROW_COUNT;
        total := total + deleted;
        IF deleted > 0 THEN
            RAISE NOTICE 'teardown: % rows from %', deleted, t;
        END IF;
    END LOOP;
    RAISE NOTICE 'teardown: % uuid-keyed rows removed in total', total;
END $$;

-- =========================================================================
-- 2. The bigint-keyed table — scoped by the persona roster instead.
-- =========================================================================
DELETE FROM public.leave_entitlements
 WHERE employee_username IN (
    'charles','hannah','felix','sally','mark','ivan','steve','quinn',
    -- legacy — remove after the first post-migration teardown
    'kelvin','carmen','janice','marco','fiona','simon','priscilla',
    'angela','dennis','jason','crystal','natalie','raymond','vincent'
 );

COMMIT;

-- =========================================================================
-- 3. Audit — every count must be 0. A non-zero row here means a seed file
--    wrote outside the research id namespace; fix the seed, not the teardown.
-- =========================================================================
\echo '--- teardown audit (every count must be 0) ---'
SELECT 'employees'                    AS table_name, COUNT(*)::text AS remaining FROM public.employees
UNION ALL SELECT 'company_roles',       COUNT(*)::text FROM public.company_roles
UNION ALL SELECT 'user_whitelist',      COUNT(*)::text FROM public.user_whitelist
UNION ALL SELECT 'expense_categories',  COUNT(*)::text FROM public.expense_categories
UNION ALL SELECT 'funding_sources',     COUNT(*)::text FROM public.funding_sources
UNION ALL SELECT 'templates',           COUNT(*)::text FROM public.templates
UNION ALL SELECT 'task_projects',       COUNT(*)::text FROM public.task_projects
UNION ALL SELECT 'leave_entitlements',  COUNT(*)::text FROM public.leave_entitlements
UNION ALL SELECT 'tasks',               COUNT(*)::text FROM public.tasks;
