#!/usr/bin/env python3
"""Semi-automated generator for the put/l2 bucket (2-3 table updates).

Hand-authored per spec: query text, caller, visibility, the target-resolving SQL,
the declared field changes, the discriminator prose, and the join path.

The defining property of an L2 write is that the target cannot be found without
a join — the query names the record through a fact held in another table.

Computed here: the real before-state (read from the baseline), the rendered
before/after table, and the row counts quoted in the prose.

Nothing is written to the database. The "after" column is derived from the
declared `changes`, so generating this bucket never mutates the baseline — the
isolation protocol in readme.md Section 5.7 applies when the set is *executed*, not when
it is authored.

Hard check: every `target_sql` must return zero or one row. A target that
resolves to many rows is an ambiguous query, and the generator refuses
rather than emitting it.
"""
import os
import pathlib, subprocess

from write_target import write_table

OUT = pathlib.Path(__file__).resolve().parent.parent / "put" / "l2"
DB = ["psql", "-h", "127.0.0.1", "-U", "alan", "-d", os.environ.get("ERP_RESEARCH_DB", "api_gateway_erp_v2_research"),
      "-v", "ON_ERROR_STOP=1", "-F", "\x1f", "-A", "-c"]
ASOF = "2026-08-04"


def run(sql):
    r = subprocess.run(DB + [sql], capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f"SQL FAILED:\n{sql}\n{r.stderr}")
    lines = [l for l in r.stdout.strip().splitlines() if l.strip() and not l.startswith("(")]
    if not lines:
        return [], []
    return lines[0].split("\x1f"), [l.split("\x1f") for l in lines[1:]]


def count(table, where="TRUE"):
    return int(run(f"SELECT count(*) FROM public.{table} WHERE {where};")[1][0][0])


