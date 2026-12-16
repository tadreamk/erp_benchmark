-- 001_personas.sql
--
-- Tier 1 foundation for the research synthetic dataset:
--   * 8 employees forming a 3-level Hong Kong SME org tree
--   * 5 company_roles rows (one per CompanyRoleEnum member; hannah holds two)
--   * user_whitelist grants across every endpoint of the kept features
--
-- THE PERSONA ROSTER — single source of truth. teardown.sql deletes by this
-- exact list; never add a persona here without adding it there in the same edit.
-- Each username starts with the letter of its role, so the name gives the position.
--
--   charles    CHAN Kar Lok Charles     Chief Executive Officer      (manager: none)
--   hannah     WONG Sze Man Hannah      HR Manager                   (manager: charles)
--   felix      LEE Chun Kit Felix       Finance Manager              (manager: charles)
--   sally      CHOW Ka Ho Sally         Head of Sales & Marketing    (manager: charles)
--   ivan       HO Chi Wai Ivan          Head of IT                   (manager: charles)
--   mark       KWOK Hiu Tung Mark       Sales & Marketing Executive  (manager: sally)   [zero whitelist grants]
--   steve      YIP Tsz Hin Steve        Software Engineer            (manager: ivan)
--   quinn      TAM Hoi Ying Quinn       QA Engineer                  (manager: ivan)
--   candy      SO Ka Yan Candy          --                           [NOT an employee — job candidate]
--
-- `candy` deliberately has NO employees row. Candy is a job applicant at the
-- interview_confirmed stage (007) and the only way to reach the "403 not
-- registered as an employee" branch in src/api/shared/auth.py::require_employee.
--
-- Conventions:
--   * UUID namespace 00000000-0000-4001-b000-… (4001 = this file, b = research).
--   * Idempotent — every statement guarded, safe to re-run.
--   * Emails use @synthetic.invalid — RFC 2606 reserved TLD, cannot receive mail,
--     so no seeded notification workflow can reach a real person.
--   * No `_t_` prefix anywhere: scripts/cleanup_test_rows.sql must not delete this.

BEGIN;

-- =========================================================================
-- 1. Employees — listed parents-first. charles has manager_username = NULL
--    (org-chart root). Two branches are three levels deep
--    (charles -> sally -> mark, charles -> ivan -> steve / quinn), which is
--    what makes the skip-level gap (manager_of is not transitive) reachable.
-- =========================================================================

INSERT INTO public.employees (id, username, work_email, preferred_name, manager_username, created_by, is_active)
SELECT v.id::uuid, v.username, v.work_email, v.preferred_name, v.manager_username, 'system', v.is_active
FROM (VALUES
    -- Level 1 — org root
    ('00000000-0000-4001-b000-000000000001', 'charles', 'charles@synthetic.invalid', 'CHAN Kar Lok Charles', NULL,      true),
    -- Level 2 — department heads (HR and Finance are one-person departments)
    ('00000000-0000-4001-b000-000000000002', 'hannah',  'hannah@synthetic.invalid',  'WONG Sze Man Hannah',  'charles', true),
    ('00000000-0000-4001-b000-000000000003', 'felix',   'felix@synthetic.invalid',   'LEE Chun Kit Felix',   'charles', true),
    ('00000000-0000-4001-b000-000000000004', 'ivan',    'ivan@synthetic.invalid',    'HO Chi Wai Ivan',      'charles', true),
    ('00000000-0000-4001-b000-000000000005', 'sally',   'sally@synthetic.invalid',   'CHOW Ka Ho Sally',     'charles', true),
    -- Level 3 — individual contributors
    ('00000000-0000-4001-b000-000000000006', 'mark',    'mark@synthetic.invalid',    'KWOK Hiu Tung Mark',   'sally',   true),
    ('00000000-0000-4001-b000-000000000009', 'steve',   'steve@synthetic.invalid',   'YIP Tsz Hin Steve',    'ivan',    true),
    ('00000000-0000-4001-b000-00000000000a', 'quinn',   'quinn@synthetic.invalid',   'TAM Hoi Ying Quinn',   'ivan',    true)
) AS v(id, username, work_email, preferred_name, manager_username, is_active)
WHERE NOT EXISTS (SELECT 1 FROM public.employees e WHERE e.username = v.username);

-- =========================================================================
-- 2. Company roles — exactly 5 rows, one per CompanyRoleEnum member.
--    uq_company_roles_active_role permits only one active holder per title,
--    but one person may hold several titles. hannah, the only HR person,
--    holds both head_of_hr and head_of_recruitment, as in a real SME. Tests of
--    those two paths must therefore check WHICH path fired (event or
--    notification type), not just who received it.
--    sally has no role row: CompanyRoleEnum has no sales title.
-- =========================================================================

INSERT INTO public.company_roles (id, username, role_title, is_active, created_by)
SELECT v.id::uuid, v.username, v.role_title, true, 'system'
FROM (VALUES
    ('00000000-0000-4001-b000-000000000101', 'charles', 'ceo'),
    ('00000000-0000-4001-b000-000000000102', 'hannah',  'head_of_hr'),
    ('00000000-0000-4001-b000-000000000103', 'hannah',  'head_of_recruitment'),
    ('00000000-0000-4001-b000-000000000104', 'felix',   'head_of_finance'),
    ('00000000-0000-4001-b000-000000000105', 'ivan',    'head_of_it')
) AS v(id, username, role_title)
WHERE NOT EXISTS (
    SELECT 1 FROM public.company_roles c
     WHERE c.role_title = v.role_title AND c.is_active = TRUE
);

