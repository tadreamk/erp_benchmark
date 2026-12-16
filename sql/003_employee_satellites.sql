-- 003_employee_satellites.sql
--
-- Tier 2 — the per-employee records that hang directly off `employees`.
--
-- Seeds:
--   * employee_personal_particular — 8 rows, one per employee
--   * employee_bank_account        — 8 rows, one per employee
--   * contracts                    — 10 rows covering every employment_type,
--                                    both contract_pay_type values, and two
--                                    superseded (is_active = false) rows so
--                                    contract history renders
--   * leave_entitlements           — entitlement windows per employee
--
-- mark has zero whitelist grants but a full set of records: in this org the
-- empty state is about permissions, not data.
--
-- UUID namespace 00000000-0000-4003-b000-…
-- leave_entitlements uses a bigint id, so teardown.sql clears it by
-- employee_username against the roster instead of by id.

BEGIN;

-- =========================================================================
-- 1. Personal particulars. HKID numbers follow the HK format but are drawn
--    from the invalid check-digit space so they cannot match a real person.
-- =========================================================================
INSERT INTO public.employee_personal_particular
    (id, username, family_name_english, first_name_english, full_name_chinese,
     hkid, date_of_birth, gender, mobile_phone, personal_email, residential_address, created_by)
SELECT v.id::uuid, v.username, v.family_name, v.first_name, v.chinese_name,
       v.hkid, v.dob::date, v.gender, v.mobile, v.email, v.address, 'hannah'
FROM (VALUES
    ('00000000-0000-4003-b000-000000000001','charles',  'CHAN',  'Kar Lok',  '陳嘉樂','A123456(0)','1979-04-12','male',  '+852 5100 0001','charles.personal@synthetic.invalid', 'Flat 12A, Tower 3, Harbour Heights, North Point, Hong Kong'),
    ('00000000-0000-4003-b000-000000000002','hannah',   'WONG',  'Sze Man',  '黃詩敏','B234567(0)','1985-09-03','female','+852 5100 0002','hannah.personal@synthetic.invalid',  '8/F, Blossom Court, 22 Waterloo Road, Kowloon, Hong Kong'),
    ('00000000-0000-4003-b000-000000000003','felix',    'LEE',   'Chun Kit', '李振傑','C345678(0)','1982-01-27','male',  '+852 5100 0003','felix.personal@synthetic.invalid',   'Unit 5, 19/F, Pacific Mansion, Sai Wan Ho, Hong Kong'),
    ('00000000-0000-4003-b000-000000000004','ivan',     'HO',    'Chi Wai',  '何志偉','D456789(0)','1987-06-15','male',  '+852 5100 0004','ivan.personal@synthetic.invalid',    'Room 1502, Grandview Garden, Tsuen Wan, New Territories'),
    ('00000000-0000-4003-b000-000000000005','sally',    'CHOW',  'Ka Ho',    '周嘉好','E567890(0)','1988-11-08','female','+852 5100 0005','sally.personal@synthetic.invalid',   '3/F, Sunrise Building, 60 Nathan Road, Tsim Sha Tsui, Kowloon'),
    ('00000000-0000-4003-b000-000000000006','mark',     'KWOK',  'Hiu Tung', '郭曉東','F678901(0)','1997-03-22','male',  '+852 5100 0006','mark.personal@synthetic.invalid',    '11/F, Prosper Building, Mong Kok, Kowloon'),
    ('00000000-0000-4003-b000-000000000009','steve',    'YIP',   'Tsz Hin',  '葉子軒','J901234(0)','1995-05-19','male',  '+852 5100 0009','steve.personal@synthetic.invalid',   'Unit 9, 6/F, Tech Park Residence, Tai Po, New Territories'),
    ('00000000-0000-4003-b000-00000000000a','quinn',    'TAM',   'Hoi Ying', '譚海盈','K012345(0)','1994-02-14','female','+852 5100 0010','quinn.personal@synthetic.invalid',   'Flat 6D, Marina Court, Tseung Kwan O, New Territories')
) AS v(id, username, family_name, first_name, chinese_name, hkid, dob, gender, mobile, email, address)
WHERE NOT EXISTS (SELECT 1 FROM public.employee_personal_particular p WHERE p.username = v.username);

