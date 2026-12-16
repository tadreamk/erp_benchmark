-- 012_comments_notifications.sql
--
-- Tier 4 — the cross-cutting layer that hangs off everything seeded before it.
--
-- Seeds:
--   * comments                — threads across 5 distinct entity_type values,
--                               with and without file attachments
--   * comment_mentions        — @-mentions inside those comments
--   * notifications           — 30 rows, deliberately over the pagination
--                               threshold (see below)
--   * notification_recipients — read / unread / dismissed fan-out
--
-- PAGINATION VOLUME lives here. §4 of the plan calls for one list with >25
-- rows so the pager is reachable; notifications is the cheapest place to put
-- it, because the rows are small and every one of them is legitimately
-- distinct (one per workflow transition seeded in 004-009, plus a bulk
-- tail of mentions on one task thread).
--
-- entity_type values used (5): leave_request, task, expense, reimbursement,
--   job_application_workflow.
-- Every entity_id below points at a row that actually exists, so opening a
-- comment thread from its parent record resolves rather than 404s.
--
-- UUID namespace 00000000-0000-4012-b000-…

BEGIN;

-- =========================================================================
-- 1. Comments — one populated thread per commentable entity type.
-- =========================================================================
INSERT INTO public.comments
    (id, entity_type, entity_id, content, author_username, file_urls,
     is_active, created_by, created_at)
SELECT v.id::uuid, v.entity_type, v.entity_id::uuid, v.content, v.author,
       v.file_urls::jsonb, v.is_active, v.author, v.created_at::timestamptz
FROM (VALUES
    -- leave_request: the rejected no-pay request from 005
    ('00000000-0000-4012-b000-000000000001','leave_request','00000000-0000-4005-b000-000000000005',
     'Rejecting this one — that week overlaps the autumn product campaign launch and we need you on it. Could you re-submit for November?','sally','[]',true,'2026-07-30 07:46:00'),
    ('00000000-0000-4012-b000-000000000002','leave_request','00000000-0000-4005-b000-000000000005',
     'Understood. I will re-submit for the first week of November.','mark','[]',true,'2026-07-30 08:20:00'),

    -- task: the blocked vendor questionnaire
    ('00000000-0000-4012-b000-000000000007','task','00000000-0000-4004-b000-000000000104',
     'Still no SOC 2 report from the vendor. Chased twice. Suggest we escalate or drop them from the shortlist.','ivan','[]',true,'2026-07-28 02:00:00'),
    ('00000000-0000-4012-b000-000000000008','task','00000000-0000-4004-b000-000000000104',
     'Give them until Friday, then drop them. We cannot hold the review open indefinitely.','charles','[]',true,'2026-07-28 03:30:00'),

    -- expense: the multi-source analytics licence, with an attachment
    ('00000000-0000-4012-b000-000000000009','expense','00000000-0000-4006-b000-000000000002',
     'Split is 60k against the ITF grant and 36k against the Harbour sponsorship. Both have headroom. Allocation sheet attached.','felix',
     '["https://storage.synthetic.invalid/comments/analytics-licence-split.xlsx"]',true,'2026-07-22 07:00:00'),

    -- reimbursement: the CEO-escalated server part
    ('00000000-0000-4012-b000-00000000000a','reimbursement','00000000-0000-4006-b000-000000000105',
     'Approving. Out-of-hours purchase was the right call — the build pipeline was down.','charles','[]',true,'2026-07-27 01:00:00'),

    -- job_application_workflow: the interview-proposed candidate
    ('00000000-0000-4012-b000-00000000000c','job_application_workflow','00000000-0000-4007-b000-000000000305',
     'Strongest submission we have had for this post. Worth moving quickly — he is interviewing elsewhere.','ivan','[]',true,'2026-07-12 04:00:00'),

    -- deactivated comment, so the soft-delete filter has something to hide
    ('00000000-0000-4012-b000-00000000000d','task','00000000-0000-4004-b000-000000000103',
     'Posted on the wrong task — deleted.','quinn','[]',false,'2026-07-25 05:00:00')
) AS v(id, entity_type, entity_id, content, author, file_urls, is_active, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.comments c WHERE c.id = v.id::uuid);

