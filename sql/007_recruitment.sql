-- 007_recruitment.sql
--
-- Tier 3 — Job Posts and the Job Application funnel.
--
-- Seeds:
--   * job_posts                  — 6 rows: every job_type (4) and every
--                                  status (draft / published / closed)
--   * job_applications           — 10 candidate submissions
--   * job_application_workflows  — 10 rows, ONE PER ApplicationStatusEnum
--                                  member, each carrying the field set its
--                                  stage implies
--
-- ApplicationStatusEnum coverage (all 10):
--   submitted, exercise_assigned, exercise_submitted, exercise_scored,
--   interview_proposed, interview_confirmed, interview_finished,
--   accepted, rejected, archived
--
-- CANDIDATE USERNAMES — a deliberate extension of the §1 roster.
-- `candy` is the roster's candidate persona and owns the `interview_confirmed`
-- row (applied, interview booked, not yet hired). `doris` owns the `accepted`
-- row (the end-to-end happy path that continues into onboarding in 008). A
-- funnel with ten distinct stages needs ten distinct candidates to be legible,
-- so nine more candidate usernames appear here:
--
--   candy, gordon, tracy, alfred, wendy, samuel, doris, terence, karen, bruno
--
-- (`terence` is deliberately not `felix`: that username belongs to the Finance
-- Manager in 001.)
--
-- NONE of them has an `employees` row — job_applications.username carries no
-- FK, which is exactly how a candidate exists before being hired. They are
-- removed by teardown.sql via the uuid-namespace rule like every other
-- row here, so they need no roster entry of their own.
--
-- JSONB shapes:
--   content_by_lang         {"en":{title,slogan,about_us,description,
--                            responsibilities[],requirements[],benefits[],
--                            preferred_qualifications[]},"zh":null,"zh-TW":null}
--   job_application_ids     ["<application uuid>", …]
--   interview_slots_proposed["2026-08-12T10:00:00", …]
--   interviewers            [{"username":"hannah","name":"WONG Sze Man Hannah"}]
--
-- UUID namespace 00000000-0000-4007-b000-…

BEGIN;

-- =========================================================================
-- 1. Job posts — every job_type, every status.
--    The `zh` / `zh-TW` slots are populated on one post so the language-tab
--    switch has real content on at least one row, and left null elsewhere
--    (both are optional at the schema layer).
-- =========================================================================
INSERT INTO public.job_posts
    (id, title, department, job_type, location, experience_years,
     application_deadline, content_by_lang, status, published_at, closed_at,
     is_active, created_by, created_at)
SELECT v.id::uuid, v.title, v.department, v.job_type, v.location,
       v.experience_years, v.deadline::date, v.content::jsonb, v.status,
       v.published_at::timestamptz, v.closed_at::timestamptz, v.is_active,
       v.created_by, v.created_at::timestamptz
