-- 008_onboarding.sql
--
-- Tier 3 — the onboarding workflow, from template selection to CEO sign-off.
--
-- Seeds:
--   * onboarding_workflows — 7 rows, ONE PER onboarding_status
--
-- Status set (exhaustive):
--   onboarding_status  template_selection, ceo_confirmation, talent_input,
--                      hr_review, ceo_signature, completed, cancelled
--
-- Narrative continuity: candidate `doris` was accepted in 007 §5, so the
-- onboarding for `doris` here is the one that reaches `completed` — the funnel
-- and the onboarding join up rather than being two unrelated islands. (`candy`,
-- the roster candidate, is still at interview_confirmed and has no onboarding.)
--
-- HR handler is always `hannah` and CEO always `charles`.
--
-- UUID namespace 00000000-0000-4008-b000-…

BEGIN;

-- =========================================================================
-- 1. Onboarding workflows — every status.
--    talent_submitted_at / sent_to_ceo_at are only set once the workflow has
--    passed the stage that produces them, so early-stage rows carry NULLs.
-- =========================================================================
INSERT INTO public.onboarding_workflows
    (id, talent_email, talent_username, hr_username, ceo_username, status,
     talent_submitted_at, sent_to_ceo_at, cancel_reason, is_active, created_at)
SELECT v.id::uuid, v.email, v.talent, v.hr, v.ceo, v.status::onboarding_status,
       v.submitted_at::timestamptz, v.sent_to_ceo_at::timestamptz, v.cancel_reason,
       v.is_active, v.created_at::timestamptz
FROM (VALUES
    ('00000000-0000-4008-b000-000000000001','gordon@candidate.invalid','gordon','hannah','charles','template_selection',
     NULL,NULL,NULL,true,'2026-08-03 02:00:00'),
    ('00000000-0000-4008-b000-000000000002','tracy@candidate.invalid','tracy','hannah','charles','ceo_confirmation',
     NULL,'2026-08-02 06:30:00',NULL,true,'2026-08-01 03:15:00'),
    ('00000000-0000-4008-b000-000000000003','alfred@candidate.invalid','alfred','hannah','charles','talent_input',
     NULL,'2026-07-28 04:00:00',NULL,true,'2026-07-27 07:45:00'),
    ('00000000-0000-4008-b000-000000000004','wendy@candidate.invalid','wendy','hannah','charles','hr_review',
     '2026-07-25 09:20:00','2026-07-22 03:00:00',NULL,true,'2026-07-20 02:30:00'),
    ('00000000-0000-4008-b000-000000000005','samuel@candidate.invalid','samuel','hannah','charles','ceo_signature',
     '2026-07-14 08:00:00','2026-07-10 02:15:00',NULL,true,'2026-07-08 06:00:00'),
    -- completed: doris, carried over from the accepted application in 007
    ('00000000-0000-4008-b000-000000000006','doris@candidate.invalid','doris','hannah','charles','completed',
     '2026-05-12 07:30:00','2026-05-08 02:00:00',NULL,true,'2026-05-05 03:00:00'),
    ('00000000-0000-4008-b000-000000000007','bruno@candidate.invalid','bruno','hannah','charles','cancelled',
     NULL,NULL,'Candidate withdrew before submitting their details — accepted another offer.',true,'2026-04-25 05:20:00')
) AS v(id, email, talent, hr, ceo, status, submitted_at, sent_to_ceo_at,
       cancel_reason, is_active, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.onboarding_workflows w WHERE w.id = v.id::uuid);

COMMIT;

\echo '--- 008 document workflows audit ---'
SELECT 'onboarding_workflows (want 7)'        AS check, COUNT(*)::text AS n FROM public.onboarding_workflows
UNION ALL SELECT 'distinct onboarding status (want 7)', COUNT(DISTINCT status)::text FROM public.onboarding_workflows;