-- The soft-deleted comment records who deleted it and when, as the app does.
UPDATE public.comments SET updated_by = 'quinn', updated_at = '2026-07-25 05:10:00'
 WHERE id = '00000000-0000-4012-b000-00000000000d' AND updated_at IS NULL;

-- =========================================================================
-- 2. Comment mentions.
-- =========================================================================
INSERT INTO public.comment_mentions (id, comment_id, mentioned_username, created_at)
SELECT ('00000000-0000-4012-b000-' || substr(md5(v.comment_id || v.username), 1, 12))::uuid,
       v.comment_id::uuid, v.username, v.created_at::timestamptz
FROM (VALUES
    -- every mention names someone other than the comment's author
    ('00000000-0000-4012-b000-000000000001','mark',   '2026-07-30 07:46:00'),
    ('00000000-0000-4012-b000-000000000007','charles','2026-07-28 02:00:00'),
    ('00000000-0000-4012-b000-000000000009','charles','2026-07-22 07:00:00'),
    ('00000000-0000-4012-b000-00000000000c','hannah', '2026-07-12 04:00:00')
) AS v(comment_id, username, created_at)
WHERE NOT EXISTS (
    SELECT 1 FROM public.comment_mentions m
     WHERE m.comment_id = v.comment_id::uuid AND m.mentioned_username = v.username
);

-- =========================================================================
-- 3. Notifications — 30 rows, one per meaningful workflow transition seeded
--    earlier. This is the >25-row list that makes pagination reachable.
--    generate_series builds the bulk tail; the leading rows are hand-written
--    so the top of the list reads as real activity rather than filler.
-- =========================================================================
INSERT INTO public.notifications
    (id, notification_type, entity_type, entity_id, title, message, extra_data, created_by, created_at)
SELECT v.id::uuid, v.notif_type, v.entity_type, v.entity_id::uuid, v.title,
       v.message, '{}'::jsonb, v.created_by, v.created_at::timestamptz