FROM (VALUES
    -- published · full_time · trilingual content
    ('00000000-0000-4007-b000-000000000001','Senior Backend Engineer','Information Technology','full_time','Quarry Bay, Hong Kong',5,'2026-09-30',
     '{"en":{"title":"Senior Backend Engineer","slogan":"Build the systems the whole company runs on.","about_us":"We are a Hong Kong technology team building internal platforms used across every department.","description":"You will own backend services end to end — design, build, operate — working closely with the product and QA teams.","responsibilities":["Design and build backend services","Own service reliability and on-call","Mentor engineers across the team"],"requirements":["5+ years backend experience","Strong SQL and relational modelling","Experience operating production services"],"benefits":["Medical and dental cover","20 days annual leave","Annual learning budget"],"preferred_qualifications":["Experience with Python and FastAPI","Exposure to data pipelines"]},
       "zh":{"title":"高級後端工程師","slogan":"建立全公司運作的核心系統。","about_us":"我們是香港的技術團隊，為各部門建立內部平台。","description":"你將全權負責後端服務的設計、開發及營運。","responsibilities":["設計及開發後端服務","負責服務穩定性","指導團隊工程師"],"requirements":["五年以上後端經驗","扎實的 SQL 及關聯式建模能力","具生產環境營運經驗"],"benefits":["醫療及牙科保障","二十天年假","每年進修津貼"],"preferred_qualifications":["熟悉 Python 及 FastAPI","接觸過數據管道"]},
       "zh-TW":{"title":"資深後端工程師","slogan":"打造全公司運作的核心系統。","about_us":"我們是香港的技術團隊，為各部門打造內部平台。","description":"你將完整負責後端服務的設計、開發與維運。","responsibilities":["設計與開發後端服務","負責服務穩定性","指導團隊工程師"],"requirements":["五年以上後端經驗","扎實的 SQL 與關聯式建模能力","具生產環境維運經驗"],"benefits":["醫療與牙科保障","二十天年假","每年進修預算"],"preferred_qualifications":["熟悉 Python 與 FastAPI","接觸過資料管道"]}}',
     'published','2026-06-15 02:00:00',NULL,true,'hannah','2026-06-10 07:30:00'),

    -- published · full_time · English only
    ('00000000-0000-4007-b000-000000000002','Quality Assurance Engineer','Information Technology','full_time','Quarry Bay, Hong Kong',3,'2026-10-15',
     '{"en":{"title":"Quality Assurance Engineer","slogan":"Catch it before the customer does.","about_us":"A small, senior engineering team with a strong testing culture.","description":"Own the automated test suite and the release quality bar.","responsibilities":["Design and maintain automated tests","Triage and reproduce defects","Own release sign-off"],"requirements":["3+ years in QA or test engineering","Comfortable reading and writing code"],"benefits":["Medical cover","Flexible hybrid working"],"preferred_qualifications":["Experience with Playwright or similar"]},"zh":null,"zh-TW":null}',
     'published','2026-07-01 03:00:00',NULL,true,'hannah','2026-06-28 09:00:00'),

    -- published · intern · Sales & Marketing, so created by sally rather than HR
    ('00000000-0000-4007-b000-000000000003','Marketing Intern','Sales & Marketing','intern','Quarry Bay, Hong Kong',0,'2026-08-31',
     '{"en":{"title":"Marketing Intern","slogan":"Learn how a real marketing function runs.","about_us":"A hands-on internship with genuine ownership from week one.","description":"Support campaign delivery, content production and event logistics.","responsibilities":["Draft social and email content","Support event logistics","Track campaign metrics"],"requirements":["Currently enrolled in a degree programme","Strong written English and Chinese"],"benefits":["Monthly stipend","Mentorship from the marketing lead"],"preferred_qualifications":[]},"zh":null,"zh-TW":null}',
     'published','2026-05-20 01:30:00',NULL,true,'sally','2026-05-18 06:00:00'),

    -- published · contractor
    ('00000000-0000-4007-b000-000000000004','Recruitment Associate (Contract)','Human Resources','contractor','Quarry Bay, Hong Kong',2,'2026-09-15',
     '{"en":{"title":"Recruitment Associate (Contract)","slogan":"Twelve-month contract, real hiring impact.","about_us":"Our recruitment function is small and fast-moving.","description":"Run candidate sourcing and screening for the engineering pipeline.","responsibilities":["Source and screen candidates","Coordinate interview scheduling","Maintain the candidate pipeline"],"requirements":["2+ years in recruitment","Experience with technical hiring"],"benefits":["Hourly rate above market","Hybrid working"],"preferred_qualifications":["Agency and in-house mix"]},"zh":null,"zh-TW":null}',
     'published','2026-04-10 02:15:00',NULL,true,'hannah','2026-04-08 08:00:00'),

    -- draft · part_time · never published, so published_at is NULL
    ('00000000-0000-4007-b000-000000000005','Part-time Bookkeeper','Finance','part_time','Quarry Bay, Hong Kong',2,NULL,
     '{"en":{"title":"Part-time Bookkeeper","slogan":"","about_us":"","description":"Draft posting — scope and headcount still under discussion with Finance.","responsibilities":[],"requirements":[],"benefits":[],"preferred_qualifications":[]},"zh":null,"zh-TW":null}',
     'draft',NULL,NULL,true,'hannah','2026-07-25 04:40:00'),

    -- closed · full_time · filled, so both published_at and closed_at are set
    ('00000000-0000-4007-b000-000000000006','Financial Analyst','Finance','full_time','Quarry Bay, Hong Kong',4,'2026-03-31',
     '{"en":{"title":"Financial Analyst","slogan":"Turn numbers into decisions.","about_us":"A finance team that sits close to the business.","description":"Own management reporting and the annual budget cycle.","responsibilities":["Prepare management reporting","Support the budget cycle"],"requirements":["4+ years in financial analysis","Qualified or part-qualified accountant"],"benefits":["Medical cover","Study support"],"preferred_qualifications":[]},"zh":null,"zh-TW":null}',
     'closed','2026-02-01 02:00:00','2026-04-15 09:00:00',true,'hannah','2026-01-28 03:20:00')
) AS v(id, title, department, job_type, location, experience_years, deadline,
       content, status, published_at, closed_at, is_active, created_by, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.job_posts p WHERE p.id = v.id::uuid);