-- =========================================================================
-- 3. Whitelist grants — the permission surface.
--
--    charles (CEO) gets EVERY endpoint: charles is the persona to register in the
--    main-website user store (the earlier org registered kelvin, so charles must be
--    registered before the UI can be walked), so this is the account that actually signs in and
--    walks the UI. Without a full grant most pages 403 before rendering.
--
--    The department heads get their own business area only. That asymmetry is
--    the point: it makes the 403 / filtered-list paths reachable without
--    inventing a throwaway user.
-- =========================================================================

-- 3a. charles — every endpoint of the features this dataset keeps.
--     ids are derived from the natural key (username + endpoint) via md5 so they
--     land in the research namespace deterministically, independent of insert
--     order — which is what lets teardown.sql use one id predicate for every
--     uuid-keyed table instead of a per-table username list.
INSERT INTO public.user_whitelist (id, erp_endpoint, username, created_by, is_active)
SELECT ('00000000-0000-4001-b000-' || substr(md5('charles' || v.endpoint), 1, 12))::uuid,
       v.endpoint, 'charles', 'system', true
FROM (VALUES
    ('bank-accounts'), ('comment-thread'), ('company-roles'), ('contracts'),
    ('customer-management'), ('employees'), ('equipment-management'),
    ('expense-management'), ('funding-sources'), ('job-applications'),
    ('job-posts'), ('leave-management'), ('librarian'), ('notification-settings'),
    ('onboarding'),
    ('payslip'), ('personal-particulars'), ('document-templates'),
    ('reimbursement'), ('task-projects'), ('timesheet'), ('whitelist')
) AS v(endpoint)
WHERE NOT EXISTS (
    SELECT 1 FROM public.user_whitelist w
     WHERE w.username = 'charles' AND w.erp_endpoint = v.endpoint AND w.is_active = TRUE
);

-- 3b. Department heads — scoped grants matching their remit.
INSERT INTO public.user_whitelist (id, erp_endpoint, username, created_by, is_active)
SELECT ('00000000-0000-4001-b000-' || substr(md5(v.username || v.endpoint), 1, 12))::uuid,
       v.endpoint, v.username, 'system', true
FROM (VALUES
    -- hannah — HR and recruitment remit (one-person HR department)
    ('leave-management', 'hannah'), ('onboarding', 'hannah'),
    ('employees', 'hannah'), ('personal-particulars', 'hannah'),
    ('contracts', 'hannah'), ('document-templates', 'hannah'),
    ('job-posts', 'hannah'), ('job-applications', 'hannah'),
    ('comment-thread', 'hannah'),
    -- felix — finance and payroll remit (one-person Finance department)
    ('bank-accounts', 'felix'), ('funding-sources', 'felix'), ('expense-management', 'felix'),
    ('reimbursement', 'felix'), ('payslip', 'felix'),
    ('timesheet', 'felix'), ('comment-thread', 'felix'),
    -- sally — sales and marketing remit
    ('customer-management', 'sally'), ('comment-thread', 'sally'),
    -- ivan — IT remit
    ('equipment-management', 'ivan'), ('librarian', 'ivan'),
    ('comment-thread', 'ivan'),
    -- individual contributors — minimal grants
    ('comment-thread', 'steve'), ('comment-thread', 'quinn')
    -- mark deliberately gets NOTHING: a junior sales hire needs no back-office
    -- route, and it makes mark the zero-permission persona. Every
    -- whitelist-gated route 403s for mark.
) AS v(endpoint, username)
WHERE NOT EXISTS (
    SELECT 1 FROM public.user_whitelist w
     WHERE w.username = v.username AND w.erp_endpoint = v.endpoint AND w.is_active = TRUE
);

COMMIT;

\echo '--- 001 personas audit ---'
SELECT 'employees total (want 8)'           AS check, COUNT(*)::text AS n FROM public.employees
UNION ALL
SELECT 'employees active (want 8)',         COUNT(*)::text FROM public.employees WHERE is_active
UNION ALL
SELECT 'org root, manager NULL (want 1)',   COUNT(*)::text FROM public.employees WHERE manager_username IS NULL
UNION ALL
SELECT 'candy absent from employees (want 0)', COUNT(*)::text FROM public.employees WHERE username = 'candy'
UNION ALL
SELECT 'company_roles active (want 5)',     COUNT(*)::text FROM public.company_roles WHERE is_active
UNION ALL
SELECT 'hannah role rows (want 2)',         COUNT(*)::text FROM public.company_roles WHERE username = 'hannah' AND is_active
UNION ALL
SELECT 'charles whitelist rows (want 22)',  COUNT(*)::text FROM public.user_whitelist WHERE username = 'charles' AND is_active
UNION ALL
SELECT 'mark whitelist rows (want 0)',      COUNT(*)::text FROM public.user_whitelist WHERE username = 'mark';
