-- 009_customers_and_equipment.sql
--
-- Tier 3 — customer-facing and business-record features.
--
-- Seeds:
--   * customers            — 8 rows, incl. one deactivated
--   * equipment_management — 10 rows, every category (7) and every status (6)
--
-- Value sets covered exhaustively:
--   equipment category     laptop, phone, key, parking_spot, monitor,
--                          furniture, software
--   equipment status       available, assigned, in_repair, reserved,
--                          retired, lost
--
-- UUID namespace 00000000-0000-4009-b000-…

BEGIN;

-- =========================================================================
-- 1. Customers.
-- =========================================================================
INSERT INTO public.customers
    (id, title, first_name, last_name, position, company_name, email, phone,
     address, country, website, linkedin, industry, source, note, is_active,
     created_by, created_at)
SELECT v.id::uuid, v.title, v.first_name, v.last_name, v.position, v.company,
       v.email, v.phone, v.address, v.country, v.website, v.linkedin,
       v.industry, v.source, v.note, v.is_active, v.created_by, v.created_at::timestamptz
FROM (VALUES
    ('00000000-0000-4009-b000-000000000001','Mr','Wai Kin','LO','Chief Operating Officer','Harbour Group Holdings','wk.lo@harbourgroup.invalid','+852 2100 3001',
     '32/F, Harbour Centre, 25 Harbour Road, Wan Chai','Hong Kong','https://harbourgroup.invalid','https://linkedin.invalid/in/wklo','Logistics','Referral',
     'Primary sponsor contact. Prefers a quarterly review cadence.',true,'charles','2026-02-10 02:00:00'),
    ('00000000-0000-4009-b000-000000000002','Ms','Yuk Ling','TSE','Head of Operations','Pearl Delta Manufacturing','yl.tse@pearldelta.invalid','+852 2100 3002',
     'Unit 18, Yuen Long Industrial Estate, New Territories','Hong Kong','https://pearldelta.invalid',NULL,'Manufacturing','Conference',
     'Met at the logistics expo. Interested in the inventory module.',true,'sally','2026-03-22 06:30:00'),
    ('00000000-0000-4009-b000-000000000003','Dr','Siu Fung','CHENG','Director of Technology','Kowloon Medical Group','sf.cheng@kmg.invalid','+852 2100 3003',
     '5/F, Medical Plaza, 88 Waterloo Road, Kowloon','Hong Kong','https://kmg.invalid','https://linkedin.invalid/in/sfcheng','Healthcare','Inbound',
     'Long procurement cycle — expects a formal tender.',true,'charles','2026-04-05 03:15:00'),
    ('00000000-0000-4009-b000-000000000004','Ms','Mei Chu','LAM','Finance Director','Victoria Retail Partners','mc.lam@victoriaretail.invalid','+852 2100 3004',
     '12/F, Causeway Tower, 200 Hennessy Road, Causeway Bay','Hong Kong','https://victoriaretail.invalid',NULL,'Retail','Referral',
     NULL,true,'felix','2026-05-18 07:45:00'),
    ('00000000-0000-4009-b000-000000000005','Mr','Chun Yin','NG','Managing Director','Star Ferry Logistics','cy.ng@starferrylog.invalid','+852 2100 3005',
     '7/F, Pier Tower, Tsim Sha Tsui, Kowloon','Hong Kong',NULL,NULL,'Logistics','Outbound',
     'Cold outreach; responded positively but no budget until next fiscal year.',true,'sally','2026-06-02 01:20:00'),
    ('00000000-0000-4009-b000-000000000006','Mr','Ho Ming','TANG','Chief Technology Officer','Lion Rock Fintech','hm.tang@lionrockfin.invalid','+852 2100 3006',
     '28/F, Fintech Hub, Kwun Tong, Kowloon','Hong Kong','https://lionrockfin.invalid','https://linkedin.invalid/in/hmtang','Financial Services','Inbound',
     'Technically demanding. Wants an on-premise deployment option.',true,'ivan','2026-06-25 05:00:00'),
    -- overseas customer, so the country filter has more than one value
    ('00000000-0000-4009-b000-000000000007','Ms','Aiko','TANAKA','Regional Manager','Sakura Trading KK','a.tanaka@sakuratrading.invalid','+81 3 5555 0007',
     '2-4-1 Marunouchi, Chiyoda-ku, Tokyo','Japan','https://sakuratrading.invalid',NULL,'Trading','Conference',
     'Regional expansion contact. Communication in English is fine.',true,'charles','2026-07-01 08:30:00'),
    -- deactivated, so the is_active filter has something to hide
    ('00000000-0000-4009-b000-000000000008','Mr','Kwok Wah','YIM','Procurement Lead','Former Client Ltd','kw.yim@formerclient.invalid','+852 2100 3008',
     NULL,'Hong Kong',NULL,NULL,'Construction','Referral',
     'Company dissolved in 2025 — record retained for historical reference.',false,'sally','2025-03-11 04:00:00')
) AS v(id, title, first_name, last_name, position, company, email, phone, address,
       country, website, linkedin, industry, source, note, is_active, created_by, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.customers c WHERE c.id = v.id::uuid);