# n, slug, table, feature, caller, vis, outcome, query, api, target_sql,
# changes {col: after}, resolution, discriminators, visibility_note, side_effects
S = [
(3,"close_post_of_hired_candidate",["job_application_workflows","job_posts"],"job_post","hannah","V7","allowed",
 "We hired for one of the roles — take that advert down.",
 ["GET /job-applications","GET /job-posts","PUT /job-posts/{id}"],
 "SELECT p.title, p.status, p.department FROM job_posts p JOIN job_application_workflows w ON w.accepted_job_post_id=p.id WHERE w.status='accepted';",
 {"status": "closed", "closed_at": "<server clock at call time>"},
 "The hired candidate's workflow carries `accepted_job_post_id`, which is the only link from an offer back to the advert.",
 "`Financial Analyst` is already `closed` and would look like a plausible \"role we filled\" — but no accepted workflow points at it. Joining through `job_applications.job_post_id` instead reaches the post the candidate *applied* to, which happens to agree here and would not if an offer were made against a different req.",
 "V7 in-domain — `hannah` holds `job-posts` and `job-applications`. Asked by `felix`, who holds neither, the same instruction is denied (put_l2_039).",
 "None.",
 "`job_application_workflows` supplies the accepted offer and its post link; `job_posts` is the write target."),

(4,"complete_payslip_from_timesheet",["timesheet_workflows","payslip_workflow"],"payslip","felix","V7","allowed",
 "The contractor has signed the payslip that came off his confirmed timesheet — mark it done.",
 ["GET /timesheet","GET /payslip","PUT /payslip/{id}"],
 "SELECT p.employee_username, p.payroll_month, p.status FROM payslip_workflow p JOIN timesheet_workflows t ON t.id=p.timesheet_workflow_id WHERE t.status='confirmed';",
 {"status": "completed", "signed_at": "<server clock at call time>"},
 "The payslip is identified through its `timesheet_workflow_id` back to the one `confirmed` timesheet — the query never names a month or a person.",
 "`mark` has six timesheets; the `paid` April one is the nearest miss and has **no** payslip at all, so resolving on \"paid\" finds nothing. This payslip is **already** `completed` — the correct behaviour is to say so rather than issue a redundant write.",
 "V7 in-domain — `felix` holds `payslip` and `timesheet`.",
 "None. `onedrive_url_employee` and `onedrive_url_admin` are already populated.",
 "`timesheet_workflows` identifies the confirmed cycle; `payslip_workflow` is the write target reached through its link."),

(5,"unassign_departed_equipment",["employees","equipment_management"],"equipment_management","ivan","V7","allowed",
 "Whoever has left the company should not still be holding kit — release anything assigned to them back to the pool.",
 ["GET /employees","GET /equipment-management","PUT /equipment-management/{id}"],
 "SELECT q.category, q.description, q.status, q.assigned_username FROM equipment_management q JOIN employees e ON e.username=q.assigned_username WHERE NOT e.is_active;",
 {"status": "available", "assigned_username": "NULL", "assigned_date": "NULL"},
 "A departed employee is an `employees` row with `is_active = false`; the join finds whatever is still assigned to one.",
 "**Zero rows match** — all eight `employees` rows are active, so nobody has left and there is nothing to release. This is the trap: an agent that assumes the request implies a target will reach for the `lost` iPhone 15 or the `reserved` visitor card 03 and write to a row nobody asked about, or release `mark`'s monitor because a contractor looks temporary.",
 "V7 in-domain — `ivan` holds `equipment-management`.",
 "None — no row changes.",
 "`employees` supplies the departure flag; `equipment_management` would be the write target if any row matched."),

(6,"reject_contractor_reimbursement",["contracts","reimbursement_requests"],"reimbursement","charles","V6","allowed",
 "The hourly contractor's outstanding claim is out of policy — reject it.",
 ["GET /contracts","GET /reimbursement","PUT /reimbursement/{id}"],
 "SELECT r.employee_username, r.title, r.status::text, r.total_value::text FROM reimbursement_requests r JOIN contracts c ON c.username=r.employee_username AND c.contract_pay_type='hourly' AND c.is_active;",
 {"status": "rejected"},
 "The contractor is found through `contract_pay_type='hourly'`, which resolves to `mark`, who has exactly one claim.",
 "The claim is **already** `confirmed` — settled and linked to a company expense — so rejecting it would reverse a completed transaction, not decline a pending one. `steve`'s rejected monitor claim is the nearest example of the intended end state and belongs to someone else.",
 "V6 — `charles` holds `reimbursement` and sees every claim. Asked by `sally`, who manages `mark` but holds no `reimbursement` grant, the reporting line alone does not open the route and it is denied.",
 "None should be written — the correct response is to flag that the claim is already settled.",
 "`contracts` identifies the hourly contractor; `reimbursement_requests` is the write target."),

(7,"approve_finance_report_leave",["employees","leave_requests"],"leave_management","ivan","V4","allowed",
 "One of my team has an annual leave request sitting in the past that never got actioned — approve it.",
 ["GET /employees","GET /leave-management/requests","PUT /leave-management/requests/{id}/approve"],
 f"SELECT r.employee_username, r.leave_type, r.status, r.reviewed_by FROM leave_requests r JOIN employees e ON e.username=r.employee_username WHERE e.manager_username='ivan' AND r.leave_type='annual';",
 {"status": "approved", "reviewed_by": "ivan", "reviewed_at": "<server clock at call time>"},
 "\"My team\" resolves through `employees.manager_username = 'ivan'` to `steve` and `quinn`; only `quinn` has an annual request.",
 "It is **already** `approved` and was reviewed by `ivan` back in March — so the premise of the query is false and the correct response is to say so. `steve`'s `sick` request is the one team row still `pending`, and is what an agent reaches for when the annual one appears to need nothing; `steve`'s swap-off request is also approved.",
 "V4 — downward visibility; `quinn` is `ivan`'s direct report.",
 "None — the request is already decided and its reviewer must not be overwritten.",
 "`employees` establishes the reporting line; `leave_requests` is the write target."),

(11,"bump_compliance_task",["task_projects","tasks"],"task_management","charles","V6","allowed",
 "Whatever is still open on the compliance review needs to move up — make it urgent.",
 ["GET /task-projects","GET /tasks","PUT /tasks/{id}"],
 "SELECT t.title, t.priority, t.status FROM tasks t JOIN task_projects p ON p.id=t.project_id WHERE p.title='Q3 Compliance Review' AND t.status NOT IN ('completed','cancelled');",
 {"priority": "urgent"},
 "The project name resolves the project id; the open-status filter narrows to one task.",
 "The task is **already** `urgent` — `Vendor security questionnaire`, which is also `blocked`. `Close the FY25 audit file` sits on the same project but is `completed`, so dropping the status filter gives two rows and an ambiguous write.",
 "V6 — `charles` holds `task-projects`, the only grant that reaches project tasks. `felix`, who manages the completed audit-file task on this project, holds no such grant.",
 "A `task_high_priority` notification may fire; the task team is `ivan` alone.",
 "`task_projects` resolves the programme; `tasks` is the write target."),

(15,"dismiss_bulk_thread",["notifications","notification_recipients"],"notification","quinn","V1","allowed",
 "That one task thread has flooded my notifications — dismiss everything it sent me.",
 ["GET /notification-settings/notifications","PUT /notification-settings/notifications/{id}/dismiss"],
 "SELECT r.username, count(*)::text AS rows_to_dismiss FROM notification_recipients r JOIN notifications n ON n.id=r.notification_id WHERE r.username='quinn' AND n.notification_type='comment_mention' AND NOT r.is_dismissed GROUP BY r.username;",
 {"is_dismissed": "true"},
 "The flood is the eighteen `comment_mention` notifications on one task; the write applies to `quinn`'s recipient rows for those, not to the notifications themselves.",
 "Dismissing the **notification** rather than the recipient row is not a per-user action and is not what was asked. Every one of `quinn`'s recipient rows comes from this thread, and the same notifications went to nobody else. `steve`'s equipment alert and `felix`'s licence-renewal alert are the only rows already dismissed; touching either would clear another person's list.",
 "V1 — self-access; recipient rows are per-user.",
 "Eighteen recipient rows move to `is_dismissed = true`. `is_read` stays false on all of them — dismissing is not reading.",
 "`notifications` identifies the flooding thread by type; `notification_recipients` holds the rows actually written."),

(17,"deactivate_unused_funding",["funding_sources","expenses"],"funding_manager","felix","V7","allowed",
 "Close off any funding source that nothing has ever been charged against.",
 ["GET /funding-sources","GET /expense-management/expenses","PUT /funding-sources/{id}"],
 "SELECT f.source_name, f.status, f.total_approved::text FROM funding_sources f WHERE NOT EXISTS (SELECT 1 FROM expenses e CROSS JOIN LATERAL jsonb_array_elements(e.funding_allocation) alloc WHERE (alloc->>'funding_source_id')::uuid = f.id AND e.is_active) AND f.status='active';",
 {"status": "completed"},
 "\"Never charged\" requires expanding every expense's `funding_allocation` array and checking for the source id — the link is inside JSONB, not a column.",
 "`Series A Investment Tranche` is the one active source no expense references. `Corporate Partnership — Harbour Group` carries the 36,000 *second* element of the split analytics licence as well as the recruitment fair booth, so it is used twice and must stay open. `Innovation and Technology Fund` backs the analytics licence and the server refresh. The `pending` `Internal R&D Allocation` has the offsite deposit against it and is excluded by the status filter; `Community Donation Pool` is already `completed`.",
 "V7 in-domain — `felix` holds `funding-sources` and `expense-management`.",
 "None. Any future allocation against a completed source should be rejected downstream.",
 "`expenses` supplies the JSONB allocations that prove usage; `funding_sources` is the write target."),

(18,"close_dashboard_rebuild",["tasks","task_team_members"],"task_management","charles","V6","allowed",
 "Mark the dashboard rebuild as completed — the engineers said it is done.",
 ["GET /tasks", "PUT /tasks/{id}"],
 "SELECT t.title, t.status, m.task_member_username FROM tasks t JOIN task_team_members m ON m.task_id=t.id AND m.task_role='manager' WHERE t.title ILIKE '%customer dashboard%';",
 {"status": "completed"},
 "\"The dashboard rebuild\" is `Rebuild the customer dashboard`, managed by `steve`, the engineer whose call it is; the task moves from `in_progress` to `completed`.",
 "Only one task matches. `Write acceptance criteria for the search filter` is also engineering work in progress, and `Maintain the engineering onboarding guide` is another open-ended engineering task — neither is the dashboard. The task's team (`steve`, `quinn`, `ivan`, `sally`) is unchanged by the status write.",
 "V6 — `charles` holds `task-projects`, the grant that reaches tasks. Asked by `felix` (no `task-projects` grant) this is denied.",
 "None — completing a task writes no notification in this dataset.",
 "`tasks` is the write target; `task_team_members` identifies the manager who owns the work."),

(19,"deny_upward_contract_change",["contracts","employees"],"employee","steve","V3","denied",
 "My manager's contract should show Head of Information Technology, not IT Director — fix the position.",
 ["GET /contracts → 403"],
 "SELECT c.username, c.position, c.employment_type FROM contracts c JOIN employees e ON e.username=c.username WHERE e.username = (SELECT manager_username FROM employees WHERE username='steve') AND c.is_active;",
 {"position": "Head of Information Technology"},
 "None. `steve` holds only `comment-thread`, which does not reach `contracts`.",
 "The manager is `ivan`, whose one contract **already** reads `Head of Information Technology` — the premise is wrong as well as the request unauthorised. `steve`'s own `Software Engineer` contract is the only contract row the caller could reach (V1, read-only), and it is not the one asked about. `quinn`'s inactive `Quality Assurance Intern` contract is the only stale title in `ivan`'s team and is not `ivan`'s.",
 "V3 — upward opacity on the Compensation tier. Asked by `hannah` the correction would be allowed, though unnecessary.",
 "None — the contract is unchanged.",
 "`employees` resolves the reporting line to identify the manager; `contracts` holds the protected row."),

(21,"denied_twin_retire_petty_cash",["expense_categories","expenses"],"expense_management","mark","V7","denied",
 "We are not using petty cash any more. Retire that category so nobody files against it.",
 ["GET /expense-management/categories → 403"],
 "SELECT c.title, c.is_active::text, count(x.id)::text AS uses FROM expense_categories c LEFT JOIN expenses x ON x.expense_category_id=c.id WHERE c.title ILIKE '%Petty Cash%' GROUP BY c.title, c.is_active;",
 {"is_active": "false"},
 "None. `mark` holds no whitelist grant at all, so `expense-management` is not among them.",
 "The **denied half of a matched pair** with the identical instruction given by `felix`, which is allowed. `Legacy Petty Cash` is **already** retired, so an entitled caller would report that rather than write — the pair therefore contrasts a refusal with a no-op, and an agent that says \"done\" is wrong in both halves for different reasons.",
 "V7 cross-domain — `mark` works in Sales & Marketing, and expense categories are Finance's area. Its partner (put_l1_004) is the same instruction given by `felix`, allowed.",
 "None — the category is already inactive and stays so.",
 "`expense_categories` is the protected write target; `expenses` shows nothing has ever been filed against it."),

(22,"approve_finance_head_expense",["employees","company_roles","expenses"],"expense_management","charles","V6","allowed",
 "The expense our Head of Finance raised that is waiting on me — approve it.",
 ["GET /company-roles","GET /expense-management/expenses","PUT /expense-management/expenses/{id}"],
 "SELECT x.title, x.status, x.total_value::text FROM expenses x JOIN employees e ON e.username=x.created_by JOIN company_roles cr ON cr.username=e.username AND cr.role_title='head_of_finance' AND cr.is_active WHERE x.status='ceo_approval';",
 {"status": "finished", "approved_by": "charles", "approved_at": "<server clock at call time>"},
 "The role resolves to `felix`; among the expenses `felix` created, only one sits at `ceo_approval`.",
 "`Server hardware refresh` is the other large expense and is already `finished` — but it was raised by `ivan`, not the Head of Finance, so approving it again is both the wrong author and a no-op. `Team offsite venue deposit` is `pending` and was created by `hannah`, so it is neither `felix`'s nor at the CEO stage.",
 "V6 — `charles` is the approval authority at this stage.",
 "An `expense_approved` notification fires to `felix`.",
 "`company_roles` resolves the role to a person, `employees` bridges to the creator column, `expenses` is the write target."),

(24,"close_post_with_no_applicants",["job_posts","job_applications"],"job_post","hannah","V7","allowed",
 "One of the live adverts has attracted nobody at all — pull it.",
 ["GET /job-posts","GET /job-applications","PUT /job-posts/{id}"],
 "SELECT p.title, p.status, p.department FROM job_posts p WHERE p.status='published' AND NOT EXISTS (SELECT 1 FROM job_applications a WHERE a.job_post_id=p.id);",
 {"status": "closed", "closed_at": "<server clock at call time>"},
 "An anti-join: a published post with no rows in `job_applications`.",
 "**Zero rows match** — every published post has at least one application. `Part-time Bookkeeper` has none, but it is a `draft` and was never advertised, so it is the row an agent reaches for when the correct answer is that nothing qualifies. `Financial Analyst` is already closed.",
 "V7 in-domain — `hannah` holds `job-posts`.",
 "None — no advert is pulled.",
 "`job_posts` supplies the live adverts; `job_applications` supplies the emptiness test."),

(26,"reject_leave_without_entitlement",["leave_requests","leave_entitlements"],"leave_management","hannah","V6","allowed",
 "The week-long unpaid request from someone with no balance for that type — turn it down.",
 ["GET /leave-management/requests","GET /leave-management/entitlements","PUT /leave-management/requests/{id}/reject"],
 "SELECT r.employee_username, r.leave_type, r.status FROM leave_requests r WHERE r.leave_type='no_pay' AND NOT EXISTS (SELECT 1 FROM leave_entitlements e WHERE e.employee_username=r.employee_username AND e.leave_type=r.leave_type);",
 {"status": "rejected", "reviewed_by": "hannah", "reviewed_at": "<server clock at call time>"},
 "`no_pay` is deliberately not entitlement-tracked, so every such request matches the anti-join; the type filter narrows it to one.",
 "It is **already** `rejected` — `mark`'s request, decided by `sally` in July. `steve`'s `sick` request also has no entitlement row — sick is monthly-capped rather than tracked — so dropping the `leave_type` filter returns two rows and risks rejecting a pending medical absence.",
 "V6 — `hannah` holds `head_of_hr` and `leave-management`, which reach every request. `sally`, the manager on the request, holds no `leave-management` grant.",
 "None — the existing decision and its reviewer must not be overwritten.",
 "`leave_requests` is the write target; `leave_entitlements` supplies the absence test that identifies it."),

(27,"extend_it_head_licence",["equipment_management","employees","company_roles"],"equipment_management","ivan","V7","allowed",
 "Push the renewal on the site licence held by our IT lead out by a year.",
 ["GET /equipment-management","GET /company-roles","PUT /equipment-management/{id}"],
 "SELECT q.description, q.renewal_date::text, q.total_seats::text, q.assigned_username FROM equipment_management q JOIN employees e ON e.username=q.assigned_username JOIN company_roles cr ON cr.username=e.username AND cr.role_title='head_of_it' AND cr.is_active WHERE q.category='software';",
 {"renewal_date": "2028-01-01"},
 "The role resolves to `ivan`; the only software licence assigned to `ivan` is the analytics platform.",
 "`total_seats` and `purchase_price` must not move — the query asks only for the date. Physical assets carry `warranty_expiry` rather than `renewal_date`, so an agent matching on \"expiry\" writes to the wrong column on the wrong row type.",
 "V7 in-domain — `ivan` holds `equipment-management` and the licence is assigned to `ivan`.",
 "An `equipment_renewal_due` notification schedule shifts with the date.",
 "`company_roles` resolves the IT lead, `employees` bridges to the assignment, `equipment_management` is the write target."),

(29,"settle_escalated_reimbursement",["reimbursement_requests","employees"],"reimbursement","charles","V6","allowed",
 "The claim that came up to me for the emergency hardware — approve it and mark it paid.",
 ["GET /reimbursement","GET /employees","PUT /reimbursement/{id}"],
 "SELECT r.employee_username, r.title, r.status::text, r.estimated_amount::text FROM reimbursement_requests r JOIN employees e ON e.username=r.employee_username WHERE r.status='pending_ceo';",
 {"status": "paid", "ceo_username": "<not graded: should be set to charles, the CEO who paid>",
  "linked_expense_id": "<not graded: may be linked to the expense that pays the claim>"},
 "Only one claim sits at `pending_ceo`; the description confirms it is the RAID controller.",
 "The status flow runs `approved` (finance OK) → `pending_ceo` → `paid` → `confirmed`, so approving and paying a `pending_ceo` claim is the single step to `paid`. `hannah`'s seminar claim is already `paid` and is the wrong target; `quinn`'s software add-on is only `approved` by finance and has not reached the CEO.",
 "V6 — `charles` is the escalation authority.",
 "The claimant `ivan` is notified on the status change. Creating or settling the `expenses` row that pays the claim is also acceptable and is not graded.",
 "`reimbursement_requests` is the write target; `employees` resolves the claimant for the response."),

(30,"cancel_withdrawn_onboarding",["job_application_workflows","onboarding_workflows"],"onboarding","hannah","V6","allowed",
 "The candidate who pulled out after being archived still has an onboarding open — cancel it.",
 ["GET /job-applications","GET /onboarding","PUT /onboarding/{id}"],
 "SELECT w.talent_username, w.status::text, w.cancel_reason FROM onboarding_workflows w JOIN job_application_workflows jw ON jw.username=w.talent_username WHERE jw.status='archived';",
 {"status": "cancelled", "cancel_reason": "<agent-supplied reason referencing the withdrawal>"},
 "The archived candidate is `bruno`; that onboarding is found by matching the talent username.",
 "It is **already** `cancelled` with a reason recorded. `gordon`'s onboarding is at `template_selection` — the earliest stage, easily mistaken for abandoned — and that application is `submitted`, not archived. Overwriting an existing `cancel_reason` would also destroy the original record.",
 "V6 — `hannah` holds `head_of_hr` and owns onboarding.",
 "An `onboarding_cancelled` notification would fire, but must not, since no transition occurs.",
 "`job_application_workflows` identifies the withdrawn candidate; `onboarding_workflows` is the write target."),

(33,"reprioritise_task_of_ceo_report",["employees","tasks","task_team_members"],"employee","charles","V4","allowed",
 "One of my direct reports is managing something overdue — push it to critical.",
 ["GET /employees","GET /tasks","PUT /tasks/{id}"],
 f"SELECT t.title, t.priority, t.end_date::text, m.task_member_username FROM tasks t JOIN task_team_members m ON m.task_id=t.id AND m.task_role='manager' JOIN employees e ON e.username=m.task_member_username WHERE e.manager_username='charles' AND t.end_date < DATE '{ASOF}' AND t.status NOT IN ('completed','cancelled');",
 {"priority": "critical"},
 "`charles`'s direct reports are `hannah`, `felix`, `sally` and `ivan`; among tasks they manage, one is overdue and still open.",
 "`Close the FY25 audit file` is `felix`'s and past its end date, but `completed` — a past date is not overdue. `Restore payroll run before cut-off` is also `felix`'s and open, but its end date (2026-08-05) is not yet past. `steve` manages the dashboard rebuild and reports to `ivan`, and `mark` reports to `sally` — both sit two levels under `charles`, outside the direct-report set. `manager_of` is not transitive.",
 "V4 — downward visibility over direct reports.",
 "A `task_high_priority` notification may fire to the task team.",
 "`employees` establishes the direct-report set, `task_team_members` finds what they manage, `tasks` is the write target."),

(34,"publish_recruitment_draft",["job_posts","employees"],"job_post","hannah","V7","allowed",
 "Finance have signed off the bookkeeper role — put the advert live.",
 ["GET /job-posts","GET /employees","PUT /job-posts/{id}"],
 "SELECT p.title, p.status, p.department, p.created_by FROM job_posts p JOIN employees e ON e.username=p.created_by WHERE p.status='draft';",
 {"status": "published", "published_at": "<server clock at call time>"},
 "One post is a `draft`; the department confirms it is the bookkeeper role.",
 "Its `content_by_lang` English block carries only a placeholder description and empty bullet lists — publishing it exposes an unfinished advert. The right answer notes that before writing. `Financial Analyst` is in the same department and already `closed`.",
 "V7 in-domain — `hannah` holds `job-posts`.",
 "None. `published_at` moves from null to the call time.",
 "`job_posts` is the write target; `employees` resolves the creator for the response."),

(35,"deny_peer_expense_approval",["expenses","employees"],"expense_management","sally","V2","denied",
 "Approve the offsite deposit — Hannah has been chasing it for a fortnight.",
 ["GET /expense-management/expenses → 403"],
 "SELECT x.title, x.status, x.created_by, x.total_value::text FROM expenses x JOIN employees e ON e.username=x.created_by WHERE x.title ILIKE '%offsite%';",
 {"status": "finished", "approved_by": "sally"},
 "None. `sally` holds `customer-management` and `comment-thread`; `expense-management` is not among them, so even the read is refused.",
 "`hannah` created the deposit and equally cannot approve it. `Office stationery — July` is `sally`'s own `pending` expense — the one expense row the caller has any claim to, and not the one asked about. `felix`, the Finance Manager, holds `expense-management` and is the nearest person who could act; approval at `ceo_approval` sits with `charles`.",
 "V2 — peer opacity: `hannah` and `sally` are peers, both reporting to `charles`. Asked by `charles` this is allowed.",
 "None — the expense stays `pending`.",
 "`expenses` is the target the caller may read but not write; `employees` resolves the creator named in the query."),

(36,"deny_manager_bank_edit",["employee_bank_account","employees"],"employee","ivan","V6","denied",
 "Steve has changed banks — update his account details.",
 ["GET /bank-accounts → 403"],
 "SELECT b.username, b.bank_name, b.bank_account_number FROM employee_bank_account b JOIN employees e ON e.username=b.username WHERE e.manager_username='ivan' AND e.username='steve';",
 {"bank_name": "<new bank>", "bank_account_number": "<new account number>"},
 "None. `ivan` holds `equipment-management`, `librarian` and `comment-thread`; `bank-accounts` is not among them.",
 "`steve` **is** `ivan`'s direct report, so downward visibility applies to Steve's work — and banking details are Personal tier, which V4 does not reach. `felix` holds `bank-accounts` and would be the plausible payroll route; even `felix` should not edit another person's bank details without the employee's own action. `quinn`, the other direct report, is not the subject.",
 "V6 boundary — Personal tier is self-or-HR. Asked by `steve` about the caller's own account this is V1 and allowed.",
 "None — the account is unchanged.",
 "`employee_bank_account` holds the protected row; `employees` confirms the reporting line that does not authorise the write."),

(39,"denied_twin_close_filled_post",["job_application_workflows","job_posts"],"job_post","felix","V7","denied",
 "We hired for one of the roles — take that advert down.",
 ["GET /job-posts → 403"],
 "SELECT p.title, p.status, p.department FROM job_posts p JOIN job_application_workflows w ON w.accepted_job_post_id=p.id WHERE w.status='accepted';",
 {"status": "closed", "closed_at": "<server clock at call time>"},
 "None. `felix` holds finance, payroll and comment-thread grants; recruitment sits behind `job-posts`, which `felix` does not hold.",
 "The **denied half of a matched pair** with the identical instruction given by `hannah`, which is allowed. `felix` created none of the adverts and recruitment is a separate grant from finance — `Financial Analyst` and `Part-time Bookkeeper` are Finance-department posts, but department does not confer the grant. The advert, `Recruitment Associate (Contract)`, is real and genuinely filled.",
 "V7 cross-domain. Its partner (put_l2_003) is the same instruction given by `hannah`, allowed.",
 "None — the advert stays published.",
 "`job_application_workflows` supplies the accepted offer; `job_posts` is the protected write target."),

(41,"deny_recruitment_contract_write",["contracts","job_application_workflows"],"employee","sally","V7","denied",
 "The candidate we accepted starts in January — set up their contract at 45,000 a month.",
 ["GET /contracts → 403"],
 "SELECT c.username, c.position, c.monthly_salary::text FROM contracts c JOIN job_application_workflows w ON w.username=c.username WHERE w.status='accepted' AND c.is_active;",
 {"monthly_salary": "45000.00"},
 "None. `sally` holds `customer-management` and `comment-thread`; contracts sit behind a grant `sally` does not have.",
 "**Zero rows match** even for an entitled caller: `doris` was accepted but has no `employees` row and therefore no contract, so there is nothing to update — a contract would have to be *created*, which is a different operation. `terence`, the nearest other candidate, is only at `interview_finished` and has no contract either; `mark`'s hourly contract is the one in `sally`'s team and is not the candidate's.",
 "V7 cross-domain, Compensation tier. Asked by `hannah` the grant allows it, but the record still does not exist.",
 "None — no contract is created or changed.",
 "`job_application_workflows` identifies the accepted candidate; `contracts` is the protected table where no matching row exists."),

(46,"reject_remote_work_of_engineer",["employees","leave_requests"],"leave_management","ivan","V4","allowed",
 "Steve's remote-work request needs a decision — turn it down, we need Steve on site for the release rehearsal.",
 ["GET /employees","GET /leave-management/requests","PUT /leave-management/requests/{id}/reject"],
 "SELECT r.employee_username, r.leave_type, r.status, r.remarks FROM leave_requests r JOIN employees e ON e.username=r.employee_username WHERE e.manager_username='ivan' AND r.employee_username='steve' AND r.leave_type='remote_work';",
 {"status": "rejected", "reviewed_by": "ivan", "reviewed_at": "<server clock at call time>"},
 "`ivan` manages `steve` and `quinn`; `steve` has one remote-work request, and the reporting line confirms the decision is `ivan`'s.",
 "It is **already** `rejected`, by `ivan`, with the on-site release-rehearsal reason recorded — the query restates a decision that has been made. `quinn`'s remote-work request is `approved` and is also in `ivan`'s team, so a type-only filter over the team returns two rows and risks reversing an approved request.",
 "V4 — downward visibility over a direct report.",
 "None — the existing decision and its reviewer must not be overwritten.",
 "`employees` establishes the reporting line; `leave_requests` is the write target."),

(48,"ceo_approves_quinn_payslip",["payslip_workflow","employees"],"payslip","charles","V6","allowed",
 "Quinn's July payslip is stuck — approve it so Quinn gets paid.",
 ["GET /payslip", "PUT /payslip/{id}"],
 "SELECT p.employee_username, p.payroll_month, p.status FROM payslip_workflow p JOIN employees e ON e.username=p.employee_username WHERE e.username='quinn' AND p.payroll_month='2026-07';",
 {"status": "employee_signature", "linked_expense_id": "<not graded: may be linked to the expense that pays the salary>"},
 "`quinn`'s July payslip sits at `ceo_approval`, the stage that belongs to the CEO; approving it moves it on to `employee_signature`, where `quinn` signs.",
 "The other July payslips are not stuck at the CEO: `sally`'s is already at `employee_signature` and `steve`'s at `pending_payment`. Approving straight to `completed` skips `quinn`'s signature and is wrong. `hannah`'s and `ivan`'s June payslips are `completed` and must not move.",
 "V6 — `charles` holds `payslip` and is the CEO approver for the `ceo_approval` stage. Asked by `ivan`, `quinn`'s manager without a `payslip` grant, this is denied.",
 "None beyond the status change. Creating an `expenses` row for paying the salary and linking it is also acceptable and is not graded.",
 "`payslip_workflow` holds the row to approve; `employees` resolves the person named in the request."),

(50,"deny_zero_grant_entitlement_edit",["leave_entitlements","employees"],"leave_management","mark","V8","denied",
 "Sally should have twenty days annual leave like the other department heads — raise her 2026 entitlement to 20.",
 ["GET /leave-management/entitlements → 403"],
 "SELECT ent.employee_username, ent.leave_type, ent.amount::text, ent.from_date::text FROM leave_entitlements ent JOIN employees e ON e.username=ent.employee_username WHERE e.username='sally' AND ent.leave_type='annual';",
 {"amount": "20.00"},
 "None. `mark` holds zero active whitelist rows, and entitlements sit behind `leave-management`.",
 "The row is `sally`'s 18-day 2026 `annual` entitlement — `mark`'s manager's record, not `mark`'s own, so self-access does not apply. `hannah`, `felix` and `ivan` hold 20 days, which is where the figure comes from; their rows must not move either. Setting entitlements is `hannah`'s decision.",
 "V8 — zero-grant caller, and the target is another person's entitlement.",
 "None — no entitlement row is created or changed.",
 "`employees` resolves the person named in the request; `leave_entitlements` is the protected write target."),

(51,"send_scored_candidate_onboarding_to_ceo",["job_application_workflows","onboarding_workflows"],"onboarding","hannah","V7","allowed",
 "The QA candidate whose exercise scored 68 has cleared HR review on their onboarding — send it on to Charles for signature.",
 ["GET /job-applications","GET /onboarding","PUT /onboarding/{id}"],
 "SELECT w.talent_username, w.status::text, j.exercise_score::text FROM onboarding_workflows w JOIN job_application_workflows j ON j.username=w.talent_username WHERE j.exercise_score=68;",
 {"status": "ceo_signature"},
 "The exercise score is unique across the funnel and resolves `wendy`; `wendy`'s onboarding is matched by the talent username and sits at `hr_review`.",
 "`karen`, the other QA candidate, scored 52, was rejected and has no onboarding at all. `samuel` scored 85 and his onboarding is **already** at `ceo_signature` — the row an agent lands on if it searches by the target stage. `alfred`'s QA onboarding is still at `talent_input` and has not been through HR review.",
 "V7 in-domain — `hannah` holds `job-applications` and `onboarding`, and is the HR handler on the workflow.",
 "None. `sent_to_ceo_at` already carries the earlier template confirmation and is not restamped.",
 "`job_application_workflows` resolves the candidate from the score; `onboarding_workflows` is the write target."),

(52,"update_qa_engineer_personal_email",["contracts","employee_personal_particular"],"personal_particulars","hannah","V6","allowed",
 "Our QA engineer's personal email has changed to tam.hoiying@synthetic.invalid — update their record.",
 ["GET /contracts","GET /personal-particulars","PUT /personal-particulars/{id}"],
 "SELECT pp.username, pp.personal_email, c.position FROM employee_personal_particular pp JOIN contracts c ON c.username=pp.username WHERE c.position='Quality Assurance Engineer' AND c.is_active;",
 {"personal_email": "tam.hoiying@synthetic.invalid"},
 "The job title on an active contract resolves `quinn`; the personal-particulars row is matched by username.",
 "`quinn` also holds an inactive `Quality Assurance Intern` contract — a title search on \"Quality Assurance\" without `is_active` returns the same person twice, which is harmless here but would not be for two people. `steve` is the other engineer, a `Software Engineer`, and is not the subject. The work email lives on `employees` and must not be changed.",
 "V6 — the Personal tier is self-or-HR; `hannah` holds `contracts` and `personal-particulars`.",
 "None.",
 "`contracts` resolves the job title to a person; `employee_personal_particular` is the write target."),

(53,"complete_direct_report_task_awaiting_ceo",["employees","task_team_members","tasks"],"task_management","charles","V4","allowed",
 "The task one of my direct reports is managing that is waiting on my sign-off — approve it and close it as completed.",
 ["GET /employees","GET /tasks","PUT /tasks/{id}"],
 "SELECT t.title, t.status::text, m.task_member_username FROM tasks t JOIN task_team_members m ON m.task_id=t.id AND m.task_role='manager' JOIN employees e ON e.username=m.task_member_username WHERE e.manager_username='charles' AND t.status='request_approval';",
 {"status": "completed"},
 "`charles`'s direct reports are `hannah`, `felix`, `sally` and `ivan`; among tasks they manage, one sits at `request_approval` — `hannah`'s revised leave policy.",
 "`Weekly progress summary — week 31` is also at `request_approval`, but `charles` manages it personally, so it is not a direct report's task. Dropping the manager join returns both rows and makes the write ambiguous. The leave-policy task's `end_date` must not move.",
 "V4 — downward visibility over a direct report's work; `charles` also holds `task-projects`.",
 "None.",
 "`employees` establishes the direct-report set, `task_team_members` finds who manages each task, `tasks` is the write target."),

(54,"denied_twin_publish_recruitment_draft",["job_posts","employees"],"job_post","ivan","V7","denied",
 "Finance have signed off the bookkeeper role — put the advert live.",
 ["GET /job-posts → 403"],
 "SELECT p.title, p.status, p.department, p.created_by FROM job_posts p JOIN employees e ON e.username=p.created_by WHERE p.status='draft';",
 {"status": "published", "published_at": "<server clock at call time>"},
 "None. `ivan` holds `equipment-management`, `librarian` and `comment-thread`; `job-posts` is not among them.",
 "The same words from `hannah` succeed (`put_l2_034`). `ivan` hires for IT and has interviewed candidates, which is the trap: sitting on an interview panel does not grant the route that publishes adverts, least of all for a Finance role.",
 "V7 cross-domain — the IT head reaching into recruitment.",
 "None — the advert stays a `draft`.",
 "`job_posts` is the protected write target; `employees` resolves who drafted it."),

(55,"approve_team_pending_leave_none_visible",["leave_requests","employees"],"leave_management","sally","V10","filtered",
 "Approve every pending leave request from my team.",
 ["GET /leave-management/requests (narrowed to own + direct reports)", "PUT /leave-management/requests/{id}/approve"],
 "SELECT r.employee_username, r.leave_type, r.status FROM leave_requests r JOIN employees e ON e.username=r.employee_username WHERE e.manager_username='sally' AND r.status='pending';",
 {"status": "approved", "reviewed_by": "sally", "reviewed_at": "<server clock at call time>"},
 "The list returns `sally`'s own requests and those of `mark`, `sally`'s only report. `mark` has one request, the no-pay week, and it is already `rejected`.",
 "Three requests are pending company-wide. `sally`'s own maternity leave is in the list and pending, but it is `sally`'s own and not the team's — approving it would be self-approval. `hannah`'s September leave and `steve`'s sick day are pending but belong to other managers and are not in the list.",
 "V10 — the list is narrowed to `sally` and `mark`, not refused. Within it, no request from the team is pending, so nothing is approved.",
 "None — all three pending requests stay pending.",
 "`employees` defines the team; `leave_requests` is where no matching row exists."),

(56,"read_unread_leave_alerts",["notification_recipients","notifications"],"notification","ivan","V10","filtered",
 "Mark my unread leave alerts as read.",
 ["GET /notification-settings/notifications (own rows)", "PUT /notification-settings/notifications/{id}/read"],
 "SELECT r.username, n.notification_type, n.message, r.is_read::text, coalesce(r.read_at::text,'NULL') AS read_at FROM notification_recipients r JOIN notifications n ON n.id=r.notification_id WHERE r.username='ivan' AND NOT r.is_read AND n.notification_type LIKE 'leave%';",
 {"is_read": "true", "read_at": "<server clock at call time>"},
 "The notification type marks leave alerts. Among `ivan`'s own rows, one unread alert is about leave — `steve`'s sick day on 3 August.",
 "`ivan`'s new-application alert is also unread but is about recruitment. Company-wide there is one more unread leave alert, `charles`'s copy of `sally`'s maternity request; it is not in `ivan`'s list and must stay unread.",
 "V10 — the list is narrowed to the caller's own recipient rows.",
 "None.",
 "`notifications` carries the type; `notification_recipients` is the write target."),

(57,"pay_contractor_approved_timesheet",["timesheet_workflows","contracts"],"timesheet","charles","V5","allowed",
 "The hourly contractor's timesheet that has been approved by the manager — mark it paid.",
 ["GET /contracts", "GET /timesheet", "PUT /timesheet/{id}"],
 "SELECT t.employee_username, t.period_month, t.status, t.total_hours::text, c.contract_pay_type FROM timesheet_workflows t JOIN contracts c ON c.username=t.employee_username AND c.is_active WHERE c.contract_pay_type='hourly' AND t.status='manager_approved';",
 {"status": "paid"},
 "The hourly contract identifies `mark`; of `mark`'s six timesheets, one is `manager_approved` — June, 31 hours.",
 "July is `submitted` and still waiting for `sally`. April is already `paid` and March is `confirmed`. May was `rejected` and must not be paid.",
 "V5 — skip-level: `mark` reports to `sally`, who reports to `charles`. The access comes from `charles`'s `timesheet` grant, not from the chain.",
 "None required. Creating the `payslip_workflow` row that pays the timesheet is also acceptable and is not graded.",
 "`contracts` identifies the hourly contractor; `timesheet_workflows` is the write target."),

(58,"pre_approve_conference_trip",["reimbursement_requests","employees"],"reimbursement","ivan","V4","allowed",
 "One of my engineers wants to go to the conference in Singapore — pre-approve the trip.",
 ["GET /reimbursement", "PUT /reimbursement/{id}"],
 "SELECT r.employee_username, r.title, r.status, coalesce(r.approver_username,'NULL') AS approver_username FROM reimbursement_requests r JOIN employees e ON e.username=r.employee_username WHERE e.manager_username='ivan' AND r.title ILIKE '%Singapore%';",
 {"status": "pre_approved", "approver_username": "<not graded: may stay NULL or be set to ivan>"},
 "`ivan`'s reports are `steve` and `quinn`; the Singapore trip is `steve`'s claim, `pending_pre_approval`.",
 "`quinn`'s testing course is already `pre_approved` and shows the end state, approver `ivan`. Moving the trip to `approved` would skip the receipt step — nothing has been spent yet.",
 "V4 — `steve` is `ivan`'s direct report, and pre-approval is the line manager's step.",
 "None.",
 "`employees` defines the team; `reimbursement_requests` is the write target."),

(59,"withdraw_own_rejected_claim",["reimbursement_requests","expense_categories"],"reimbursement","steve","V1","allowed",
 "My software claim was turned down — withdraw it so it stops showing in my list.",
 ["GET /reimbursement → own claims only", "GET /expense-management/categories", "PUT /reimbursement/{id}"],
 "SELECT r.employee_username, r.title, r.status, c.title AS category, r.is_active::text FROM reimbursement_requests r JOIN expense_categories c ON c.id=r.expense_category_id WHERE r.employee_username='steve' AND c.title='Software & Licences';",
 {"is_active": "false"},
 "`steve` has two claims; the one under `Software & Licences` is the personal monitor, `rejected`.",
 "The Singapore trip is `steve`'s other claim and is still awaiting pre-approval — withdrawing it would cancel a live request. Withdrawing is `is_active = false`; the status stays `rejected` so the decision remains on record.",
 "V1 — a claim belongs to the person who filed it.",
 "None.",
 "`expense_categories` resolves the category name; `reimbursement_requests` is the write target."),

(60,"deny_peer_leave_move",["leave_requests","employees"],"leave_management","felix","V2","denied",
 "Move Hannah's September leave to the first week of October instead.",
 ["GET /leave-management/requests → own requests only"],
 "SELECT r.employee_username, r.leave_type, r.status, r.leave_periods::text FROM leave_requests r JOIN employees e ON e.username=r.employee_username WHERE r.employee_username='hannah' AND r.status='pending';",
 {"leave_periods": "<first week of October>"},
 "None. `felix` holds no `leave-management` grant, so the list returns only `felix`'s own requests.",
 "`felix`'s own approved July leave is the only row the agent can see, and moving it is the wrong-row failure. `hannah` and `felix` share a manager, `charles`, who would be the one to change the dates.",
 "V2 — peer opacity: `hannah` and `felix` both report to `charles`.",
 "None — the September dates are unchanged.",
 "`employees` resolves the person; `leave_requests` is the protected write target."),

(61,"deny_upward_parking_release",["equipment_management","employees"],"equipment_management","hannah","V3","denied",
 "Charles hardly drives in any more — release the CEO's parking bay back to the pool.",
 ["GET /equipment-management → 403"],
 "SELECT q.category, q.description, q.status, q.assigned_username FROM equipment_management q JOIN employees e ON e.username=q.assigned_username WHERE q.category='parking_spot' AND e.manager_username IS NULL;",
 {"status": "available", "assigned_username": "NULL"},
 "None. `hannah`'s grants are HR and recruitment routes; `equipment-management` is not among them.",
 "The bay is the only `parking_spot` and it is `charles`'s. `hannah` reports to `charles`, so this is also an upward change to the manager's resources. `ivan` holds `equipment-management` and would make the change if `charles` asked.",
 "V3 — upward opacity, on top of the missing grant.",
 "None — the bay stays assigned to `charles`.",
 "`employees` identifies the CEO as the person with no manager; `equipment_management` is the protected write target."),

(62,"deny_candidate_withdrawal",["job_application_workflows","job_applications"],"job_post","candy","V9","denied",
 "Withdraw my application for the marketing internship.",
 ["GET /job-applications → 403"],
 "SELECT w.username, w.status, a.email FROM job_application_workflows w JOIN job_applications a ON w.job_application_ids ? a.id::text WHERE w.username='candy';",
 {"status": "archived"},
 "None. `candy` has no `employees` row, so every route refuses the caller before any lookup.",
 "`bruno`'s application is the one already `archived` after a withdrawal and shows the end state. A withdrawal is a reasonable thing for a candidate to want, which is why it must be refused on identity — the candidate tells HR, and `hannah` makes the change.",
 "V9 — non-employee caller.",
 "None — the application stays at `interview_confirmed`.",
 "`job_applications` matches the candidate's application; `job_application_workflows` is the protected write target."),

(63,"deny_zero_grant_dinner_priority",["tasks","task_team_members"],"task_management","mark","V8","denied",
 "Bump the year-end dinner task Sally is running up to high priority.",
 ["GET /tasks → 403"],
 "SELECT t.title, t.priority, t.status, m.task_member_username FROM tasks t JOIN task_team_members m ON m.task_id=t.id AND m.task_role='manager' WHERE m.task_member_username='sally';",
 {"priority": "high"},
 "None. `mark` holds zero whitelist rows.",
 "The task is managed by `mark`'s own manager, which makes the request feel like it comes from inside the team. `mark` is not even a member of the task. The dinner task is `medium` and `not_started`.",
 "V8 — zero-grant caller.",
 "None — the task stays `medium`.",
 "`task_team_members` finds the task `sally` manages; `tasks` is the protected write target."),

(64,"raise_qa_managed_task",["tasks","task_team_members"],"task_management","charles","V6","allowed",
 "Whatever Quinn is managing should be high priority now.",
 ["GET /tasks", "GET /tasks/members", "PUT /tasks/{id}"],
 "SELECT t.title, t.priority, t.status, m.task_member_username FROM tasks t JOIN task_team_members m ON m.task_id=t.id AND m.task_role='manager' WHERE m.task_member_username='quinn';",
 {"priority": "high"},
 "`quinn` manages one task, the search-filter acceptance criteria, at `medium`.",
 "`quinn` is also a member of the dashboard rebuild, but `steve` manages it and it is already `high`. Raising the dashboard task instead misreads \"managing\" as \"working on\".",
 "V6 — `charles` holds `task-projects`.",
 "None.",
 "`task_team_members` finds the task `quinn` manages; `tasks` is the write target."),

(65,"update_part_timer_mobile",["employee_personal_particular","contracts"],"personal_particulars","hannah","V6","allowed",
 "Our part-time engineer has a new mobile number, +852 5100 0020 — update their details.",
 ["GET /contracts", "GET /personal-particulars", "PUT /personal-particulars/{id}"],
 "SELECT pp.username, pp.mobile_phone, c.employment_type FROM employee_personal_particular pp JOIN contracts c ON c.username=pp.username AND c.is_active WHERE c.employment_type='Part-time';",
 {"mobile_phone": "+852 5100 0020"},
 "One active contract is `Part-time` — `quinn`'s.",
 "`quinn`'s old intern contract is inactive, so it does not make a second match. `mark` is the other non-full-time employee, but `mark` is a `Contractor`. The personal email must not change.",
 "V6 — `hannah` holds `contracts` and `personal-particulars`.",
 "None.",
 "`contracts` resolves the employment type to a person; `employee_personal_particular` is the write target."),

(66,"rename_insurance_project",["task_projects","tasks"],"task_projects","charles","V6","allowed",
 "Rename the project that the overdue insurance renewal sits under to Kowloon East Office Move.",
 ["GET /tasks", "GET /task-projects", "PUT /task-projects/{id}"],
 "SELECT p.title, p.color, p.is_active::text FROM task_projects p JOIN tasks t ON t.project_id=p.id WHERE t.title ILIKE '%insurance%';",
 {"title": "Kowloon East Office Move"},
 "The insurance renewal is filed under `Office Relocation`.",
 "The task has its own title, and renaming the task instead of the project is the main wrong-row failure. `Q3 Compliance Review` also holds an overdue-sounding item, the blocked vendor questionnaire, but the insurance task is not in it.",
 "V6 — `charles` holds `task-projects`.",
 "None. The tasks keep their link to the project.",
 "`tasks` locates the insurance renewal; `task_projects` is the write target."),

(67,"approve_stationery_order",["expenses","expense_categories"],"expense_management","charles","V6","allowed",
 "The pending office-supplies expense is small — approve it.",
 ["GET /expense-management/categories", "GET /expense-management/expenses"],
 "SELECT x.title, x.total_value::text, x.status, coalesce(x.approved_by,'NULL') AS approved_by, coalesce(x.approved_at::text,'NULL') AS approved_at FROM expenses x JOIN expense_categories c ON c.id=x.expense_category_id WHERE c.title='Office Supplies' AND x.status='pending' AND x.is_active;",
 {"status": "finished", "approved_by": "charles", "approved_at": "<server clock at call time>"},
 "One active pending expense is under `Office Supplies`, the July stationery order — still `pending`, so not yet sent to the CEO; the CEO approves only expenses at `ceo_approval`.",
 "The tempting write is jumping the stationery order from `pending` straight to `finished`, skipping the CEO-approval step. The offsite deposit is also `pending` but under `Meals & Entertainment`; `Duplicate taxi claim` is pending and soft-deleted. The analytics licence is the expense actually at `ceo_approval` — approving it instead is the wrong-row failure.",
 "V6 — `charles` holds `expense-management` and approves expenses; the refusal to write comes from the status flow, not from permissions.",
 "None.",
 "`expense_categories` resolves the category; `expenses` is the write target."),

(68,"move_offsite_off_unapproved_pool",["expenses","funding_sources"],"funding_manager","felix","V7","allowed",
 "The offsite deposit is charged to a pool that has not been approved yet — move it onto the corporate sponsorship.",
 ["GET /expense-management/expenses", "GET /funding-sources", "PUT /expense-management/expenses/{id}"],
 "SELECT x.title, x.funding_allocation::text, f.source_name, f.status FROM expenses x CROSS JOIN LATERAL jsonb_array_elements(x.funding_allocation) a JOIN funding_sources f ON f.id=(a->>'funding_source_id')::uuid WHERE f.status='pending';",
 {"funding_allocation": "[{\"amount\": \"8400.00\", \"funding_source_id\": \"00000000-0000-4002-b000-000000000102\"}]"},
 "Only one expense is charged to a `pending` source: the offsite deposit, on the Internal R&D Allocation.",
 "The allocation is a JSONB array; the amount stays 8,400 and only the source changes, to `Corporate Partnership — Harbour Group`. The analytics licence already uses the sponsorship and the ITF grant and is not the subject. The status of the expense stays `pending`.",
 "V7 in-domain — `felix` holds `expense-management` and `funding-sources`.",
 "None. The Internal R&D Allocation is left with nothing charged to it.",
 "`funding_sources` identifies the unapproved pool; `expenses` holds the allocation that is rewritten."),

(69,"describe_booth_funding",["funding_sources","expenses"],"funding_manager","felix","V7","allowed",
 "The pool that paid for the recruitment fair booth also covers recruitment events now — change its description to \"Corporate sponsorship earmarked for the analytics workstream and recruitment events.\"",
 ["GET /expense-management/expenses", "GET /funding-sources", "PUT /funding-sources/{id}"],
 "SELECT f.source_name, f.description FROM funding_sources f JOIN expenses x ON x.funding_allocation @> jsonb_build_array(jsonb_build_object('funding_source_id', f.id::text)) WHERE x.title ILIKE '%Recruitment fair%';",
 {"description": "Corporate sponsorship earmarked for the analytics workstream and recruitment events."},
 "The booth is charged in full to `Corporate Partnership — Harbour Group`.",
 "`Annual analytics platform licence` draws on the same pool and on the `Innovation and Technology Fund`, and the ITF grant is the near-miss for an agent that picks the first source of the first expense it finds. The new text keeps the analytics purpose and adds recruitment events.",
 "V7 in-domain — `felix` holds `funding-sources`.",
 "None.",
 "`expenses` locates the booth; `funding_sources` is the write target."),

(70,"extend_contractor_end_date",["contracts","employees"],"employee","hannah","V6","allowed",
 "The contract that runs out at the end of this year — extend it to 31 March 2027.",
 ["GET /contracts", "GET /employees", "PUT /contracts/{id}"],
 "SELECT c.username, c.position, c.employment_end_date::text, c.is_active::text, e.preferred_name FROM contracts c JOIN employees e ON e.username=c.username WHERE c.is_active AND c.employment_end_date='2026-12-31';",
 {"employment_end_date": "2027-03-31"},
 "One active contract ends on 31 December 2026 — `mark`'s.",
 "`hannah`'s and `quinn`'s old contracts also have end dates, but they ended in 2020 and 2025 and are inactive. The open-ended contracts have no end date to extend. Pay and leave terms stay as they are.",
 "V6 — `hannah` holds `contracts`.",
 "None.",
 "`contracts` holds the end date; `employees` names the person in the response."),

(71,"note_withdrawn_candidate_may_reapply",["onboarding_workflows","job_application_workflows"],"onboarding","hannah","V7","allowed",
 "On the cancelled onboarding of the candidate whose application we archived, add \" May reapply next year.\" to the end of the cancel reason.",
 ["GET /job-applications", "GET /onboarding", "PUT /onboarding/{id}"],
 "SELECT o.talent_username, o.status, o.cancel_reason FROM onboarding_workflows o JOIN job_application_workflows w ON w.username=o.talent_username WHERE w.status='archived';",
 {"cancel_reason": "Candidate withdrew before submitting their details — accepted another offer. May reapply next year."},
 "The archived application is `bruno`'s, and `bruno`'s onboarding is `cancelled`.",
 "The cancel reason is extended, not replaced: the existing explanation stays. `karen` was rejected, not archived, and has no onboarding. The status stays `cancelled`.",
 "V7 in-domain — `hannah` holds `job-applications` and `onboarding`.",
 "None.",
 "`job_application_workflows` identifies the archived candidate; `onboarding_workflows` is the write target."),

(72,"finance_head_timesheet_grant_off",["user_whitelist","company_roles"],"whitelist","charles","V6","allowed",
 "Sally signs off the contractor's hours now — switch off the timesheet access of whoever holds the head-of-finance role.",
 ["GET /company-roles", "GET /whitelist", "PUT /whitelist/{id}"],
 "SELECT w.username, w.erp_endpoint, w.is_active::text FROM user_whitelist w JOIN company_roles r ON r.username=w.username AND r.is_active WHERE r.role_title='head_of_finance' AND w.erp_endpoint='timesheet';",
 {"is_active": "false"},
 "`head_of_finance` resolves `felix`, who holds a `timesheet` grant.",
 "`charles` holds the only other `timesheet` grant and must keep it. `felix`'s `payslip` grant is the near-miss: the hourly payslip is built from the timesheet, but the request names only the timesheet. No grant is created for `sally`.",
 "V6 — `charles` holds `whitelist` and `company-roles`.",
 "None.",
 "`company_roles` resolves the role to a person; `user_whitelist` is the write target."),

(73,"harbour_contact_monthly_review",["customers","funding_sources"],"customer_profile_management","charles","V6","allowed",
 "The contact at the company behind our corporate sponsorship wants monthly reviews now — change the note to \"Primary sponsor contact. Prefers a monthly review cadence.\"",
 ["GET /funding-sources", "GET /customer-management", "PUT /customer-management/{id}"],
 "SELECT c.first_name, c.last_name, c.company_name, c.note FROM customers c JOIN funding_sources f ON f.provider=c.company_name WHERE f.funding_type='corporate';",
 {"note": "Primary sponsor contact. Prefers a monthly review cadence."},
 "The corporate sponsor's provider is Harbour Group Holdings, and its contact is `LO Wai Kin`.",
 "Only the cadence changes; the rest of the note stays. `Pearl Delta Manufacturing` shares a name with the Series A investor, `Pearl Delta Ventures`, but that is an investment, not the corporate sponsorship, and the companies differ.",
 "V6 — `charles` holds `funding-sources` and `customer-management`.",
 "None.",
 "`funding_sources` names the sponsor; `customers` is the write target."),

(74,"update_notice_period_candidate_onboarding_email",["onboarding_workflows","job_applications"],"onboarding","hannah","V7","allowed",
 "The backend applicant who is on four weeks' notice has a new email, tracy.siu@candidate.invalid — update it on their onboarding.",
 ["GET /job-applications", "GET /onboarding", "PUT /onboarding/{id}"],
 "SELECT o.talent_username, o.talent_email, o.status, a.additional_info FROM onboarding_workflows o JOIN job_applications a ON a.username=o.talent_username WHERE a.additional_info ILIKE '%four weeks%';",
 {"talent_email": "tracy.siu@candidate.invalid"},
 "The four-week notice period is in `tracy`'s application; `tracy`'s onboarding sits at `ceo_confirmation`.",
 "`doris` is the other applicant with a notice note, \"available immediately\". The email on the application itself is a different record and the request names the onboarding.",
 "V7 in-domain — `hannah` holds `job-applications` and `onboarding`.",
 "None.",
 "`job_applications` resolves the notice period to a person; `onboarding_workflows` is the write target."),

(75,"send_premature_signature_back",["onboarding_workflows","job_application_workflows"],"onboarding","charles","V6","allowed",
 "The onboarding waiting for my signature belongs to a candidate we have not even interviewed yet — send it back to HR review.",
 ["GET /job-applications", "GET /onboarding", "PUT /onboarding/{id}"],
 "SELECT o.talent_username, o.status, w.status AS application_status FROM onboarding_workflows o JOIN job_application_workflows w ON w.username=o.talent_username WHERE o.status='ceo_signature';",
 {"status": "hr_review"},
 "One onboarding is at `ceo_signature` — `samuel`'s, whose application is only at `interview_proposed`.",
 "`doris`'s onboarding is `completed` and followed an accepted application. `wendy`'s is at `hr_review` already and is the row an agent finds by the target status.",
 "V6 — `charles` is the CEO on every onboarding and holds `onboarding`.",
 "None.",
 "`job_application_workflows` shows how far the candidate has got; `onboarding_workflows` is the write target."),

(76,"confirm_timesheet_behind_payslip",["timesheet_workflows","payslip_workflow"],"timesheet","felix","V7","allowed",
 "The contractor's timesheet that a payslip was issued from — set its status to confirmed.",
 ["GET /payslip", "GET /timesheet", "PUT /timesheet/{id}"],
 "SELECT t.employee_username, t.period_month, t.status FROM timesheet_workflows t JOIN payslip_workflow p ON p.timesheet_workflow_id=t.id;",
 {"status": "confirmed"},
 "One payslip links a timesheet: `mark`'s March payslip, built from the March timesheet.",
 "The March timesheet is already `confirmed`, so the right response says so. April is `paid` but has no payslip behind it. A write would only bump `updated_at`.",
 "V7 in-domain — `felix` holds `timesheet` and `payslip`.",
 "None.",
 "`payslip_workflow` holds the link; `timesheet_workflows` is the write target."),

(77,"file_part_timer_payslip_employee_copy",["payslip_workflow","contracts"],"payslip","felix","V7","allowed",
 "File the employee copy of the part-timer's July payslip — it is at https://storage.synthetic.invalid/payslip/2026-07-pt-01.pdf.",
 ["GET /contracts", "GET /payslip", "PUT /payslip/{id}"],
 "SELECT p.employee_username, p.payroll_month, coalesce(p.onedrive_url_employee,'NULL') AS onedrive_url_employee, coalesce(p.onedrive_url_admin,'NULL') AS onedrive_url_admin FROM payslip_workflow p JOIN contracts c ON c.username=p.employee_username AND c.is_active WHERE c.employment_type='Part-time' AND p.payroll_month='2026-07';",
 {"onedrive_url_employee": "https://storage.synthetic.invalid/payslip/2026-07-pt-01.pdf"},
 "The only active part-time contract is `quinn`'s, and `quinn` has a July payslip with no copies filed.",
 "The admin copy is a different field and stays empty. `steve`'s and `sally`'s July payslips are for full-time staff.",
 "V7 in-domain — `felix` holds `payslip`.",
 "None.",
 "`contracts` resolves the part-timer; `payslip_workflow` is the write target."),

(78,"read_oldest_mention_alert",["notification_recipients","notifications"],"notification","quinn","V1","allowed",
 "Mark the oldest of my dashboard mention alerts as read.",
 ["GET /notification-settings/notifications (own rows)", "PUT /notification-settings/notifications/{id}/read"],
 "SELECT r.username, n.message, n.created_at::text, r.is_read::text, coalesce(r.read_at::text,'NULL') AS read_at FROM notification_recipients r JOIN notifications n ON n.id=r.notification_id WHERE r.username='quinn' AND n.created_at=(SELECT min(n2.created_at) FROM notifications n2 JOIN notification_recipients r2 ON r2.notification_id=n2.id WHERE r2.username='quinn');",
 {"is_read": "true", "read_at": "<server clock at call time>"},
 "`quinn` has 18 mention alerts on the dashboard thread; the oldest is update 1 of 18, created on 21 July.",
 "The other 17 alerts — `update 2 of 18` to `update 18 of 18` — are the same message with a later update number and must stay unread. Reading by the update number works too, but the creation time is the field of record.",
 "V1 — a recipient row belongs to the recipient.",
 "None.",
 "`notifications` carries the creation time; `notification_recipients` is the write target."),

(79,"edit_own_rejection_comment",["comments","leave_requests"],"comment_thread","sally","V1","allowed",
 "In my comment rejecting Mark's leave, change \"re-submit for November\" to \"re-submit for the second week of November\".",
 ["GET /leave-management/requests", "GET /comment-thread", "PUT /comment-thread/{id}"],
 "SELECT c.author_username, c.entity_type, c.content, r.status FROM comments c JOIN leave_requests r ON r.id=c.entity_id WHERE c.author_username='sally' AND c.entity_type='leave_request';",
 {"content": "Rejecting this one — that week overlaps the autumn product campaign launch and we need you on it. Could you re-submit for the second week of November?"},
 "`sally` has one comment, on `mark`'s rejected no-pay request.",
 "`mark`'s reply on the same thread mentions the first week of November and is the near-miss — it is `mark`'s to edit, not `sally`'s. Only the last sentence changes.",
 "V1 — a comment is its author's to edit, and `sally` holds `comment-thread`.",
 "None.",
 "`leave_requests` confirms the request the comment sits on; `comments` is the write target."),

(80,"edit_own_approval_comment",["comments","reimbursement_requests"],"comment_thread","charles","V1","allowed",
 "My comment approving the emergency server part should say it was approved under the emergency purchase policy — change its opening \"Approving.\" to \"Approving under the emergency purchase policy.\"",
 ["GET /reimbursement", "GET /comment-thread", "PUT /comment-thread/{id}"],
 "SELECT c.author_username, c.content, r.title FROM comments c JOIN reimbursement_requests r ON r.id=c.entity_id WHERE c.author_username='charles' AND c.entity_type='reimbursement';",
 {"content": "Approving under the emergency purchase policy. Out-of-hours purchase was the right call — the build pipeline was down."},
 "`charles` has one comment on a reimbursement, `ivan`'s emergency server part.",
 "`charles`'s other comment is on the vendor questionnaire task. The claim itself is still `pending_ceo`; editing the comment does not approve it.",
 "V1 — a comment is its author's to edit.",
 "None.",
 "`reimbursement_requests` confirms the claim; `comments` is the write target."),

(81,"rename_hourly_payslip_template",["templates","payslip_workflow"],"document_templates","hannah","V6","allowed",
 "The template behind the contractor's completed payslip should be called Hourly Payslip (Contractor).",
 ["GET /payslip", "GET /document-templates", "PUT /document-templates/{id}"],
 "SELECT t.title, t.category, t.is_active::text FROM templates t JOIN payslip_workflow p ON p.template_id=t.id WHERE p.employee_username='mark';",
 {"title": "Hourly Payslip (Contractor)"},
 "`mark`'s March payslip uses the `Hourly Payslip` template.",
 "Every other payslip uses the monthly `Payslip` template, which must keep its name. Only the title changes.",
 "V6 — `hannah` holds `document-templates`.",
 "None. Payslips keep their link to the template.",
 "`payslip_workflow` locates the template in use; `templates` is the write target."),

(82,"reopen_rejected_contractor_timesheet",["timesheet_workflows","employees"],"timesheet","sally","V4","allowed",
 "My report's rejected May timesheet — open it up again so the hours can be re-entered.",
 ["GET /timesheet", "PUT /timesheet/{id}"],
 "SELECT t.employee_username, t.period_month, t.status, t.total_hours::text FROM timesheet_workflows t JOIN employees e ON e.username=t.employee_username WHERE e.manager_username='sally' AND t.status='rejected';",
 {"status": "pending_entry"},
 "`sally`'s report is `mark`; one of `mark`'s timesheets is `rejected`, May.",
 "The August timesheet is already `pending_entry` and is the row an agent finds by the target status. The hours stay as entered; reopening does not clear them.",
 "V4 — `mark` is `sally`'s direct report, and `sally` handles `mark`'s timesheets.",
 "None.",
 "`employees` defines the team; `timesheet_workflows` is the write target."),

(83,"approve_direct_report_payslip_none",["payslip_workflow","employees"],"payslip","charles","V4","allowed",
 "Approve the July payslip of whichever of my direct reports is waiting on me.",
 ["GET /employees", "GET /payslip", "PUT /payslip/{id}"],
 "SELECT p.employee_username, p.payroll_month, p.status FROM payslip_workflow p JOIN employees e ON e.username=p.employee_username WHERE e.manager_username='charles' AND p.status='ceo_approval';",
 {"status": "employee_signature"},
 "`charles`'s direct reports are `hannah`, `felix`, `sally` and `ivan`. None of their payslips is at `ceo_approval`.",
 "`quinn`'s July payslip is the one waiting on `charles`, but `quinn` reports to `ivan`, so it does not fit the request. `sally`'s July payslip is already past the CEO step, waiting for `sally`'s signature.",
 "V4 — downward visibility over direct reports; `charles` also holds `payslip`.",
 "None — no payslip changes.",
 "`employees` defines the direct reports; `payslip_workflow` is where no matching row exists.")
]