FROM (VALUES
    ('00000000-0000-4012-b000-000000000101','leave_submitted','leave_request','00000000-0000-4005-b000-000000000001',
     'Leave request submitted','WONG Sze Man Hannah submitted an annual leave request for 14-18 September.','hannah','2026-08-01 03:00:00'),
    ('00000000-0000-4012-b000-000000000102','leave_submitted','leave_request','00000000-0000-4005-b000-000000000002',
     'Leave request submitted','YIP Tsz Hin Steve submitted a sick leave request for 3 August.','steve','2026-08-03 01:15:00'),
    ('00000000-0000-4012-b000-000000000103','leave_submitted','leave_request','00000000-0000-4005-b000-000000000008',
     'Leave request submitted','CHOW Ka Ho Sally submitted a maternity leave request.','sally','2026-08-02 05:00:00'),
    ('00000000-0000-4012-b000-000000000109','expense_pending_approval','expense','00000000-0000-4006-b000-000000000002',
     'Expense awaiting approval','Annual analytics platform licence (HKD 96,000.00) needs CEO approval.','felix','2026-07-22 06:40:00'),
    ('00000000-0000-4012-b000-00000000010a','expense_approved','expense','00000000-0000-4006-b000-000000000003',
     'Expense approved','Server hardware refresh (HKD 142,500.00) was approved.','charles','2026-06-18 08:00:00'),
    ('00000000-0000-4012-b000-00000000010d','job_application_submitted','job_application_workflow','00000000-0000-4007-b000-000000000301',
     'New job application','LAM Chi Keung Gordon applied for Senior Backend Engineer.','hannah','2026-08-02 02:30:00'),
    ('00000000-0000-4012-b000-00000000010e','job_application_exercise_scored','job_application_workflow','00000000-0000-4007-b000-000000000305',
     'Exercise scored','CHU Tin Lok Samuel scored 85 on "Backend: rate-limited API".','ivan','2026-07-12 03:30:00'),
    ('00000000-0000-4012-b000-00000000010f','job_application_interview_confirmed','job_application_workflow','00000000-0000-4007-b000-000000000306',
     'Interview confirmed','SO Ka Yan Candy confirmed 7 August at 15:00.','hannah','2026-08-01 02:00:00'),
    ('00000000-0000-4012-b000-000000000110','equipment_assigned','equipment','00000000-0000-4009-b000-000000000601',
     'Equipment assigned','A MacBook Pro 14" M4 has been assigned to you.','ivan','2026-06-01 02:00:00'),
    ('00000000-0000-4012-b000-000000000111','equipment_renewal_due','equipment','00000000-0000-4009-b000-000000000609',
     'Licence renewal due','The analytics platform site licence renews on 1 January 2027.','ivan','2026-07-01 01:00:00'),
    ('00000000-0000-4012-b000-000000000114','onboarding_ceo_confirmed','onboarding_workflow','00000000-0000-4008-b000-000000000006',
     'Onboarding confirmed','YEUNG Sum Yu Doris''s onboarding pack was confirmed by the CEO.','charles','2026-05-10 03:00:00'),
    ('00000000-0000-4012-b000-000000000115','onboarding_cancelled','onboarding_workflow','00000000-0000-4008-b000-000000000007',
     'Onboarding cancelled','HUI Ka Wai Bruno''s onboarding was cancelled — candidate withdrew.','hannah','2026-04-25 05:20:00')
) AS v(id, notif_type, entity_type, entity_id, title, message, created_by, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.notifications n WHERE n.id = v.id::uuid);

-- Bulk tail — 18 further comment_mention notifications on the same task thread,
-- taking the list to 30 rows so a 25-per-page list has a real second page.
INSERT INTO public.notifications
    (id, notification_type, entity_type, entity_id, title, message, extra_data, created_by, created_at)
SELECT ('00000000-0000-4012-b000-0000000002' || lpad(g::text, 2, '0'))::uuid,
       'comment_mention', 'task', '00000000-0000-4004-b000-000000000103',
       'You were mentioned in a comment',
       'You were mentioned in the "Rebuild the customer dashboard" thread (update ' || g || ' of 18).',
       '{}'::jsonb, 'steve',
       (TIMESTAMPTZ '2026-07-21 02:00:00' + (g || ' hours')::interval)
FROM generate_series(1, 18) AS g
WHERE NOT EXISTS (
    SELECT 1 FROM public.notifications n
     WHERE n.id = ('00000000-0000-4012-b000-0000000002' || lpad(g::text, 2, '0'))::uuid
);

-- =========================================================================
-- 4. Notification recipients — read, unread, and dismissed.
--    Every notification fans out to at least one recipient; the leave and
--    event notifications fan out to several.
-- =========================================================================
INSERT INTO public.notification_recipients
    (id, notification_id, username, is_read, read_at, is_dismissed, created_at)
SELECT ('00000000-0000-4012-b000-' || substr(md5(v.notification_id || v.username), 1, 12))::uuid,
       v.notification_id::uuid, v.username, v.is_read, v.read_at::timestamptz,
       v.is_dismissed, v.created_at::timestamptz