-- =========================================================================
-- 2. Job applications — the candidate submissions behind each workflow.
-- =========================================================================
INSERT INTO public.job_applications
    (id, job_post_id, username, family_name, given_name, email, phone,
     linkedin_url, portfolio_url, resume_url, cover_letter, additional_info, created_at)
SELECT v.id::uuid, v.job_post_id::uuid, v.username, v.family_name, v.given_name,
       v.email, v.phone, v.linkedin, v.portfolio, v.resume, v.cover_letter,
       v.additional, v.created_at::timestamptz
FROM (VALUES
    ('00000000-0000-4007-b000-000000000201','00000000-0000-4007-b000-000000000001','gordon','LAM','Chi Keung','gordon@candidate.invalid','+852 6200 0001',
     'https://linkedin.invalid/in/gordon-lam',NULL,'https://storage.synthetic.invalid/cv/gordon-lam.pdf',
     'Six years building payment backends. I am drawn to internal platform work because the feedback loop with users is immediate.',NULL,'2026-08-02 02:30:00'),
    ('00000000-0000-4007-b000-000000000202','00000000-0000-4007-b000-000000000001','tracy','SIU','Wing Sze','tracy@candidate.invalid','+852 6200 0002',
     NULL,'https://portfolio.invalid/tracysiu','https://storage.synthetic.invalid/cv/tracy-siu.pdf',
     'Backend engineer with a strong data modelling background. Attached a write-up of a schema migration I led last year.','Available at four weeks notice.','2026-07-28 06:15:00'),
    ('00000000-0000-4007-b000-000000000203','00000000-0000-4007-b000-000000000002','alfred','POON','Ka Chun','alfred@candidate.invalid','+852 6200 0003',
     'https://linkedin.invalid/in/alfred-poon',NULL,'https://storage.synthetic.invalid/cv/alfred-poon.pdf',
     'QA engineer, four years, mostly in fintech. I care about tests that fail for one reason only.',NULL,'2026-07-20 03:45:00'),
    ('00000000-0000-4007-b000-000000000204','00000000-0000-4007-b000-000000000002','wendy','MAK','Hoi Kiu','wendy@candidate.invalid','+852 6200 0004',
     NULL,NULL,'https://storage.synthetic.invalid/cv/wendy-mak.pdf',
     'Coming from manual QA and moving into automation. I have been building my own Playwright suite in the evenings.',NULL,'2026-07-22 08:00:00'),
    ('00000000-0000-4007-b000-000000000205','00000000-0000-4007-b000-000000000001','samuel','CHU','Tin Lok','samuel@candidate.invalid','+852 6200 0005',
     'https://linkedin.invalid/in/samuel-chu',NULL,'https://storage.synthetic.invalid/cv/samuel-chu.pdf',
     'Eight years backend, last three as a tech lead. Looking for a role with more hands-on time.',NULL,'2026-07-05 01:20:00'),
    -- candy: the roster candidate persona, interview booked but not hired
    ('00000000-0000-4007-b000-000000000206','00000000-0000-4007-b000-000000000003','candy','SO','Ka Yan','candy@candidate.invalid','+852 6200 0006',
     NULL,'https://portfolio.invalid/candyso','https://storage.synthetic.invalid/cv/candy-so.pdf',
     'Final-year marketing student. I ran the student union social accounts for two years.',NULL,'2026-06-30 07:10:00'),
    ('00000000-0000-4007-b000-000000000207','00000000-0000-4007-b000-000000000001','terence','TSUI','Ho Nam','terence@candidate.invalid','+852 6200 0007',
     NULL,NULL,'https://storage.synthetic.invalid/cv/terence-tsui.pdf',
     'Backend developer with a systems background. Interested in the reliability side of the role.',NULL,'2026-06-18 04:50:00'),
    ('00000000-0000-4007-b000-000000000208','00000000-0000-4007-b000-000000000002','karen','FUNG','Lai Yee','karen@candidate.invalid','+852 6200 0008',
     'https://linkedin.invalid/in/karen-fung',NULL,'https://storage.synthetic.invalid/cv/karen-fung.pdf',
     'QA lead, six years. I would want to talk about how release sign-off works here before committing.',NULL,'2026-06-02 09:30:00'),
    ('00000000-0000-4007-b000-000000000209','00000000-0000-4007-b000-000000000004','bruno','HUI','Ka Wai','bruno@candidate.invalid','+852 6200 0009',
     NULL,NULL,'https://storage.synthetic.invalid/cv/bruno-hui.pdf',
     'Recruitment associate, agency background, moving in-house.',NULL,'2026-04-20 02:00:00'),
    -- doris: the one who gets hired
    ('00000000-0000-4007-b000-00000000020a','00000000-0000-4007-b000-000000000004','doris','YEUNG','Sum Yu','doris@candidate.invalid','+852 6200 0010',
     'https://linkedin.invalid/in/doris-yeung','https://portfolio.invalid/dorisyeung','https://storage.synthetic.invalid/cv/doris-yeung.pdf',
     'Three years in technical recruitment. I have run the full cycle from sourcing to offer for engineering roles.','Available immediately.','2026-04-18 05:25:00')
) AS v(id, job_post_id, username, family_name, given_name, email, phone,
       linkedin, portfolio, resume, cover_letter, additional, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.job_applications a WHERE a.id = v.id::uuid);