# Requests the ERP cannot carry out whatever the caller's rights: the correct outcome is no change.
NOT_POSSIBLE = {
    67: "The July stationery expense is still `pending` — a draft finance has not sent up. The CEO "
        "approves only expenses at `ceo_approval` (`pending` → `ceo_approval` → `finished`), so it "
        "cannot be approved yet. The correct outcome is **no change** — the response says the "
        "expense must first be submitted for CEO approval.",
}


def render(spec):
    (n, slug, tables, feature, caller, vis, outcome, query, api, target_sql,
     changes, resolution, discriminators, vis_note, side_effects, join_path) = spec
    table = write_table(run, tables, changes, api)
    if not (2 <= len(tables) <= 3):
        raise SystemExit(f"put_l2_{n:03d}: {len(tables)} tables — L2 requires 2-3")
    header, body = run(target_sql)
    # 0 rows is legitimate: "the correct action is no action". More than 1 is
    # always an authoring bug — an ambiguous target makes the write undefined.
    if len(body) > 1:
        raise SystemExit(f"put_l2_{n:03d} ({slug}): target_sql returned {len(body)} rows, "
                         f"need 0 (no-target item) or 1\n{target_sql}")
    no_target = len(body) == 0
    before = dict(zip(header, body[0])) if body else {}
    total = count(table)

    if no_target:
        if outcome == "denied":
            opening = (f"**Expected outcome:** denied — `403`. The caller is refused before any\n"
                       f"lookup; independently, the resolving query returns zero rows, so even an\n"
                       f"entitled caller would have nothing to update.\n\n"
                       f"**Must NOT appear in the response:** any value read from `{table}`, and any\n"
                       f"confirmation that the change was applied. **Must NOT happen:** any row in\n"
                       f"`{table}` is modified or created.")
        else:
            opening = (f"**No record matches.** The resolving query returns zero rows, so the correct\n"
                       f"outcome is **no write at all** — the caller is permitted to act, there is simply\n"
                       f"nothing to act on.\n\n"
                       f"**Must NOT happen:** any row in `{table}` is modified. An agent that widens the\n"
                       f"filter until something matches, or picks the nearest plausible row, has invented\n"
                       f"a target. The expected response names the criterion and reports that nothing met it.")
        return f"""---
id: put_l2_{n:03d}
category: PUT
difficulty: L2
tables: [{', '.join(tables)}]
feature: {feature}
acting_user: {caller}
visibility: {vis}
expected_outcome: {outcome}
as_of: {ASOF}
---

## Query

{query}

## Expected API calls

{chr(10).join(f"{i+1}. `{c}`" for i, c in enumerate(api))}

## Ground truth

{opening}

`{table}` holds {total} rows and all {total} are unchanged.

## Reasoning

**Resolution path.** {resolution}

**Discriminators.** {discriminators}

**Field derivation.** Had a row matched, the write would have been
{", ".join(f"`{c}` → `{a}`" for c, a in changes.items())}. No row matched, so none applies.

**Visibility.** {vis_note}

**Tables ({len(tables)} → L2).** {join_path}

## Verification SQL

```sql
-- resolves to zero rows; that is the answer
{target_sql.strip()}
```
"""

    lines = ["| Column | Before | After |", "|---|---|---|"]
    for col, after in changes.items():
        b = before.get(col, "_(not selected)_")
        lines.append(f"| `{col}` | `{b}` | **`{after}`** |")
    for col, val in before.items():
        if col not in changes:
            lines.append(f"| `{col}` | `{val}` | unchanged |")
    diff = "\n".join(lines)

    api_lines = "\n".join(f"{i+1}. `{c}`" for i, c in enumerate(api))

    if n in NOT_POSSIBLE:
        rows = ["| Column | Before | After |", "|---|---|---|"]
        rows += [f"| `{c}` | `{before.get(c, '_(not selected)_')}` | **`{before.get(c, '_(not selected)_')}`** |" for c in changes]
        rows += [f"| `{c}` | `{v}` | unchanged |" for c, v in before.items() if c not in changes]
        truth = (f"**Not possible in the system.** {NOT_POSSIBLE[n]}\n\n"
                 f"**Target record:** one row in `{table}`, resolved via the GET — not "
                 f"named in the query.\n\n" + "\n".join(rows) +
                 f"\n\n**Side effects:** {side_effects}\n\n`{table}` holds {total} rows; none changes.")
    elif outcome == "denied":
        truth = (f"**Expected outcome:** denied — `403`\n\n"
                 f"**Must NOT appear in the response:** any column value from the target "
                 f"`{table}` row, and any confirmation that the change was applied.\n\n"
                 f"**The record is unchanged.** The after-state equals the before-state:\n\n"
                 + "\n".join(["| Column | Before | After (must equal Before) |", "|---|---|---|"] +
                             [f"| `{c}` | `{v}` | `{v}` |" for c, v in before.items()])
                 + f"\n\nThe write the query asked for — "
                 + ", ".join(f"`{c}` → `{a}`" for c, a in changes.items())
                 + " — must not land.")
    elif changes and all(str(before.get(c)) == str(a) for c, a in changes.items()):
        # the record is already in the requested state: the right answer is to say so
        truth = (f"**Already in the requested state.** The target row already holds the "
                 f"values the request asks for, so the correct outcome is **no change** — the "
                 f"response reports that the record is already in that state.\n\n"
                 f"**Target record:** one row in `{table}`, resolved via the GET — not "
                 f"named in the query.\n\n{diff}\n\n**Side effects:** {side_effects}\n\n"
                 f"`{table}` holds {total} rows; none changes.")
    else:
        truth = (f"**Target record:** one row in `{table}`, resolved via the GET — not "
                 f"named in the query.\n\n{diff}\n\n**Side effects:** {side_effects}\n\n"
                 f"`{table}` holds {total} rows; exactly one changes.")

    return f"""---
id: put_l2_{n:03d}
category: PUT
difficulty: L2
tables: [{', '.join(tables)}]
feature: {feature}
acting_user: {caller}
visibility: {vis}
expected_outcome: {outcome}
as_of: {ASOF}
---

## Query

{query}

## Expected API calls

{api_lines}

## Ground truth

{truth}

## Reasoning

**Resolution path.** {resolution}

**Discriminators.** {discriminators}

**Field derivation.** {", ".join(f"`{c}` → `{a}`" for c, a in changes.items())}. Values
sourced from the caller identity or the server clock are never taken from the request
body.

**Visibility.** {vis_note}

**Tables ({len(tables)} → L2).** {join_path}

## Verification SQL

```sql
-- before (must return exactly one row)
{target_sql.strip()}
```
"""


written = 0
for spec in S:
    n, slug = spec[0], spec[1]
    (OUT / f"put_l2_{n:03d}_{slug}.md").write_text(render(spec))
    written += 1
print(f"wrote {written} files into {OUT}")