-- =========================================================================
-- 2. Equipment — every category and every status.
--    Software rows carry license_key / total_seats / renewal_date; physical
--    assets carry serial_number / purchase_date / warranty_expiry instead.
-- =========================================================================
INSERT INTO public.equipment_management
    (id, category, description, serial_number, purchase_date, warranty_expiry,
     purchase_price, status, assigned_username, assigned_date, license_key,
     total_seats, renewal_date, created_by, created_at)
SELECT v.id::uuid, v.category, v.description, v.serial, v.purchase_date::date,
       v.warranty::date, v.price::numeric, v.status, v.assigned_to,
       v.assigned_date::date, v.license_key, v.seats, v.renewal::date, 'ivan',
       v.created_at::timestamptz
FROM (VALUES
    ('00000000-0000-4009-b000-000000000601','laptop','MacBook Pro 14" M4, 32GB / 1TB — engineering standard build','SYNC7X2LMN01','2026-01-15','2029-01-15','21800.00','assigned','steve','2026-06-01',NULL,NULL,NULL,'2026-01-20 02:00:00'),
    ('00000000-0000-4009-b000-000000000602','laptop','MacBook Air 13" M4, 16GB / 512GB — general office build','SYNC7X2LMN02','2026-01-15','2029-01-15','12400.00','assigned','quinn','2025-03-03',NULL,NULL,NULL,'2026-01-20 02:05:00'),
    ('00000000-0000-4009-b000-000000000603','laptop','MacBook Air 13" M3, 16GB / 256GB — spare pool','SYNC7X2LMN03','2025-06-10','2028-06-10','10900.00','available',NULL,NULL,NULL,NULL,NULL,'2025-06-15 03:00:00'),
    ('00000000-0000-4009-b000-000000000604','phone','iPhone 16, 128GB — on-call handset','SYNP9K4PHN01','2025-11-02','2027-11-02','6800.00','in_repair',NULL,NULL,NULL,NULL,NULL,'2025-11-05 06:30:00'),
    ('00000000-0000-4009-b000-000000000605','monitor','Dell U2724DE 27" QHD','SYNM3T8MON01','2026-02-20','2029-02-20','3200.00','assigned','mark','2026-07-01',NULL,NULL,NULL,'2026-02-25 04:00:00'),
    ('00000000-0000-4009-b000-000000000606','key','Office main-door access card — visitor pool card 03','SYNK1A5KEY03',NULL,NULL,NULL,'reserved',NULL,NULL,NULL,NULL,NULL,'2026-03-01 01:00:00'),
    ('00000000-0000-4009-b000-000000000607','parking_spot','Basement parking bay B2-14','B2-14',NULL,NULL,NULL,'assigned','charles','2026-01-01',NULL,NULL,NULL,'2026-01-02 02:00:00'),
    ('00000000-0000-4009-b000-000000000608','furniture','Herman Miller Aeron chair, size B','SYNF6R2CHR01','2024-09-12',NULL,'9800.00','retired',NULL,NULL,NULL,NULL,NULL,'2024-09-15 07:00:00'),
    ('00000000-0000-4009-b000-000000000609','software','Analytics platform — annual site licence',NULL,'2026-01-01',NULL,'96000.00','assigned','ivan','2026-01-01','SYN-ANLT-2026-XXXX-YYYY-ZZZZ',50,'2027-01-01','2026-01-05 03:30:00'),
    ('00000000-0000-4009-b000-00000000060a','phone','iPhone 15, 128GB — reported missing during the office move','SYNP9K4PHN02','2025-04-18','2027-04-18','5900.00','lost',NULL,NULL,NULL,NULL,NULL,'2025-04-20 05:00:00')
) AS v(id, category, description, serial, purchase_date, warranty, price, status,
       assigned_to, assigned_date, license_key, seats, renewal, created_at)
WHERE NOT EXISTS (SELECT 1 FROM public.equipment_management e WHERE e.id = v.id::uuid);

COMMIT;

\echo '--- 009 CRM + business records audit ---'
SELECT 'customers (want 8)'                    AS check, COUNT(*)::text AS n FROM public.customers
UNION ALL SELECT 'equipment (want 10)',                COUNT(*)::text FROM public.equipment_management
UNION ALL SELECT 'distinct equip category (want 7)',   COUNT(DISTINCT category)::text FROM public.equipment_management
UNION ALL SELECT 'distinct equip status (want 6)',     COUNT(DISTINCT status)::text FROM public.equipment_management;