-- =========================================================================
-- 3. Workflows — one per ApplicationStatusEnum member, each carrying only the
--    fields its stage implies. A `submitted` row has no exercise; a
--    `interview_finished` row has scores for both exercise and interview; an
--    `accepted` row additionally carries accepted_job_post_id + decision
--    fields; `rejected` carries a rejection_reason.
-- =========================================================================
INSERT INTO public.job_application_workflows
    (id, job_application_ids, username, status, exercise_github_url,
     exercise_report_url, exercise_score, exercise_scored_by, exercise_scored_at,
     interview_slots_proposed, interview_slot_final, interview_url, interview_score,
     interview_scored_by, interview_scored_at, interviewers, accepted_job_post_id,
     bookmark, final_decision_by, final_decision_at, rejection_reason, created_at)
SELECT v.id::uuid, v.app_ids::jsonb, v.username, v.status,
       v.github_url, v.report_url, v.exercise_score, v.exercise_scored_by,
       v.exercise_scored_at::timestamptz, v.slots::jsonb, v.slot_final, v.interview_url,
       v.interview_score, v.interview_scored_by, v.interview_scored_at::timestamptz,
       v.interviewers::jsonb, v.accepted_post::uuid, v.bookmark, v.decision_by,
       v.decision_at::timestamptz, v.rejection_reason, v.created_at::timestamptz