-- =========================================================================
-- 2. Bank accounts — needed by payslip and reimbursement payment flows.
--    Account numbers are synthetic and non-routable.
-- =========================================================================
INSERT INTO public.employee_bank_account
    (id, username, bank_name, bank_code, branch_code, bank_account_number, bank_beneficiary_name, created_by)
SELECT v.id::uuid, v.username, v.bank_name, v.bank_code, v.branch_code, v.acct, v.beneficiary, 'felix'
FROM (VALUES
    ('00000000-0000-4003-b000-000000000101','charles',  'Hang Seng Bank',        '024','388','024388000000001','CHAN KAR LOK CHARLES'),
    ('00000000-0000-4003-b000-000000000102','hannah',   'The Bank of East Asia', '015','234','015234000000002','WONG SZE MAN HANNAH'),
    ('00000000-0000-4003-b000-000000000103','felix',    'Hang Seng Bank',        '024','388','024388000000003','LEE CHUN KIT FELIX'),
    ('00000000-0000-4003-b000-000000000104','ivan',     'Standard Chartered HK', '003','478','003478000000004','HO CHI WAI IVAN'),
    ('00000000-0000-4003-b000-000000000105','sally',    'The Bank of East Asia', '015','234','015234000000005','CHOW KA HO SALLY'),
    ('00000000-0000-4003-b000-000000000106','mark',     'Standard Chartered HK', '003','112','003112000000006','KWOK HIU TUNG MARK'),
    ('00000000-0000-4003-b000-000000000109','steve',    'The Bank of East Asia', '015','601','015601000000009','YIP TSZ HIN STEVE'),
    ('00000000-0000-4003-b000-00000000010a','quinn',    'Hang Seng Bank',        '024','291','024291000000010','TAM HOI YING QUINN')
) AS v(id, username, bank_name, bank_code, branch_code, acct, beneficiary)
WHERE NOT EXISTS (SELECT 1 FROM public.employee_bank_account b WHERE b.username = v.username);

-- =========================================================================
-- 3. Contracts.
--
--    Coverage:
--      * employment_type — Full-time / Part-time / Contractor / Intern (all 4)
--      * contract_pay_type — monthly (salaried) and hourly (drives the hourly
--        payslip + timesheet pipeline, which only fires for hourly contracts)
--      * probation_end_date in the future (steve) vs. past (everyone else)
--      * employment_end_date set (contractor / intern / superseded) vs. open-ended
--      * two superseded rows (is_active = false), each alongside the person's
--        current contract, so contract *history* renders rather than a single
--        current row: quinn's expired intern contract and hannah's HR Executive
--        contract from before the promotion to HR Manager
--
--    mark is deliberately hourly-paid: the timesheet -> hourly payslip chain
--    in 006 needs at least one hourly contract to be reachable at all.
-- =========================================================================
INSERT INTO public.contracts
    (id, username, candidate_title, candidate_first_name, candidate_last_name, address,
     position, work_location, employment_type, start_date, employment_end_date,
     probation_end_date, contract_pay_type, monthly_salary, hourly_rate,
     living_allowance, annual_leave_days, remote_work_days, is_active, created_by)
SELECT v.id::uuid, v.username, v.title, v.first_name, v.last_name, v.address,
       v.position, v.location, v.emp_type, v.start_date::date, v.end_date::date,
       v.probation_end::date, v.pay_type, v.monthly::numeric, v.hourly::numeric,
       v.allowance::numeric, v.leave_days, v.remote_days, v.is_active, 'hannah'