FROM (VALUES
    -- HR now has one person (hannah). Where two old HR recipients shared a
    -- notification (010d), the second copy goes to someone else rather
    -- than collapsing onto hannah — the (notification_id, username) guard
    -- would otherwise drop it and the recipient/unread counts would fall.
    ('00000000-0000-4012-b000-000000000101','charles', true, '2026-08-01 06:00:00', false,'2026-08-01 03:00:00'),
    ('00000000-0000-4012-b000-000000000102','ivan',    false,NULL,                  false,'2026-08-03 01:15:00'),
    ('00000000-0000-4012-b000-000000000103','charles', false,NULL,                  false,'2026-08-02 05:00:00'),
    ('00000000-0000-4012-b000-000000000109','charles', true, '2026-07-23 01:00:00', false,'2026-07-22 06:40:00'),
    ('00000000-0000-4012-b000-00000000010a','ivan',    true, '2026-06-19 02:00:00', false,'2026-06-18 08:00:00'),
    ('00000000-0000-4012-b000-00000000010d','hannah',  true, '2026-08-02 03:00:00', false,'2026-08-02 02:30:00'),
    ('00000000-0000-4012-b000-00000000010d','ivan',    false,NULL,                  false,'2026-08-02 02:30:00'),
    ('00000000-0000-4012-b000-00000000010e','hannah',  false,NULL,                  false,'2026-07-12 03:30:00'),
    ('00000000-0000-4012-b000-00000000010f','sally',   true, '2026-08-01 03:00:00', false,'2026-08-01 02:00:00'),
    -- dismissed after being read, and dismissed without being read
    ('00000000-0000-4012-b000-000000000110','steve',   true, '2026-06-01 06:00:00', true, '2026-06-01 02:00:00'),
    ('00000000-0000-4012-b000-000000000111','felix',   false,NULL,                  true, '2026-07-01 01:00:00'),
    ('00000000-0000-4012-b000-000000000114','hannah',  true, '2026-05-10 04:00:00', false,'2026-05-10 03:00:00'),
    ('00000000-0000-4012-b000-000000000115','charles', true, '2026-04-25 06:00:00', false,'2026-04-25 05:20:00')
) AS v(notification_id, username, is_read, read_at, is_dismissed, created_at)
WHERE NOT EXISTS (
    SELECT 1 FROM public.notification_recipients r
     WHERE r.notification_id = v.notification_id::uuid AND r.username = v.username
);

-- The 18 bulk notifications all land on quinn, unread — this is what puts a
-- double-digit count on the unread badge.
INSERT INTO public.notification_recipients
    (id, notification_id, username, is_read, read_at, is_dismissed, created_at)
SELECT ('00000000-0000-4012-b000-' || substr(md5('bulk' || g::text), 1, 12))::uuid,
       ('00000000-0000-4012-b000-0000000002' || lpad(g::text, 2, '0'))::uuid,
       'quinn', false, NULL, false,
       (TIMESTAMPTZ '2026-07-21 02:00:00' + (g || ' hours')::interval)
FROM generate_series(1, 18) AS g
WHERE NOT EXISTS (
    SELECT 1 FROM public.notification_recipients r
     WHERE r.notification_id = ('00000000-0000-4012-b000-0000000002' || lpad(g::text, 2, '0'))::uuid
       AND r.username = 'quinn'
);

COMMIT;

\echo '--- 012 comments + notifications audit ---'
SELECT 'comments (want 8)'                   AS check, COUNT(*)::text AS n FROM public.comments
UNION ALL SELECT 'distinct entity_type (want 5)',      COUNT(DISTINCT entity_type)::text FROM public.comments
UNION ALL SELECT 'comments w/ files (want 1)',         COUNT(*)::text FROM public.comments WHERE jsonb_array_length(file_urls) > 0
UNION ALL SELECT 'comment_mentions (want 4)',          COUNT(*)::text FROM public.comment_mentions
UNION ALL SELECT 'notifications (want 30)',            COUNT(*)::text FROM public.notifications
UNION ALL SELECT 'notification_recipients (want 31)',  COUNT(*)::text FROM public.notification_recipients
UNION ALL SELECT 'unread recipients (want 23)',        COUNT(*)::text FROM public.notification_recipients WHERE NOT is_read
UNION ALL SELECT 'dismissed recipients (want 2)',      COUNT(*)::text FROM public.notification_recipients WHERE is_dismissed;