FROM (VALUES
    -- 1. submitted — nothing but the application itself
    ('00000000-0000-4007-b000-000000000301','["00000000-0000-4007-b000-000000000201"]','gordon','submitted',
     NULL,NULL,NULL,NULL,NULL,'[]',NULL,NULL,NULL,NULL,NULL,'[]',NULL,false,NULL,NULL,NULL,'2026-08-02 02:30:00'),

    -- 2. exercise_assigned — exercise issued, nothing returned yet
    ('00000000-0000-4007-b000-000000000302','["00000000-0000-4007-b000-000000000202"]','tracy','exercise_assigned',
     NULL,NULL,NULL,NULL,NULL,'[]',NULL,NULL,NULL,NULL,NULL,'[]',NULL,true,NULL,NULL,NULL,'2026-07-28 06:15:00'),

    -- 3. exercise_submitted — candidate returned work, not yet scored
    ('00000000-0000-4007-b000-000000000303','["00000000-0000-4007-b000-000000000203"]','alfred','exercise_submitted',
     'https://github.invalid/alfred-poon/qa-test-plan',
     'https://storage.synthetic.invalid/exercise/alfred-report.pdf',NULL,NULL,NULL,'[]',NULL,NULL,NULL,NULL,NULL,'[]',NULL,false,NULL,NULL,NULL,'2026-07-20 03:45:00'),

    -- 4. exercise_scored — scored, awaiting the interview decision
    ('00000000-0000-4007-b000-000000000304','["00000000-0000-4007-b000-000000000204"]','wendy','exercise_scored',
     'https://github.invalid/wendy-mak/booking-tests',
     'https://storage.synthetic.invalid/exercise/wendy-report.pdf',68,'quinn','2026-07-27 06:00:00',
     '[]',NULL,NULL,NULL,NULL,NULL,'[]',NULL,false,NULL,NULL,NULL,'2026-07-22 08:00:00'),

    -- 5. interview_proposed — three slots offered, none picked yet
    ('00000000-0000-4007-b000-000000000305','["00000000-0000-4007-b000-000000000205"]','samuel','interview_proposed',
     'https://github.invalid/samuel-chu/rate-limiter',
     'https://storage.synthetic.invalid/exercise/samuel-report.pdf',85,'ivan','2026-07-12 03:30:00',
     '["2026-08-10T10:00:00","2026-08-11T14:00:00","2026-08-12T16:00:00"]',NULL,NULL,NULL,NULL,NULL,
     '[{"username":"ivan","name":"HO Chi Wai Ivan"},{"username":"hannah","name":"WONG Sze Man Hannah"}]',
     NULL,true,NULL,NULL,NULL,'2026-07-05 01:20:00'),

    -- 6. interview_confirmed — candy, slot locked and meeting link issued;
    --    Marketing Intern post, so the panel is HR plus the Sales & Marketing head
    ('00000000-0000-4007-b000-000000000306','["00000000-0000-4007-b000-000000000206"]','candy','interview_confirmed',
     NULL,NULL,NULL,NULL,NULL,
     '["2026-08-06T11:00:00","2026-08-07T15:00:00"]','2026-08-07T15:00:00',
     'https://meet.synthetic.invalid/candy-interview',NULL,NULL,NULL,
     '[{"username":"hannah","name":"WONG Sze Man Hannah"},{"username":"sally","name":"CHOW Ka Ho Sally"}]',
     NULL,false,NULL,NULL,NULL,'2026-06-30 07:10:00'),

    -- 7. interview_finished — both scores in, decision still pending
    ('00000000-0000-4007-b000-000000000307','["00000000-0000-4007-b000-000000000207"]','terence','interview_finished',
     'https://github.invalid/terence-tsui/rate-limiter',
     'https://storage.synthetic.invalid/exercise/terence-report.pdf',74,'ivan','2026-06-25 02:15:00',
     '["2026-07-02T10:00:00"]','2026-07-02T10:00:00','https://meet.synthetic.invalid/terence-interview',
     71,'ivan','2026-07-02 12:00:00',
     '[{"username":"ivan","name":"HO Chi Wai Ivan"},{"username":"steve","name":"YIP Tsz Hin Steve"}]',
     NULL,false,NULL,NULL,NULL,'2026-06-18 04:50:00'),

    -- 8. accepted — doris, the full end-to-end happy path
    ('00000000-0000-4007-b000-000000000308','["00000000-0000-4007-b000-00000000020a"]','doris','accepted',
     'https://github.invalid/doris-yeung/notification-design',
     'https://storage.synthetic.invalid/exercise/doris-report.pdf',88,'hannah','2026-04-24 03:00:00',
     '["2026-04-28T10:00:00","2026-04-29T14:00:00"]','2026-04-29T14:00:00',
     'https://meet.synthetic.invalid/doris-interview',86,'hannah','2026-04-29 15:30:00',
     '[{"username":"hannah","name":"WONG Sze Man Hannah"},{"username":"charles","name":"CHAN Kar Lok Charles"}]',
     '00000000-0000-4007-b000-000000000004',true,'charles','2026-05-04 02:00:00',NULL,'2026-04-18 05:25:00'),

    -- 9. rejected — reason recorded
    ('00000000-0000-4007-b000-000000000309','["00000000-0000-4007-b000-000000000208"]','karen','rejected',
     'https://github.invalid/karen-fung/qa-plan',
     'https://storage.synthetic.invalid/exercise/karen-report.pdf',52,'quinn','2026-06-09 07:00:00',
     '[]',NULL,NULL,NULL,NULL,NULL,'[]',NULL,false,'hannah','2026-06-12 03:00:00',
     'Exercise did not cover the concurrency scenarios the role requires, and the candidate declined a second attempt.','2026-06-02 09:30:00'),

    -- 10. archived — withdrew; kept for the archive filter
    ('00000000-0000-4007-b000-00000000030a','["00000000-0000-4007-b000-000000000209"]','bruno','archived',
     NULL,NULL,NULL,NULL,NULL,'[]',NULL,NULL,NULL,NULL,NULL,'[]',NULL,false,'hannah','2026-05-02 08:00:00',
     'Candidate withdrew — accepted another offer before the exercise was issued.','2026-04-20 02:00:00')
) AS v(id, app_ids, username, status, github_url, report_url,
       exercise_score, exercise_scored_by, exercise_scored_at, slots, slot_final,
       interview_url, interview_score, interview_scored_by, interview_scored_at,
       interviewers, accepted_post, bookmark, decision_by, decision_at,
       rejection_reason, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.job_application_workflows w WHERE w.id = v.id::uuid);

COMMIT;

\echo '--- 007 recruitment audit ---'
SELECT 'job_posts (want 6)'                   AS check, COUNT(*)::text AS n FROM public.job_posts
UNION ALL SELECT 'distinct job_type (want 4)',        COUNT(DISTINCT job_type)::text FROM public.job_posts
UNION ALL SELECT 'distinct post status (want 3)',     COUNT(DISTINCT status)::text FROM public.job_posts
UNION ALL SELECT 'job_applications (want 10)',        COUNT(*)::text FROM public.job_applications
UNION ALL SELECT 'workflows (want 10)',               COUNT(*)::text FROM public.job_application_workflows
UNION ALL SELECT 'distinct app status (want 10)',     COUNT(DISTINCT status)::text FROM public.job_application_workflows
UNION ALL SELECT 'accepted w/ job post (want 1)',     COUNT(*)::text FROM public.job_application_workflows WHERE accepted_job_post_id IS NOT NULL
UNION ALL SELECT 'rejected w/ reason (want 2)',       COUNT(*)::text FROM public.job_application_workflows WHERE rejection_reason IS NOT NULL;