FROM (VALUES
    ('00000000-0000-4003-b000-000000000201','charles',  'Mr', 'Kar Lok','Chan',  'Flat 12A, Tower 3, Harbour Heights, North Point, Hong Kong','Chief Executive Officer','Head Office — Quarry Bay','Full-time','2019-01-07',NULL,'2019-04-07','monthly','120000.00',NULL,'8000.00',25,2,true),
    ('00000000-0000-4003-b000-000000000202','hannah',   'Ms', 'Sze Man','Wong',  '8/F, Blossom Court, 22 Waterloo Road, Kowloon, Hong Kong','HR Manager','Head Office — Quarry Bay','Full-time','2020-03-02',NULL,'2020-06-02','monthly','78000.00',NULL,'4000.00',20,2,true),
    ('00000000-0000-4003-b000-000000000203','felix',    'Mr', 'Chun Kit','Lee',  'Unit 5, 19/F, Pacific Mansion, Sai Wan Ho, Hong Kong','Finance Manager','Head Office — Quarry Bay','Full-time','2020-08-17',NULL,'2020-11-17','monthly','82000.00',NULL,'4000.00',20,2,true),
    ('00000000-0000-4003-b000-000000000204','ivan',     'Mr', 'Chi Wai','Ho',    'Room 1502, Grandview Garden, Tsuen Wan, New Territories','Head of Information Technology','Head Office — Quarry Bay','Full-time','2021-02-01',NULL,'2021-05-01','monthly','80000.00',NULL,'4000.00',20,3,true),
    ('00000000-0000-4003-b000-000000000205','sally',    'Ms', 'Ka Ho','Chow',    '3/F, Sunrise Building, 60 Nathan Road, Tsim Sha Tsui, Kowloon','Head of Sales & Marketing','Head Office — Quarry Bay','Full-time','2022-05-09',NULL,'2022-08-09','monthly','72000.00',NULL,'3000.00',18,2,true),
    -- superseded history row for hannah: HR Executive contract before the promotion
    ('00000000-0000-4003-b000-000000000206','hannah',   'Ms', 'Sze Man','Wong',  '8/F, Blossom Court, 22 Waterloo Road, Kowloon, Hong Kong','Human Resources Executive','Head Office — Quarry Bay','Full-time','2019-03-04','2020-02-29','2019-06-04','monthly','34000.00',NULL,'2000.00',15,1,false),
    -- probation still running: probation_end_date in the future relative to 2026-08
    ('00000000-0000-4003-b000-000000000209','steve',    'Mr', 'Tsz Hin','Yip',   'Unit 9, 6/F, Tech Park Residence, Tai Po, New Territories','Software Engineer','Head Office — Quarry Bay','Full-time','2026-06-01',NULL,'2026-09-01','monthly','45000.00',NULL,'2000.00',15,3,true),
    -- part-time, monthly
    ('00000000-0000-4003-b000-00000000020a','quinn',    'Ms', 'Hoi Ying','Tam',  'Flat 6D, Marina Court, Tseung Kwan O, New Territories','Quality Assurance Engineer','Head Office — Quarry Bay','Part-time','2025-03-03',NULL,'2025-06-03','monthly','28000.00',NULL,NULL,12,2,true),
    -- superseded history row for quinn: expired intern contract, deactivated
    ('00000000-0000-4003-b000-00000000020b','quinn',    'Ms', 'Hoi Ying','Tam',  'Flat 6D, Marina Court, Tseung Kwan O, New Territories','Quality Assurance Intern','Head Office — Quarry Bay','Intern','2024-06-03','2025-02-28','2024-08-03','monthly','14000.00',NULL,NULL,0,0,false),
    -- hourly contractor: the only path into the timesheet -> hourly payslip chain
    ('00000000-0000-4003-b000-00000000020c','mark',     'Mr', 'Hiu Tung','Kwok', '11/F, Prosper Building, Mong Kok, Kowloon','Sales & Marketing Executive (Contract)','Head Office — Quarry Bay','Contractor','2026-01-05','2026-12-31',NULL,'hourly',NULL,'260.00',NULL,0,2,true)
) AS v(id, username, title, first_name, last_name, address, position, location, emp_type,
       start_date, end_date, probation_end, pay_type, monthly, hourly, allowance,
       leave_days, remote_days, is_active)
WHERE NOT EXISTS (SELECT 1 FROM public.contracts c WHERE c.id = v.id::uuid);

-- =========================================================================
-- 4. Leave entitlements — the balances the My Leaves cards subtract from.
--
--    annual + remote_work for the salaried staff; maternal only for the two
--    personas who need it. mark, the hourly contractor, has no entitlement:
--    a contractor's contract carries 0 leave days. sick and no_pay deliberately have NO entitlement
--    row: sick is monthly-capped and no_pay is unbounded by design, so a
--    leave_request of those types must still work with no entitlement behind
--    it — that asymmetry is a real code path.
-- =========================================================================
INSERT INTO public.leave_entitlements
    (employee_username, leave_type, from_date, end_date, amount, notes, created_by)
SELECT v.username, v.leave_type, v.from_date::date, v.end_date::date, v.amount::numeric, v.notes, 'hannah'
FROM (VALUES
    ('charles',  'annual',      '2026-01-01','2026-12-31','25.00','Annual entitlement 2026'),
    ('hannah',   'annual',      '2026-01-01','2026-12-31','20.00','Annual entitlement 2026'),
    ('felix',    'annual',      '2026-01-01','2026-12-31','20.00','Annual entitlement 2026'),
    ('ivan',     'annual',      '2026-01-01','2026-12-31','20.00','Annual entitlement 2026'),
    ('sally',    'annual',      '2026-01-01','2026-12-31','18.00','Annual entitlement 2026'),
    ('steve',    'annual',      '2026-01-01','2026-12-31','15.00','Annual entitlement 2026 (pro-rated from start date)'),
    ('quinn',    'annual',      '2026-01-01','2026-12-31','12.00','Annual entitlement 2026 (part-time, pro-rated)'),
    ('charles',  'remote_work', '2026-01-01','2026-12-31','24.00','Remote-work allowance 2026'),
    ('hannah',   'remote_work', '2026-01-01','2026-12-31','24.00','Remote-work allowance 2026'),
    ('sally',    'remote_work', '2026-01-01','2026-12-31','24.00','Remote-work allowance 2026'),
    ('ivan',     'remote_work', '2026-01-01','2026-12-31','36.00','Remote-work allowance 2026 (IT — extended)'),
    ('steve',    'remote_work', '2026-01-01','2026-12-31','36.00','Remote-work allowance 2026 (IT — extended)'),
    ('quinn',    'remote_work', '2026-01-01','2026-12-31','24.00','Remote-work allowance 2026'),
    ('sally',    'maternal',    '2026-01-01','2026-12-31','98.00','Statutory maternity leave entitlement'),
    ('hannah',   'maternal',    '2026-01-01','2026-12-31','98.00','Statutory maternity leave entitlement'),
    -- prior-year window, so the "past entitlement period" filter has data
    ('hannah',   'annual',      '2025-01-01','2025-12-31','20.00','Annual entitlement 2025 (closed)'),
    ('felix',    'annual',      '2025-01-01','2025-12-31','20.00','Annual entitlement 2025 (closed)')
) AS v(username, leave_type, from_date, end_date, amount, notes)
WHERE NOT EXISTS (
    SELECT 1 FROM public.leave_entitlements e
     WHERE e.employee_username = v.username
       AND e.leave_type = v.leave_type
       AND e.from_date = v.from_date::date
);

COMMIT;

\echo '--- 003 employee satellites audit ---'
SELECT 'personal particulars (want 8)'       AS check, COUNT(*)::text AS n FROM public.employee_personal_particular
UNION ALL SELECT 'bank accounts (want 8)',     COUNT(*)::text FROM public.employee_bank_account
UNION ALL SELECT 'contracts total (want 10)',  COUNT(*)::text FROM public.contracts
UNION ALL SELECT 'distinct employment_type (want 4)', COUNT(DISTINCT employment_type)::text FROM public.contracts
UNION ALL SELECT 'hourly contracts (want 1)',  COUNT(*)::text FROM public.contracts WHERE contract_pay_type='hourly'
UNION ALL SELECT 'inactive contracts (want 2)',COUNT(*)::text FROM public.contracts WHERE NOT is_active
UNION ALL SELECT 'leave entitlements (want 17)', COUNT(*)::text FROM public.leave_entitlements;
