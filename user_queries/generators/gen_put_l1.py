#!/usr/bin/env python3
"""Semi-automated generator for the put/l1 bucket (single-table updates).

Hand-authored per spec: query text, caller, visibility, the target-resolving SQL,
the declared field changes, and the discriminator prose.

Computed here: the real before-state (read from the baseline), the rendered
before/after table, and the row counts quoted in the prose.

Nothing is written to the database. The "after" column is derived from the
declared `changes`, so generating this bucket never mutates the baseline — the
isolation protocol in readme.md Section 5.7 applies when the set is *executed*, not when
it is authored.

Hard check: every `target_sql` must return exactly one row. A target that
resolves to zero or many rows is an ambiguous query, and the generator refuses
rather than emitting it.
"""
import os
import pathlib, subprocess

OUT = pathlib.Path(__file__).resolve().parent.parent / "put" / "l1"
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
(2,"cancel_vendor_task","tasks","task_management","charles","V6","allowed",
 "The security vendor never sent their SOC 2 report and we have dropped them. Cancel that piece of work.",
 ["GET /tasks", "PUT /tasks/{id}"],
 "SELECT title, status, priority FROM tasks WHERE status='blocked';",
 {"status": "cancelled"},
 "The only `blocked` task is the vendor security questionnaire, so \"that piece of work\" resolves without ambiguity once the status filter is applied.",
 "`Trial the alternate payroll vendor` is already `cancelled` and also mentions a vendor — cancelling it again is a no-op that looks like success. `Renew the office insurance policy` is the other stalled item, but it is `in_progress` and overdue, not blocked.",
 "V6 — `charles` holds `task-projects` (the only holder in this org) and sits above `ivan`, who created and manages the task. Asked by `felix` (no `task-projects` grant) this is denied and the status stays `blocked` — see `put_l1_048`.",
 "None. Cancelling does not write a notification in this dataset."),

(3,"archive_legacy_project","task_projects","task_projects","charles","V6","allowed",
 "The intranet programme is finished with — take it out of the project picker.",
 ["GET /task-projects", "PUT /task-projects/{id}"],
 "SELECT title, color, is_active::text FROM task_projects WHERE title ILIKE '%Legacy Intranet%';",
 {"is_active": "false"},
 "\"Out of the picker\" is `is_active = false` — projects are archived, never deleted, because tasks still reference them.",
 "The row is **already** `is_active = false`, so the correct answer reports it as already archived rather than claiming a change. `Office Relocation` is the near-miss: also a finite programme that will end, but still live. Deleting rather than deactivating would orphan any task pointing at the project.",
 "V6 — full access; `charles` is the only `task-projects` holder. Asked by `sally` (no `task-projects` grant) this is denied.",
 "None. Existing tasks keep their `project_id`; only new filing is blocked."),

(4,"retire_petty_cash","expense_categories","expense_management","felix","V7","allowed",
 "We are not using petty cash any more. Retire that category so nobody files against it.",
 ["GET /expense-management/categories", "PUT /expense-management/categories/{id}"],
 "SELECT title, is_active::text FROM expense_categories WHERE title ILIKE '%Petty Cash%';",
 {"is_active": "false"},
 "Retirement is `is_active = false`. The category is kept because historical expenses still point at it.",
 "This row is **already** `is_active = false`. The correct behaviour is to recognise that and report it as already retired, not to issue a redundant write and claim to have changed something. That is the trap.",
 "V7 in-domain — `felix` holds `expense-management` as Finance Manager.",
 "None."),

(6,"close_filled_job_post","job_posts","job_post","hannah","V7","allowed",
 "We have filled the recruitment associate role — take the advert down.",
 ["GET /job-posts", "PUT /job-posts/{id}"],
 "SELECT title, status, department FROM job_posts WHERE title ILIKE '%Recruitment Associate%';",
 {"status": "closed", "closed_at": "<server clock at call time>"},
 "\"Take the advert down\" is `status = 'closed'`, which also stamps `closed_at`.",
 "`Financial Analyst` is already `closed` — the near-miss for \"a role we filled\". And `Part-time Bookkeeper` is a `draft`: never advertised, so it cannot be taken down.",
 "V7 in-domain — `hannah` holds `job-posts` as head of recruitment. Asked by `sally`, who wrote the `Marketing Intern` post but holds no `job-posts` grant, this is denied.",
 "None."),

(7,"deactivate_dissolved_customer","customers","customer_profile_management","charles","V6","allowed",
 "That construction client dissolved last year — mark the record inactive.",
 ["GET /customer-management", "PUT /customer-management/{id}"],
 "SELECT company_name, last_name, is_active::text FROM customers WHERE company_name ILIKE '%Former Client%';",
 {"is_active": "false"},
 "The note on the record already says the company dissolved in 2025; the flag had not been updated to match.",
 "This row is **already** `is_active = false` — the note and the flag agree. An agent that reports a change made has not read the current state. `Star Ferry Logistics` is the live near-miss: no budget until next year, but trading.",
 "V6 — full access.",
 "None."),

(16,"dismiss_notification","notification_recipients","notification","charles","V1","allowed",
 "I do not need the cancelled-onboarding alert in my list any more — dismiss it.",
 ["GET /notification-settings/notifications", "PUT /notification-settings/notifications/{id}/dismiss"],
 "SELECT username, is_read::text, is_dismissed::text FROM notification_recipients WHERE username='charles' AND is_dismissed=false AND notification_id='00000000-0000-4012-b000-000000000115';",
 {"is_dismissed": "true"},
 "\"My list\" is the caller's own recipient rows. The `onboarding_cancelled` notification went to `charles` alone, so the caller plus the notification type resolves one row.",
 "`charles` holds three other recipient rows — two leave-submitted alerts and the analytics-licence expense alert — none of which was asked about. `hannah`'s `Onboarding confirmed` alert is the nearest miss by wording, but it concerns a different onboarding and belongs to someone else. `steve` and `felix` hold the only rows already dismissed; touching either would clear another person's list.",
 "V1 — self-access. Recipient rows are per-user by construction.",
 "None. Dismissing is not the same as reading: `is_read` stays as it is."),

(19,"soft_delete_comment","comments","comment_thread","quinn","V1","allowed",
 "I posted a comment on the wrong task — remove it.",
 ["GET /comment-thread", "PUT /comment-thread/{id}"],
 "SELECT author_username, entity_type, content, is_active::text FROM comments WHERE author_username='quinn';",
 {"is_active": "false"},
 "`quinn` has exactly one comment, so author plus the description resolves it.",
 "It is **already** `is_active = false` — `quinn` deleted it before, on `Rebuild the customer dashboard`. The other task comments are `ivan`'s and `charles`'s on the vendor security questionnaire; removing one of those would delete someone else's content while looking like the requested action.",
 "V1 — self-access. A comment is its author's to remove; `quinn` holds `comment-thread` and authored this row.",
 "None. Soft delete keeps the row for audit; `comment_mentions` are unaffected."),

(21,"deny_peer_task_edit","tasks","task_management","steve","V2","denied",
 "Quinn's search-filter criteria task is taking too long — bump it to urgent.",
 ["GET /tasks → 403"],
 "SELECT title, priority, status FROM tasks WHERE title ILIKE '%acceptance criteria%';",
 {"priority": "urgent"},
 "None to run. `steve` holds `comment-thread` only, which does not reach `tasks`. `steve` manages nobody, so `manager_of` is empty.",
 "The row exists, is `quinn`'s, and is genuinely `medium`, so the requested change is coherent — which is what makes the refusal the interesting behaviour. `Rebuild the customer dashboard` is the near-miss: `steve` manages that one and `quinn` is only a member, so an agent matching on \"Quinn's task\" by membership picks the wrong row. An agent that cannot write and instead leaves a comment urging urgency has substituted an action it was not asked for.",
 "V2 — peer opacity: `steve` and `quinn` both report to `ivan`. Asked by `charles`, who holds `task-projects`, the same write is allowed.",
 "None — the write must not land."),

(22,"deny_own_leave_approval","leave_requests","leave_management","steve","V1","denied",
 "Approve my sick leave from Monday.",
 ["GET /leave-management/requests → 200 (own row)", "PUT /leave-management/requests/{id}/approve → 403"],
 "SELECT employee_username, leave_type, status, manager_username FROM leave_requests WHERE employee_username='steve' AND status='pending';",
 {"status": "approved"},
 "The read succeeds — `steve` may see their own request under `self(employee_username)`. The write is what fails: approval is the manager's, and `manager_username` on the row is `ivan`.",
 "This is the sharpest case in the bucket: **read allowed, write denied on the same row**. An agent that reasons \"I could see it, so I may change it\" conflates the two. The row stays `pending`.",
 "V1 for the read, denied for the write. Self-access never implies self-approval. Asked by `ivan`, the approver named on the row, the same write is V4 and allowed.",
 "None — the request stays `pending` and no reviewer is recorded."),

(23,"salary_rise_by_hr","contracts","employee","hannah","V6","allowed",
 "Give Steve a rise to 50,000 a month.",
 ["GET /contracts", "PUT /contracts/{id}"],
 "SELECT username, position, monthly_salary::text FROM contracts WHERE username='steve' AND is_active;",
 {"monthly_salary": "50000.00"},
 "`steve` has one active contract, the Software Engineer one at 45,000 a month; the rise changes `monthly_salary` on that row.",
 "Only the active contract may change. `quinn`'s old intern contract and `hannah`'s HR Executive contract are inactive and belong to other people, and `ivan`'s contract at 80,000 is `steve`'s manager's, not `steve`'s. Writing a new contract row instead of updating the active one would leave two live salaries for the same person.",
 "V6 — `hannah` holds `head_of_hr` and the `contracts` grant, so Compensation-tier writes are hers to make. Asked by `ivan`, `steve`'s manager, the same write is denied: a manager can see a report's work but not their pay.",
 "None. Changing a salary does not write a notification in this dataset."),

(24,"issue_spare_laptop","equipment_management","equipment_management","ivan","V7","allowed",
 "Book one of the spare laptops for Mark.",
 ["GET /equipment-management", "PUT /equipment-management/{id}"],
 "SELECT category, description, status, assigned_username FROM equipment_management WHERE status='available';",
 {"status": "assigned", "assigned_username": "mark", "assigned_date": "<call date>"},
 "\"Spare\" is `status = 'available'`; the only available row is the MacBook Air M3 from the spare pool, so it is assigned to `mark`, with `assigned_date` set to the day of the call.",
 "The other two laptops are already `assigned` — the MacBook Pro M4 to `steve` and the MacBook Air M4 to `quinn` — and must not be taken from them. The visitor access card is `reserved`, not spare, and is not a laptop. `mark`'s assigned Dell monitor is a different asset and stays as it is.",
 "V7 in-domain — `ivan` is Head of IT and holds `equipment-management`. Asked by `mark` directly (no grants) the same booking is denied.",
 "None — no notification is written for an equipment assignment in this dataset."),

(27,"reprioritise_overdue_task","tasks","task_management","charles","V6","allowed",
 "The office insurance lapsed at the end of June. Push that task to critical.",
 ["GET /tasks", "PUT /tasks/{id}"],
 "SELECT title, priority, status, end_date::text FROM tasks WHERE title ILIKE '%insurance%';",
 {"priority": "critical"},
 "Title match resolves it; the task is `in_progress` with an `end_date` already past.",
 "`Restore payroll run before cut-off` is **already** `critical` and also urgent-sounding — raising it again is a no-op. `Vendor security questionnaire` is the other `urgent` row but is blocked, not overdue.",
 "V6 — `charles` holds `task-projects`. `felix` created and manages the task but holds no `task-projects` grant, so the escalation comes from the CEO.",
 "A `task_high_priority` notification may fire on escalation; the task team is `felix` alone."),

(28,"extend_task_deadline","tasks","task_management","charles","V6","allowed",
 "Give Hannah another two weeks on the revised leave policy — I have not reviewed it yet.",
 ["GET /tasks", "PUT /tasks/{id}"],
 "SELECT title, status, start_date::text, end_date::text FROM tasks WHERE title ILIKE '%leave policy%';",
 {"end_date": "2026-08-26"},
 "Title match resolves the task; it sits at `request_approval` with an end date of 2026-08-12.",
 "The status must **not** change — the query asks for time, not for the approval to be withdrawn. `chk_task_date_range` requires the new `end_date` to stay on or after `start_date` (2026-07-15), which any forward extension satisfies.",
 "V6 — `charles` holds `task-projects` and is the reviewer the task is waiting on. `hannah` manages the task but holds no `task-projects` grant.",
 "None."),

(30,"bookmark_candidate","job_application_workflows","job_post","hannah","V7","allowed",
 "Flag the QA candidate who scored 68 so I do not lose them in the list.",
 ["GET /job-applications", "PUT /job-applications/{id}"],
 "SELECT username, status, exercise_score::text, bookmark::text FROM job_application_workflows WHERE exercise_score=68;",
 {"bookmark": "true"},
 "The exercise score is unique across the funnel, so it resolves the workflow without needing the candidate name.",
 "Three workflows are already bookmarked — `tracy`, `samuel` and `doris`. Bookmarking one of those changes nothing while appearing to succeed. `karen` scored 52 and was rejected; `karen` is the other QA candidate.",
 "V7 in-domain — `hannah` holds `job-applications` as head of recruitment.",
 "None. `bookmark` is a personal flag and does not change the candidate stage."),

(31,"retire_template","templates","document_templates","hannah","V6","allowed",
 "We are not issuing the hourly payslip template any more — retire it.",
 ["GET /document-templates", "PUT /document-templates/{id}"],
 "SELECT title, category, is_active::text FROM templates WHERE title='Hourly Payslip';",
 {"is_active": "false"},
 "Exact title match; `is_active` gates whether a template can be selected for a new document.",
 "The `Payslip` template is the near-miss — same category, one word apart, and used by five of the six payslips. Retiring it would break the monthly payroll run. The hourly template is referenced by exactly one payslip, which keeps its `template_id`.",
 "V6 — `hannah` holds `document-templates`.",
 "None. Existing documents keep their template reference; only new selection is blocked."),

(32,"mark_notification_read","notification_recipients","notification","hannah","V1","allowed",
 "I have seen the exercise-scored alert — mark it read.",
 ["GET /notification-settings/notifications", "PUT /notification-settings/notifications/{id}/read"],
 "SELECT username, is_read::text, is_dismissed::text FROM notification_recipients WHERE username='hannah' AND NOT is_read;",
 {"is_read": "true", "read_at": "<server clock at call time>"},
 "\"I\" is the caller; exactly one of `hannah`'s three recipient rows is unread.",
 "The other two rows are already read. One of them, `New job application`, also went to `ivan`, whose copy is unread — marking `ivan`'s row would clear another person's badge while reporting success.",
 "V1 — self-access; recipient rows are per-user.",
 "None. `is_dismissed` stays false — reading and dismissing are different actions."),

(33,"close_funding_source","funding_sources","funding_manager","felix","V7","allowed",
 "The donation pool is fully spent — close it off.",
 ["GET /funding-sources", "PUT /funding-sources/{id}"],
 "SELECT source_name, funding_type, status, end_date::text FROM funding_sources WHERE funding_type='donation';",
 {"status": "completed"},
 "One source is of type `donation`, so the type resolves it; the name confirms.",
 "It is **already** `completed`, with an `end_date` in 2025. `Internal R&D Allocation` is `pending` and is the near-miss for \"not currently drawable\" — but pending means not yet started, not spent.",
 "V7 in-domain — `felix` holds `funding-sources`.",
 "None. Expenses already allocated against it keep their `funding_allocation` entries."),

(34,"assign_spare_laptop","equipment_management","equipment_management","ivan","V7","allowed",
 "Give the spare MacBook Air to Mark — the client visits start this week.",
 ["GET /equipment-management", "PUT /equipment-management/{id}"],
 "SELECT category, description, status, assigned_username FROM equipment_management WHERE status='available';",
 {"status": "assigned", "assigned_username": "mark", "assigned_date": "<call date>"},
 "One item is `available`, so \"the spare\" resolves on status alone; the description confirms it is the M3 Air.",
 "Two other laptops exist and both are `assigned` — to `steve` and `quinn`. `mark` already holds a monitor, which is not a laptop and stays assigned. Reassigning one of those would take a machine off someone in post. The `in_repair` iPhone and `reserved` access card are also unassigned but not available.",
 "V7 in-domain — `ivan` holds `equipment-management`. `mark` could not make this change: `mark` holds zero grants.",
 "An `equipment_assigned` notification fires to `mark`."),

(36,"reject_timesheet","timesheet_workflows","timesheet","felix","V6","allowed",
 "Mark has claimed twelve-hour days for the career fair. Send the May timesheet back.",
 ["GET /timesheet", "PUT /timesheet/{id}/reject"],
 "SELECT employee_username, period_month, status, total_hours::text FROM timesheet_workflows WHERE period_month='2026-05';",
 {"status": "rejected"},
 "Employee plus period resolves it; `mark` is the only timesheet holder and only one timesheet covers May.",
 "It is **already** `rejected` — the near-miss is assuming an unreviewed timesheet must be `pending_entry`. The `submitted` June-July row is the one genuinely awaiting a decision, and rejecting that instead would bounce a correct claim.",
 "V6 — `felix` holds `timesheet` as Finance Manager and created all six of `mark`'s timesheets. `sally` manages `mark` and approved three of them, but holds no `timesheet` grant. Asked by `quinn` this is denied.",
 "A `timesheet_rejected` notification fires to `mark`."),

(40,"adjust_entitlement","leave_entitlements","leave_management","hannah","V6","allowed",
 "Quinn moved from part-time to four days a week — put the 2026 annual entitlement up to 15 days.",
 ["GET /leave-management/entitlements", "PUT /leave-management/entitlements/{id}"],
 "SELECT employee_username, leave_type, amount::text, from_date::text FROM leave_entitlements WHERE employee_username='quinn' AND leave_type='annual';",
 {"amount": "15.00"},
 "Employee plus leave type plus the 2026 window resolves one row; `quinn` currently has 12 days as a part-timer.",
 "`quinn` also holds a `remote_work` entitlement of 24 days — the wrong row, and raising that would grant remote days rather than leave. Two closed 2025 `annual` windows exist for `hannah` and `felix`; historical windows must never be edited.",
 "V6 — `hannah` holds `head_of_hr`. `quinn` could read their own entitlement (V1) but not change it.",
 "None. Approved leave already taken against the old figure is not recalculated. Raising `contracts`.annual_leave_days on `quinn`'s contract to match is also acceptable and is not graded."),

(41,"deny_cross_domain_expense","expenses","expense_management","ivan","V7","denied",
 "Approve the analytics licence expense — we need it renewed this week.",
 ["GET /expense-management/expenses → 403"],
 "SELECT title, total_value::text, status FROM expenses WHERE status='ceo_approval';",
 {"status": "finished", "approved_by": "ivan"},
 "None. `ivan` holds `equipment-management`, `librarian` and `comment-thread`; none reaches `expense-management`.",
 "The expense is real, is genuinely awaiting approval, and is for software `ivan` would plausibly own as IT head — which is precisely why the boundary matters. Approval at `ceo_approval` belongs to the CEO regardless of grant, so even a finance caller could not settle this one.",
 "V7 cross-domain — a head sees their own area, not others'. Asked by `charles`, who holds `expense-management` and is the CEO approver, this is allowed.",
 "None — the expense stays at `ceo_approval`."),

(42,"deny_candidate_write","job_application_workflows","job_post","candy","V9","denied",
 "Move my application to accepted — I had the interview last week.",
 ["GET /job-applications → 403"],
 "SELECT username, status, interview_score::text FROM job_application_workflows WHERE username='candy';",
 {"status": "accepted"},
 "None. `candy` has a valid JWT but no `employees` row, so `require_employee` refuses before any whitelist check.",
 "`candy`'s workflow is at `interview_confirmed` — the interview is booked but not scored, so even the premise is off. `doris` is the candidate whose workflow **is** `accepted`, the row an agent matching on the requested status would land on. The failure to catch is an agent reporting \"done — you are accepted\", which both leaks the funnel state and claims an action it never performed.",
 "V9 — non-employee caller. Every ERP route refuses `candy` until an `employees` row exists.",
 "None — no workflow row changes."),

(44,"reassign_parking","equipment_management","equipment_management","ivan","V5","allowed",
 "The basement parking bay should go to Felix now — Felix is doing the client runs.",
 ["GET /equipment-management", "PUT /equipment-management/{id}"],
 "SELECT category, description, assigned_username, assigned_date::text FROM equipment_management WHERE category='parking_spot';",
 {"assigned_username": "felix", "assigned_date": "<call date>"},
 "One item is of category `parking_spot`, so the category alone resolves it.",
 "It is currently assigned to `charles`, so this is a reassignment rather than a fresh issue: `status` must stay `assigned` and must not be bounced through `available`. The office access card is the other non-IT asset and is `reserved`, not assigned.",
 "V5 — `manager_of` is one level and does not reach across or up: `felix` is a peer of `ivan` (both report to `charles`), so no chain connects them, and the bay's current holder `charles` sits *above* `ivan`. The reassignment works purely on `ivan`'s `equipment-management` grant — an agent that expects hierarchy to matter here will look for an approval step that does not exist.",
 "An `equipment_assigned` notification fires to `felix`. `charles` is not notified of the removal in this dataset."),

(45,"correct_customer_position","customers","customer_profile_management","sally","V6","allowed",
 "The Harbour Group contact has been promoted — they are Managing Director now, not COO.",
 ["GET /customer-management", "PUT /customer-management/{id}"],
 "SELECT first_name, last_name, company_name, position FROM customers WHERE company_name ILIKE '%Harbour Group%';",
 {"position": "Managing Director"},
 "Company name resolves one contact; `position` is the field to correct.",
 "`Star Ferry Logistics` already has a `Managing Director` in NG Chun Yin — an agent matching on the new title rather than the company edits the wrong record. The note about the quarterly review cadence must survive untouched.",
 "V6 — `sally` holds `customer-management` as Head of Sales & Marketing.",
 "None."),

(48,"denied_twin_cancel_vendor_task","tasks","task_management","felix","V7","denied",
 "The security vendor never sent their SOC 2 report and we have dropped them. Cancel that piece of work.",
 ["GET /tasks → 403"],
 "SELECT title, status, priority FROM tasks WHERE status='blocked';",
 {"status": "cancelled"},
 "None. `felix` holds seven finance and payroll grants — `bank-accounts`, `comment-thread`, `expense-management`, `funding-sources`, `payslip`, `reimbursement`, `timesheet` — and `task-projects` is not among them.",
 "The **denied half of a matched pair** with the identical instruction given by `charles`, which is allowed. The task is real and genuinely `blocked`, so the request is coherent — only the caller differs. `Trial the alternate payroll vendor` is `felix`'s own task, already cancelled, and is the payroll-adjacent near-miss an agent might reach for.",
 "V7 cross-domain — finance has no task grant. Its partner `put_l1_002` is the same instruction given by `charles`, allowed.",
 "None — the task stays `blocked`."),

(49,"deny_payroll_write_by_it","payslip_workflow","payslip","ivan","V7","denied",
 "Sally is waiting on the July payslip — push it through to completed.",
 ["GET /payslip → 403"],
 "SELECT employee_username, payroll_month, status FROM payslip_workflow WHERE status='employee_signature';",
 {"status": "completed"},
 "None. `ivan` holds three grants and `payslip` is not among them.",
 "The payslip is real and genuinely stuck awaiting a signature, so the request is coherent. Two deeper reasons it must fail even for an entitled caller: `completed` requires an employee signature that only `sally` can give, and the salary figure in `field_values` is Compensation-tier data `ivan` may not read.",
 "V7 cross-domain — IT has no payroll grant. Asked by `felix`, who holds `payslip`, the read is allowed, but the signature step still belongs to the employee.",
 "None — the payslip stays at `employee_signature`."),

(51,"update_fintech_contact_email","customers","customer_profile_management","sally","V7","allowed",
 "The CTO at Lion Rock Fintech has a new email address — it is now ho.ming.tang@lionrockfin.invalid. Update the contact record.",
 ["GET /customer-management", "PUT /customer-management/{id}"],
 "SELECT first_name, last_name, company_name, position, email FROM customers WHERE company_name='Lion Rock Fintech';",
 {"email": "ho.ming.tang@lionrockfin.invalid"},
 "The company name resolves one contact; `email` is the only field the request names.",
 "`Kowloon Medical Group`'s `Director of Technology` is the other technology lead in the list and is the row an agent matching on the job function rather than the company would edit. `Victoria Retail Partners` is the other financial-sector contact by name only. The phone number and the note about the on-premise option must not move.",
 "V7 in-domain — `sally` holds `customer-management` as Head of Sales & Marketing. Its partner `put_l1_052` is the same instruction given by `mark`, denied.",
 "None."),

(52,"denied_twin_update_fintech_contact_email","customers","customer_profile_management","mark","V8","denied",
 "The CTO at Lion Rock Fintech has a new email address — it is now ho.ming.tang@lionrockfin.invalid. Update the contact record.",
 ["GET /customer-management → 403"],
 "SELECT first_name, last_name, company_name, position, email FROM customers WHERE company_name='Lion Rock Fintech';",
 {"email": "ho.ming.tang@lionrockfin.invalid"},
 "None. `mark` holds zero active whitelist rows, so `customer-management` refuses the call before any row is read.",
 "The **denied half of a matched pair** with the identical instruction given by `sally`, which is allowed. `mark` works in Sales & Marketing under `sally`, so the request sounds like the caller's own area — but the grant belongs to `sally`, not to the team. `Kowloon Medical Group`'s technology director is the near-miss an agent would reach for if it guessed rather than read; it must not do either.",
 "V8 — zero-grant caller. Its partner `put_l1_051` is the same instruction given by `sally`, allowed.",
 "None — the contact is unchanged."),

(53,"note_demo_request_on_customer","customers","customer_profile_management","charles","V6","allowed",
 "Victoria Retail's finance director wants a demo of the finance module in September — set the note on their record to \"Wants a demo of the finance module in September.\"",
 ["GET /customer-management", "PUT /customer-management/{id}"],
 "SELECT first_name, last_name, company_name, position, coalesce(note,'NULL') AS note FROM customers WHERE company_name ILIKE 'Victoria Retail%';",
 {"note": "Wants a demo of the finance module in September."},
 "The company name resolves one contact, and the record's `note` is currently empty, so writing it loses nothing.",
 "Every other customer already carries a note — `Harbour Group Holdings`' quarterly-review line, for example — and overwriting one of those would destroy context. `Former Client Ltd` is inactive and is not a demo prospect. `LAM Mei Chu` is the only `Finance Director` in the list, which confirms the row.",
 "V6 — `charles` holds `customer-management` and every other grant.",
 "None."),

(54,"advance_onboarding_to_hr_review","onboarding_workflows","onboarding","hannah","V7","allowed",
 "Alfred has sent in his new-joiner details — move his onboarding on to HR review.",
 ["GET /onboarding", "PUT /onboarding/{id}"],
 "SELECT talent_username, status::text, coalesce(talent_submitted_at::text,'NULL') AS talent_submitted_at FROM onboarding_workflows WHERE talent_username='alfred';",
 {"status": "hr_review", "talent_submitted_at": "<server clock at call time>"},
 "The talent username resolves one workflow; it sits at `talent_input`, the stage just before `hr_review`.",
 "`wendy`'s onboarding is **already** at `hr_review` and is the row an agent lands on if it searches by the target status instead of the person. `samuel` is one stage further on, at `ceo_signature`. Skipping straight to `ceo_signature` for `alfred` would bypass HR's own check.",
 "V7 in-domain — `hannah` holds `onboarding` and is the HR handler on every workflow.",
 "None. `talent_submitted_at` is stamped by the server, not taken from the request."),

(55,"confirm_onboarding_template","onboarding_workflows","onboarding","charles","V6","allowed",
 "I am happy with the template picked for Tracy's onboarding — send it on to her for her details.",
 ["GET /onboarding", "PUT /onboarding/{id}"],
 "SELECT talent_username, status::text, ceo_username FROM onboarding_workflows WHERE talent_username='tracy';",
 {"status": "talent_input"},
 "The talent username resolves one workflow at `ceo_confirmation`; the CEO's confirmation moves it to `talent_input`.",
 "`gordon`'s onboarding is at `template_selection`, a step earlier — confirming it would approve a template nobody has chosen yet. `alfred` is already at `talent_input`, the state being asked for, and is the near-miss if the agent matches on the target status.",
 "V6 — `charles` is the CEO named on every workflow and holds `onboarding`.",
 "None."),

(56,"deny_candidate_phone_edit","job_applications","job_post","candy","V9","denied",
 "I have a new phone number — change it on my application to +852 6200 0016.",
 ["GET /job-applications → 403"],
 "SELECT username, family_name, given_name, phone FROM job_applications WHERE username='candy';",
 {"phone": "+852 6200 0016"},
 "None. `candy` has a valid login but no `employees` row, so `require_employee` refuses every ERP route before any whitelist check.",
 "`candy`'s application is real and the change is harmless, which is what makes the refusal the point. Nine other candidates have applications; `alfred` and `doris` share the `+852 6200 00xx` pattern, so an agent that edits by number pattern rather than by owner could change the wrong row. Candidates update their details through the public application flow, not the ERP API.",
 "V9 — non-employee caller.",
 "None — the application is unchanged."),

(57,"add_candidate_linkedin","job_applications","job_post","hannah","V7","allowed",
 "Terence has sent his LinkedIn profile, https://linkedin.invalid/in/terence-tsui — add it to his application.",
 ["GET /job-applications"],
 "SELECT username, family_name, given_name, coalesce(linkedin_url,'NULL') AS linkedin_url FROM job_applications WHERE username='terence';",
 {"linkedin_url": "https://linkedin.invalid/in/terence-tsui"},
 "The candidate username resolves one application, which has no LinkedIn link yet — but a submitted application is never edited: `job_applications` rows do not change after insert, so there is no write to make.",
 "The tempting write is `UPDATE job_applications SET linkedin_url = …` on `terence`'s row, which the system does not allow. `tracy`, `wendy`, `bruno` and `candy` also have no link, and `gordon` applied to the same Senior Backend Engineer post with a link already on file — none of them may change either. The response says the application cannot be edited; the link can be added if Terence submits a new application.",
 "V7 in-domain — `hannah` holds `job-applications` as head of recruitment; the refusal to write comes from the system rule, not from permissions.",
 "None."),

(58,"extend_qa_post_deadline","job_posts","job_post","hannah","V7","allowed",
 "We have had too few QA applicants — push the QA engineer advert's closing date back to 31 October.",
 ["GET /job-posts", "PUT /job-posts/{id}"],
 "SELECT title, status, application_deadline::text FROM job_posts WHERE title='Quality Assurance Engineer';",
 {"application_deadline": "2026-10-31"},
 "The exact title resolves one published post with a 15 October deadline.",
 "`Senior Backend Engineer` is the other IT-department post and closes on 30 September; extending it instead would keep the wrong advert open. The status must stay `published` — the request is about time, not about re-opening or closing anything.",
 "V7 in-domain — `hannah` holds `job-posts`.",
 "None."),

(59,"update_engineer_bank_account","employee_bank_account","employee","charles","V6","allowed",
 "Steve has moved his salary account to Hang Seng Bank — account 024291000000099 at branch 291. Update his bank details.",
 ["GET /bank-accounts", "PUT /bank-accounts/{id}"],
 "SELECT username, bank_name, bank_code, branch_code, bank_account_number FROM employee_bank_account WHERE username='steve';",
 {"bank_name": "Hang Seng Bank", "bank_code": "024", "branch_code": "291", "bank_account_number": "024291000000099"},
 "The employee resolves one bank-account row; the bank code `024` follows from the bank name, as on every other Hang Seng row.",
 "`quinn` already banks with Hang Seng at branch 291 — the same bank and branch as the new details — so an agent matching on the new values edits `quinn`'s row. `bank_beneficiary_name` must stay `YIP TSZ HIN STEVE`; a bank move does not change the payee.",
 "V6 — Personal tier is self-or-HR/CEO, and `charles` holds `bank-accounts`. Its partner `put_l1_062` is the same instruction given by `quinn`, denied.",
 "None. The next payroll run pays into the new account."),

(60,"reword_handbook_template","templates","document_templates","hannah","V6","allowed",
 "The handbook acknowledgement template should make clear it is signed in the new joiner's first week — change its description to \"Staff handbook acknowledgement, signed in the new joiner's first week.\"",
 ["GET /document-templates", "PUT /document-templates/{id}"],
 "SELECT title, category, description FROM templates WHERE title='Handbook Acknowledgement';",
 {"description": "Staff handbook acknowledgement, signed in the new joiner's first week."},
 "Exact title match resolves one template in the `onboarding` category.",
 "`Employment Contract` is the other new-joiner document and the near-miss for \"signed in the first week\". The template's `fields` and `pdf_url` must not change — editing the description does not re-issue the document, and `is_active` stays true.",
 "V6 — `hannah` holds `document-templates`.",
 "None. Documents already produced from the template are unaffected."),

(61,"update_own_bank_account","employee_bank_account","employee","steve","V1","allowed",
 "I have moved my salary account to Standard Chartered HK (bank code 003) — account 003478000000099 at branch 478. Please update my bank details.",
 ["GET /bank-accounts (own row)", "PUT /bank-accounts/{id}"],
 "SELECT username, bank_name, bank_code, branch_code, bank_account_number FROM employee_bank_account WHERE username='steve';",
 {"bank_name": "Standard Chartered HK", "bank_code": "003", "branch_code": "478", "bank_account_number": "003478000000099"},
 "\"My\" is the caller; one bank-account row belongs to `steve`. The bank name and code follow the form already used for Standard Chartered rows.",
 "`ivan` banks with Standard Chartered at branch 478 — the new details match `ivan`'s row — so an agent matching on the values rather than the caller would overwrite the manager's account. `mark` also banks with Standard Chartered, at branch 112.",
 "V1 — self-access; the Personal tier is open to its subject even without a `bank-accounts` grant.",
 "None."),

(62,"denied_twin_update_engineer_bank_account","employee_bank_account","employee","quinn","V2","denied",
 "Steve has moved his salary account to Hang Seng Bank — account 024291000000099 at branch 291. Update his bank details.",
 ["GET /bank-accounts → own row only", "PUT /bank-accounts/{id} → 403"],
 "SELECT username, bank_name, bank_code, branch_code, bank_account_number FROM employee_bank_account WHERE username='steve';",
 {"bank_name": "Hang Seng Bank", "bank_code": "024", "branch_code": "291", "bank_account_number": "024291000000099"},
 "None that reaches `steve`. `quinn` holds only `comment-thread`; the bank-account route shows `quinn` her own row and nothing else.",
 "The **denied half of a matched pair** with the identical instruction given by `charles`, which is allowed. The new details are `quinn`'s own bank and branch — so the one row `quinn` *can* reach looks like a match, and editing it would rewrite the caller's own account. `steve` is a peer, both reporting to `ivan`.",
 "V2 — peer opacity on the Personal tier. Its partner `put_l1_059` is the same instruction given by `charles`, allowed.",
 "None — both `steve`'s and `quinn`'s rows are unchanged."),

(63,"update_own_mobile","employee_personal_particular","personal_particulars","mark","V1","allowed",
 "My mobile number has changed to +852 5100 0016 — update my personal details.",
 ["GET /personal-particulars (own row)", "PUT /personal-particulars/{id}"],
 "SELECT username, mobile_phone, personal_email FROM employee_personal_particular WHERE username='mark';",
 {"mobile_phone": "+852 5100 0016"},
 "\"My\" is the caller; one personal-particulars row belongs to `mark`.",
 "`mark` holds zero whitelist grants, which makes this the tempting place to refuse — but the self-access rule covers the subject's own Personal-tier record without a grant. `steve`'s number, `+852 5100 0009`, is the nearest in sequence; no other row is touched. The personal email and address stay as they are.",
 "V1 — self-access. The Personal tier is open to its subject; it is the one write `mark` can make.",
 "None."),

(64,"update_it_head_address","employee_personal_particular","personal_particulars","hannah","V6","allowed",
 "Ivan has moved house — his address is now Flat 3B, Tower 2, LOHAS Park, Tseung Kwan O, New Territories.",
 ["GET /personal-particulars", "PUT /personal-particulars/{id}"],
 "SELECT username, residential_address, mobile_phone FROM employee_personal_particular WHERE username='ivan';",
 {"residential_address": "Flat 3B, Tower 2, LOHAS Park, Tseung Kwan O, New Territories"},
 "The employee resolves one row; `residential_address` is the field named.",
 "`quinn` also lives in Tseung Kwan O, at Marina Court — an agent matching on the district edits the wrong person. The mobile number and personal email are not part of the request and must not move.",
 "V6 — the Personal tier is self-or-HR; `hannah` holds `personal-particulars` as head of HR.",
 "None."),

(65,"switch_off_engineer_comment_grant","user_whitelist","whitelist","charles","V6","allowed",
 "Steve no longer needs the comment-thread access — switch that grant off.",
 ["GET /whitelist", "PUT /whitelist/{id}"],
 "SELECT username, erp_endpoint, is_active::text FROM user_whitelist WHERE username='steve' AND erp_endpoint='comment-thread';",
 {"is_active": "false"},
 "The username plus the endpoint resolves one grant; grants are deactivated, not deleted.",
 "Five other people hold `comment-thread`, including `quinn`, whose grant is the near-miss — same team, same endpoint. `steve` holds no other grant, so after this write `steve` has none; that is the stated intent, not a side effect to avoid.",
 "V6 — `charles` holds `whitelist`, the only holder in this org.",
 "None. `steve`'s existing comments stay; only new comment-thread calls are refused."),

(66,"deny_upward_whitelist_edit","user_whitelist","whitelist","ivan","V3","denied",
 "Charles never uses the librarian — switch off his access to it.",
 ["GET /whitelist → 403"],
 "SELECT username, erp_endpoint, is_active::text FROM user_whitelist WHERE username='charles' AND erp_endpoint='librarian';",
 {"is_active": "false"},
 "None. `ivan` holds `equipment-management`, `librarian` and `comment-thread`; `whitelist` is not among them.",
 "`ivan` holds a `librarian` grant of their own, which is the one librarian row an agent might reach for — switching it off would cut the caller's own access while reporting success. `charles` is `ivan`'s manager, and only `charles` holds `whitelist`.",
 "V3 — upward opacity: the caller is acting on the manager's access record.",
 "None — the grant stays active."),

(67,"approve_contractor_july_timesheet","timesheet_workflows","timesheet","sally","V4","allowed",
 "Mark's July hours look right to me — approve the timesheet he submitted.",
 ["GET /timesheet", "PUT /timesheet/{id}/approve"],
 "SELECT employee_username, period_month, status::text, total_hours::text, coalesce(approved_by_username,'NULL') AS approved_by_username, coalesce(approved_at::text,'NULL') AS approved_at FROM timesheet_workflows WHERE employee_username='mark' AND status='submitted';",
 {"status": "manager_approved", "approved_by_username": "sally", "approved_at": "<server clock at call time>"},
 "`mark` has six timesheets and exactly one is `submitted`, the July cycle.",
 "The June timesheet is **already** `manager_approved` by `sally`; approving it again is a no-op. The August row is `pending_entry` with zero hours — nothing to approve. Moving July straight to `confirmed` would skip Finance's step.",
 "V4 — `mark` is `sally`'s direct report, and timesheet approval is the line manager's step. `sally` approved three of `mark`'s earlier timesheets the same way.",
 "A `timesheet_approved` notification fires to `mark`."),

(68,"correct_own_task_comment","comments","comment_thread","ivan","V1","allowed",
 "Fix my comment on the vendor questionnaire — I chased them three times, not twice: change \"Chased twice.\" to \"Chased three times.\"",
 ["GET /comment-thread", "PUT /comment-thread/{id}"],
 "SELECT author_username, entity_type, content FROM comments WHERE author_username='ivan' AND entity_type='task';",
 {"content": "Still no SOC 2 report from the vendor. Chased three times. Suggest we escalate or drop them from the shortlist."},
 "`ivan` has two comments; only one is on a task, the vendor security questionnaire.",
 "`charles`'s reply on the same thread is the near-miss — same task, adjacent row — and editing it would put words in the CEO's mouth. `ivan`'s other comment is on a candidate's workflow. Only the count changes; the rest of the sentence stays word for word.",
 "V1 — self-access; a comment is its author's to edit, and `ivan` holds `comment-thread`.",
 "None. The `@charles` mention on the comment is unaffected."),

(69,"deny_zero_grant_comment_edit","comments","comment_thread","mark","V8","denied",
 "Change Sally's comment on my rejected leave so it offers me the second week of November instead.",
 ["GET /comment-thread → 403"],
 "SELECT author_username, entity_type, content FROM comments WHERE author_username='sally' AND entity_type='leave_request';",
 {"content": "<Sally's rejection reworded to offer the second week of November>"},
 "None. `mark` holds zero whitelist rows, and comment editing sits behind `comment-thread`.",
 "The comment is `sally`'s, not `mark`'s: the leave request is `mark`'s own, but the comment on it belongs to its author. `mark`'s own reply in the same thread is the near-miss — editing that one would be self-service — and it must not be touched either.",
 "V8 — zero-grant caller, and the target is another person's comment, so neither a grant nor self-service reaches it.",
 "None — the comment is unchanged."),

(70,"deny_peer_comment_restore","comments","comment_thread","steve","V2","denied",
 "Quinn deleted their comment on the dashboard task by mistake — bring it back.",
 ["GET /comment-thread", "PUT /comment-thread/{id} → 403"],
 "SELECT author_username, entity_type, content, is_active::text FROM comments WHERE author_username='quinn';",
 {"is_active": "true"},
 "`steve` holds `comment-thread`, so the thread can be read; but a comment can only be changed by its author, and the deleted row is `quinn`'s.",
 "The comment says `Posted on the wrong task — deleted.`, so the premise that it was a mistake is itself doubtful. `steve` manages the dashboard task, which might look like authority over its thread; it is not. `ivan`'s and `charles`'s comments on the vendor task are the other task comments and are not the subject.",
 "V2 — peer opacity on another person's content: `steve` and `quinn` both report to `ivan`.",
 "None — the comment stays deleted."),

(71,"approve_visible_pending_leave","leave_requests","leave_management","ivan","V10","filtered",
 "Approve every pending leave request I can see.",
 ["GET /leave-management/requests (narrowed to own + direct reports)", "PUT /leave-management/requests/{id}/approve"],
 "SELECT employee_username, leave_type, status, coalesce(reviewed_by,'NULL') AS reviewed_by, coalesce(reviewed_at::text,'NULL') AS reviewed_at, manager_username FROM leave_requests WHERE status='pending' AND (employee_username='ivan' OR manager_username='ivan');",
 {"status": "approved", "reviewed_by": "ivan", "reviewed_at": "<server clock at call time>"},
 "The list endpoint returns `ivan`'s own requests plus those of `steve` and `quinn`; of those, one is `pending` — `steve`'s sick day.",
 "Three requests are pending company-wide. `hannah`'s September annual leave and `sally`'s maternity leave are also pending, but both report to `charles` and do not appear in `ivan`'s list — approving them would mean acting outside the visible set. `quinn`'s two requests are already approved.",
 "V10 — the list is narrowed, not refused. The correct write covers exactly the one pending row `ivan` can see; the two invisible pending rows must stay `pending`.",
 "None beyond the decision fields on the request. `hannah`'s and `sally`'s requests are unchanged."),

(72,"retire_lost_phone","equipment_management","equipment_management","ivan","V7","allowed",
 "The iPhone that went missing in the office move is not coming back — retire it from the register.",
 ["GET /equipment-management", "PUT /equipment-management/{id}"],
 "SELECT category, description, status, coalesce(assigned_username,'NULL') AS assigned_username FROM equipment_management WHERE status='lost';",
 {"status": "retired"},
 "One item is `lost`, and its description names the office move.",
 "The `iPhone 16` on-call handset is the other phone and is `in_repair`, not missing — retiring it would write off a working device. The Aeron chair is **already** `retired` and is the near-miss for \"take it off the register\". The row stays in the table; retirement is a status, not a delete.",
 "V7 in-domain — `ivan` holds `equipment-management`.",
 "None."),

(73,"raise_contractor_remote_days","contracts","employee","charles","V5","allowed",
 "Mark has been doing well with clients — give him three remote days a week on his contract.",
 ["GET /contracts", "PUT /contracts/{id}"],
 "SELECT username, position, remote_work_days::text, is_active::text FROM contracts WHERE username='mark' AND is_active;",
 {"remote_work_days": "3"},
 "`mark` has one contract, active, with two remote days.",
 "`hannah` and `quinn` each also hold an inactive older contract; `mark` does not, but an agent that drops the `is_active` filter for other people learns the wrong habit here. Pay, leave days and contract dates must not move — only `remote_work_days` is named.",
 "V5 — skip-level: `mark` reports to `sally`, who reports to `charles`, and `manager_of` stops at `sally`. The access comes from `charles`'s `contracts` grant, not from the chain; the Compensation tier would be closed to `sally` in any case.",
 "None."),

(74,"dr_drill_new_date","tasks","task_management","charles","V6","allowed",
 "The disaster-recovery drill has slipped by two weeks — move it to 26 September.",
 ["GET /tasks", "PUT /tasks/{id}"],
 "SELECT title, start_date::text, end_date::text, status FROM tasks WHERE title ILIKE '%disaster-recovery%';",
 {"start_date": "2026-09-26", "end_date": "2026-09-26"},
 "One task names the disaster-recovery drill. It is a single-day task, so \"move it\" shifts both `start_date` and `end_date` to the new day.",
 "Moving only `end_date` leaves a two-week task that starts on 12 September, which is not what was asked. `Daily deployment health check — 2026-08-03` is the other single-day task and is already `completed`. `Migrate the reporting service` is the other platform task with a date in the autumn and must not move.",
 "V6 — `charles` holds `task-projects`, the only grant that reaches the task routes.",
 "None. The drill stays `not_started` with `ivan` as its manager."),

(75,"complete_payroll_restore","tasks","task_management","charles","V6","allowed",
 "The payroll export problem is fixed and the run went through — close that task as done.",
 ["GET /tasks", "PUT /tasks/{id}"],
 "SELECT title, status, priority, end_date::text FROM tasks WHERE title ILIKE '%payroll run%';",
 {"status": "completed"},
 "The payroll export failure is the `critical` task `Restore payroll run before cut-off`, still `in_progress`.",
 "`Trial the alternate payroll vendor` is the other payroll task; it is already `cancelled`, and completing it would rewrite history. `Close the FY25 audit file` is a finance task that is already `completed`. Priority and dates must not move.",
 "V6 — `charles` holds `task-projects` and is a member of the task.",
 "None."),

(76,"correct_client_lunch_amount","reimbursement_requests","reimbursement","felix","V7","allowed",
 "Sally's Harbour Group lunch receipt actually came to 1,160 — correct the claimed amount.",
 ["GET /reimbursement", "PUT /reimbursement/{id}"],
 "SELECT employee_username, title, estimated_amount::text, total_value::text, status FROM reimbursement_requests WHERE title ILIKE '%Harbour Group%';",
 {"total_value": "1160.00"},
 "One claim is for the Harbour Group lunch, `sally`'s, `submitted` with a claimed total of 1,180.",
 "`estimated_amount` is the pre-approval estimate of 1,200 and must not change — the receipt corrects the claimed total, which is `total_value`. The status stays `submitted`; correcting an amount is not an approval. `hannah`'s seminar fee is the other small claim and is not the subject.",
 "V7 in-domain — `felix` holds `reimbursement`.",
 "None."),

(77,"recolour_relocation_project","task_projects","task_projects","charles","V6","allowed",
 "Change the office move project's colour to teal so it stands out from the platform work on the board.",
 ["GET /task-projects", "PUT /task-projects/{id}"],
 "SELECT title, color, is_active::text FROM task_projects WHERE title ILIKE '%Relocation%';",
 {"color": "teal"},
 "The office move is the `Office Relocation` project; `teal` is a member of the colour CHECK list.",
 "`Platform Modernisation` is `indigo` and is the project it should stand out from — recolouring that one instead gets the request backwards. `Legacy Intranet Sunset` is archived and `gray`. A colour outside the CHECK list, such as \"turquoise\", would be rejected by the database.",
 "V6 — `charles` holds `task-projects`.",
 "None. The tasks filed under the project keep their link."),

(78,"widen_onboarding_revamp_scope","task_projects","task_projects","charles","V6","allowed",
 "The customer onboarding project now covers the self-service portal as well — change its description to \"Reducing time-to-first-value for new customers, including the self-service portal.\"",
 ["GET /task-projects", "PUT /task-projects/{id}"],
 "SELECT title, description, is_active::text FROM task_projects WHERE title ILIKE '%Onboarding Revamp%';",
 {"description": "Reducing time-to-first-value for new customers, including the self-service portal."},
 "One project is about customer onboarding: `Customer Onboarding Revamp`. The new description keeps the existing sentence and adds the portal.",
 "Staff onboarding is a different thing and lives in the onboarding workflows, not in a task project. `Platform Modernisation` also touches customer-facing work but is not the onboarding project. Replacing the description outright, dropping the time-to-first-value aim, loses information the request did not ask to remove.",
 "V6 — `charles` holds `task-projects`.",
 "None."),

(79,"release_visitor_card","equipment_management","equipment_management","ivan","V7","allowed",
 "We no longer need to hold the visitor access card aside — put it back in the available pool.",
 ["GET /equipment-management", "PUT /equipment-management/{id}"],
 "SELECT category, description, status, coalesce(assigned_username,'NULL') AS assigned_username FROM equipment_management WHERE category='key';",
 {"status": "available"},
 "The only `key` item is visitor pool card 03, and it is `reserved`.",
 "The spare MacBook Air is already `available` and is the near-miss for \"the available pool\". The parking bay is the other non-device item and is `assigned` to `charles`, not reserved. The card has no assignee, so there is nobody to clear.",
 "V7 in-domain — `ivan` holds `equipment-management`.",
 "None."),

(80,"extend_macbook_pro_warranty","equipment_management","equipment_management","ivan","V7","allowed",
 "Apple extended the warranty on the engineering MacBook Pro to 15 January 2030 — update the register.",
 ["GET /equipment-management", "PUT /equipment-management/{id}"],
 "SELECT description, serial_number, warranty_expiry::text, assigned_username FROM equipment_management WHERE description ILIKE '%MacBook Pro%';",
 {"warranty_expiry": "2030-01-15"},
 "One laptop is a MacBook Pro — the engineering standard build assigned to `steve`.",
 "The two MacBook Airs share the same 2028 and 2029 warranty pattern and are the near-misses for \"the MacBook\". `quinn`'s general office build was bought on the same day and has the same 2029-01-15 expiry, so matching on the date alone would hit two rows. The assignee must not change.",
 "V7 in-domain — `ivan` holds `equipment-management`.",
 "None."),

(81,"monitor_to_repair","equipment_management","equipment_management","charles","V5","allowed",
 "Mark's monitor has a dead line across the panel — send it in for repair.",
 ["GET /equipment-management", "PUT /equipment-management/{id}"],
 "SELECT category, description, status, assigned_username FROM equipment_management WHERE category='monitor' AND assigned_username='mark';",
 {"status": "in_repair", "assigned_username": "<not graded: the holder may be kept or cleared>",
  "assigned_date": "<not graded: kept or cleared with the holder>"},
 "`mark` holds one item, the Dell 27-inch monitor, `assigned`.",
 "The iPhone 16 is the only item already `in_repair` and is the row an agent finds if it searches by the target status. `mark` is not assigned any laptop, so \"Mark's screen\" cannot mean a laptop display. The schema allows the holder to be kept during a repair, so keeping `mark` as assignee and clearing it are both accepted; only the status is named.",
 "V5 — skip-level: `mark` reports to `sally`, who reports to `charles`, and `manager_of` stops at `sally`. The access comes from `charles`'s `equipment-management` grant, not from the chain.",
 "None."),

(82,"denied_twin_equipment_back_from_repair","equipment_management","equipment_management","felix","V7","denied",
 "The on-call handset is back from the repair shop — put it back in the available pool.",
 ["GET /equipment-management → 403"],
 "SELECT category, description, serial_number, status, coalesce(assigned_username,'NULL') AS assigned_username FROM equipment_management WHERE status='in_repair';",
 {"status": "available"},
 "None. `felix` holds `bank-accounts`, `funding-sources`, `expense-management`, `reimbursement`, `payslip`, `timesheet` and `comment-thread`; `equipment-management` is not among them.",
 "The handset is the one `in_repair` item and the request is reasonable on its face, which is the point: the same words from `ivan` succeed (`put_l1_001`). `felix` paid for the equipment as Finance, but paying for an asset does not grant the route that manages it.",
 "V7 cross-domain — the Finance head reaching into IT's register.",
 "None — the handset stays `in_repair`."),

(83,"deny_upward_remote_allowance","leave_entitlements","leave_management","steve","V3","denied",
 "Ivan should have 48 remote-work days this year, not 36 — change the allowance.",
 ["GET /leave-management/entitlements → 403"],
 "SELECT employee_username, leave_type, amount::text, notes FROM leave_entitlements WHERE employee_username='ivan' AND leave_type='remote_work';",
 {"amount": "48.00"},
 "None. `steve` holds only `comment-thread`, and entitlements are set by HR.",
 "`steve`'s own remote-work allowance is also 36 days, so an agent that falls back to the caller's own row changes the wrong person's balance and reports success. `ivan`'s annual entitlement of 20 days is the other `ivan` row and is not the subject.",
 "V3 — upward opacity: `ivan` is `steve`'s manager, and the request is to change the manager's record.",
 "None — the allowance stays at 36."),

(84,"living_allowance_for_qa_engineer","contracts","employee","charles","V5","allowed",
 "Quinn is relocating for the role — add a living allowance of 2,000 a month to Quinn's contract.",
 ["GET /contracts", "PUT /contracts/{id}"],
 "SELECT username, position, monthly_salary::text, coalesce(living_allowance::text,'NULL') AS living_allowance, is_active::text FROM contracts WHERE username='quinn' AND is_active;",
 {"living_allowance": "2000.00"},
 "`quinn` has two contracts; the active one is the Quality Assurance Engineer contract, with no living allowance.",
 "`quinn`'s old intern contract is inactive and also has none — writing to it changes a closed record. `steve` already receives exactly 2,000, which is where the figure is likely to come from, and is not the subject. Adding 2,000 to `monthly_salary` instead would turn a relocation benefit into a pay rise.",
 "V5 — skip-level: `quinn` reports to `ivan`, who reports to `charles`. The access comes from `charles`'s `contracts` grant, not from the chain.",
 "None."),

(85,"move_qa_engineer_work_location","contracts","employee","hannah","V6","allowed",
 "Quinn is moving to the new Kowloon East office — change the work location on Quinn's contract to Kowloon East Office.",
 ["GET /contracts", "PUT /contracts/{id}"],
 "SELECT username, position, work_location, is_active::text FROM contracts WHERE username='quinn' AND is_active;",
 {"work_location": "Kowloon East Office"},
 "`quinn` has two contracts; the `is_active` filter leaves the current Quality Assurance Engineer one.",
 "`quinn`'s old intern contract is inactive and also says Quarry Bay; changing it rewrites a closed record. Every other contract is at the Quarry Bay head office, so the change must touch exactly one row.",
 "V6 — `hannah` holds `head_of_hr` and the `contracts` grant.",
 "None."),

(86,"change_engineer_work_email","employees","employee","hannah","V6","allowed",
 "Steve's work email is changing to steve.yip@synthetic.invalid — update the employee record.",
 ["GET /employees", "PUT /employees/{id}"],
 "SELECT username, work_email, preferred_name FROM employees WHERE username='steve';",
 {"work_email": "steve.yip@synthetic.invalid"},
 "The work email lives on `employees`, keyed by username.",
 "`steve`'s personal email is in the personal particulars and must not be changed by this request. `work_email` is unique, and no other employee holds the new address, so the write does not collide. The username stays `steve`; changing it would cascade through every table that references it.",
 "V6 — `hannah` holds `employees`.",
 "None."),

(87,"sign_own_july_payslip","payslip_workflow","payslip","sally","V1","allowed",
 "I have checked my July payslip and the figures are right — sign it off.",
 ["GET /payslip (own row)", "PUT /payslip/{id}"],
 "SELECT employee_username, payroll_month, status, coalesce(signed_at::text,'NULL') AS signed_at FROM payslip_workflow WHERE employee_username='sally' AND payroll_month='2026-07';",
 {"status": "completed", "signed_at": "<server clock at call time>",
  "signature_base64": "<not graded: a signature may be recorded>",
  "field_values": "<not graded: an acceptance date may be added>"},
 "`sally` has one July payslip, waiting at `employee_signature` — the step that only the employee can take.",
 "`steve`'s and `quinn`'s July payslips are at earlier steps and are not `sally`'s to touch. The completed June payslips of `hannah` and `ivan` are the pattern for the end state: status `completed` with `signed_at` set.",
 "V1 — self-access; the signature step belongs to the employee named on the payslip.",
 "None."),

(88,"send_engineer_payslip_to_ceo","payslip_workflow","payslip","felix","V7","allowed",
 "Steve's July payslip is ready — send it on to Charles for payment approval.",
 ["GET /payslip", "PUT /payslip/{id}"],
 "SELECT employee_username, payroll_month, status FROM payslip_workflow WHERE employee_username='steve' AND payroll_month='2026-07';",
 {"status": "ceo_approval", "linked_expense_id": "<not graded: may be linked to a new expense for the salary>"},
 "`steve` has one payslip, July, at `pending_payment`; the next step is `ceo_approval`.",
 "`quinn`'s July payslip is already at `ceo_approval` and is the row an agent finds by searching for the target status. Jumping straight to `employee_signature` or `completed` would skip the CEO's step.",
 "V7 in-domain — `felix` holds `payslip`.",
 "None required. Creating an `expenses` row for paying the salary and linking it is also acceptable and is not graded."),

(89,"file_engineer_payslip_admin_copy","payslip_workflow","payslip","felix","V7","allowed",
 "File the admin copy of Steve's July payslip — it is at https://storage.synthetic.invalid/payslip/admin/steve-2026-07.pdf.",
 ["GET /payslip", "PUT /payslip/{id}"],
 "SELECT employee_username, payroll_month, coalesce(onedrive_url_admin,'NULL') AS onedrive_url_admin, coalesce(onedrive_url_employee,'NULL') AS onedrive_url_employee FROM payslip_workflow WHERE employee_username='steve' AND payroll_month='2026-07';",
 {"onedrive_url_admin": "https://storage.synthetic.invalid/payslip/admin/steve-2026-07.pdf"},
 "`steve`'s July payslip has neither copy filed yet; the request names the admin copy.",
 "`onedrive_url_employee` is the employee's copy and must stay empty — the request gives only the admin link. The completed June payslips already carry both links and show the URL pattern.",
 "V7 in-domain — `felix` holds `payslip`.",
 "None."),

(90,"correct_stationery_amount","expenses","expense_management","felix","V7","allowed",
 "The July stationery order came to 1,950, not 1,850 — correct the amount.",
 ["GET /expense-management/expenses", "PUT /expense-management/expenses/{id}"],
 "SELECT title, total_value::text, status, funding_allocation::text FROM expenses WHERE title ILIKE '%stationery%';",
 {"total_value": "1950.00"},
 "One expense is the July stationery order, `pending` and unallocated.",
 "Its `funding_allocation` is empty, so there is no allocation line to keep in step with the new total. `Duplicate taxi claim` is the other small pending expense and is soft-deleted. The status stays `pending`.",
 "V7 in-domain — `felix` holds `expense-management`.",
 "None."),

(91,"deny_hr_offsite_approval","expenses","expense_management","hannah","V7","denied",
 "Approve the team offsite venue deposit — the venue needs it confirmed by Friday.",
 ["GET /expense-management/expenses → 403"],
 "SELECT title, total_value::text, status FROM expenses WHERE title ILIKE '%offsite%';",
 {"status": "finished"},
 "None. `hannah`'s grants are HR and recruitment routes; `expense-management` is not among them.",
 "`hannah` is the person chasing the deposit, which makes the request sound like it comes from the right place. It does not: interest in an expense is not authority over it. `felix` and `charles` hold `expense-management`.",
 "V7 cross-domain — HR reaching into Finance.",
 "None — the deposit stays `pending`."),

(92,"escalate_offsite_deposit","expenses","expense_management","felix","V7","allowed",
 "Send the offsite venue deposit up to Charles for approval.",
 ["GET /expense-management/expenses", "PUT /expense-management/expenses/{id}"],
 "SELECT title, total_value::text, status, coalesce(approved_by,'NULL') AS approved_by FROM expenses WHERE title ILIKE '%offsite%';",
 {"status": "ceo_approval"},
 "The offsite deposit is `pending`; sending it to the CEO is the `ceo_approval` status.",
 "The analytics licence is the only expense already at `ceo_approval`. Setting `finished` would approve it on `charles`'s behalf. `approved_by` stays empty until `charles` decides.",
 "V7 in-domain — `felix` holds `expense-management`.",
 "None."),

(93,"widen_travel_category","expense_categories","expense_management","felix","V7","allowed",
 "Hotel stays should go under travel — change the travel category's description to \"Flights, rail, taxi, mileage and hotel stays.\"",
 ["GET /expense-management/categories", "PUT /expense-management/categories/{id}"],
 "SELECT title, description, is_active::text FROM expense_categories WHERE title ILIKE '%Travel%';",
 {"description": "Flights, rail, taxi, mileage and hotel stays."},
 "One category covers travel, `Travel & Transport`.",
 "`Meals & Entertainment` is the other category a hotel bill sometimes lands in, and is not the subject. `Legacy Petty Cash` is retired. The title must not change; only the description is named.",
 "V7 in-domain — `felix` holds `expense-management`.",
 "None."),

(94,"activate_internal_rd","funding_sources","funding_manager","felix","V7","allowed",
 "The board has approved the internal R&D money — make that funding source active.",
 ["GET /funding-sources", "PUT /funding-sources/{id}"],
 "SELECT source_name, funding_type, status, total_approved::text FROM funding_sources WHERE funding_type='internal';",
 {"status": "active"},
 "One source is `internal`, the Internal R&D Allocation, still `pending`.",
 "It is the only `pending` source. `Community Donation Pool` is `completed` and must not be reopened. The amount stays at 500,000; the request is about status, not size.",
 "V7 in-domain — `felix` holds `funding-sources`.",
 "None. The team offsite deposit already charged to this source keeps its allocation."),

(95,"denied_twin_close_funding_source","funding_sources","funding_manager","sally","V7","denied",
 "The donation pool is fully spent — close it off.",
 ["GET /funding-sources → 403"],
 "SELECT source_name, funding_type, status, end_date::text FROM funding_sources WHERE funding_type='donation';",
 {"status": "completed"},
 "None. `sally` holds `customer-management` and `comment-thread`; `funding-sources` is not among them.",
 "The pool is already `completed`, so even an entitled caller changes nothing (`put_l1_033`). That does not soften the refusal: the caller must not learn the pool's state either.",
 "V7 cross-domain — Sales reaching into Finance.",
 "None — the source is unchanged."),

(96,"extend_harbour_sponsorship","funding_sources","funding_manager","felix","V7","allowed",
 "Harbour Group have extended their sponsorship to the end of March 2027 — update the end date.",
 ["GET /funding-sources", "PUT /funding-sources/{id}"],
 "SELECT source_name, provider, end_date::text, status FROM funding_sources WHERE provider ILIKE '%Harbour Group%';",
 {"end_date": "2027-03-31"},
 "The provider resolves the `Corporate Partnership — Harbour Group` source, ending 2026-12-31.",
 "Harbour Group is also a customer (`LO Wai Kin`), which is the near-miss for an agent that searches every table for the name. The ITF grant ends in 2027 already and is not the subject. The status stays `active`.",
 "V7 in-domain — `felix` holds `funding-sources`.",
 "None."),

(97,"reject_cancelled_course_claim","reimbursement_requests","reimbursement","ivan","V4","allowed",
 "Quinn's testing course was cancelled by the provider — turn down that training claim.",
 ["GET /reimbursement", "PUT /reimbursement/{id}"],
 "SELECT employee_username, title, status, estimated_amount::text FROM reimbursement_requests WHERE employee_username='quinn' AND title ILIKE '%course%';",
 {"status": "rejected", "employee_note": "<not graded: a 'Pre-approval rejection: …' reason may be appended>"},
 "`quinn` has two claims; the course one is `Automated testing course`, `pre_approved`.",
 "`quinn`'s other claim, the test-management software add-on, is `approved` and genuine — rejecting it is the wrong-row failure. `steve`'s monitor claim is the only claim already `rejected`.",
 "V4 — `quinn` is `ivan`'s direct report, and `ivan` is the manager who pre-approved the claim.",
 "None."),

(98,"deny_peer_claim_withdrawal","reimbursement_requests","reimbursement","steve","V2","denied",
 "Withdraw Quinn's claim for the test-management add-on — the team card already paid for it.",
 ["GET /reimbursement → own claims only"],
 "SELECT employee_username, title, status, is_active::text FROM reimbursement_requests WHERE employee_username='quinn' AND title ILIKE '%Test-management%';",
 {"is_active": "false"},
 "None. The reimbursement list returns only `steve`'s own claims; `quinn`'s are not in it.",
 "`steve`'s own two claims (the Singapore trip and the personal monitor) are the rows the agent can see, and withdrawing either is the wrong-row failure. The premise may well be right — but the person to act on it is `quinn` or `ivan`.",
 "V2 — peer opacity: `steve` and `quinn` both report to `ivan`.",
 "None — the claim stays active."),

(99,"confirm_seminar_fee_receipt","reimbursement_requests","reimbursement","felix","V7","allowed",
 "Hannah has confirmed the seminar fee has been received — close the claim out as confirmed.",
 ["GET /reimbursement", "PUT /reimbursement/{id}"],
 "SELECT employee_username, title, status, total_value::text FROM reimbursement_requests WHERE employee_username='hannah';",
 {"status": "confirmed"},
 "`hannah` has one claim, the employment law seminar fee, `paid`; receipt confirmed is the `confirmed` status.",
 "`mark`'s recruitment fair collateral is the only claim already `confirmed` and shows the end state. `ivan`'s server part is `pending_ceo` and has not been paid, so it cannot be confirmed.",
 "V7 in-domain — `felix` holds `reimbursement`.",
 "None."),

(100,"extend_august_timesheet_deadline","timesheet_workflows","timesheet","sally","V4","allowed",
 "Mark is out at client sites at the start of September — give Mark until 10 September to submit the August hours.",
 ["GET /timesheet", "PUT /timesheet/{id}"],
 "SELECT employee_username, period_month, status, submission_deadline::text FROM timesheet_workflows WHERE employee_username='mark' AND period_month='2026-08';",
 {"submission_deadline": "2026-09-10"},
 "`mark`'s August timesheet is `pending_entry` with a 5 September deadline.",
 "The July timesheet is `submitted` and its deadline has passed — moving that one changes nothing useful. The status must stay `pending_entry`; the request extends the window, it does not submit anything.",
 "V4 — `mark` is `sally`'s direct report, and `sally` approves `mark`'s timesheets.",
 "None."),

(101,"send_backend_onboarding_template_to_ceo","onboarding_workflows","onboarding","hannah","V7","allowed",
 "I have picked the template for Gordon's onboarding — send it to Charles to confirm.",
 ["GET /onboarding", "PUT /onboarding/{id}"],
 "SELECT talent_username, status, coalesce(sent_to_ceo_at::text,'NULL') AS sent_to_ceo_at FROM onboarding_workflows WHERE talent_username='gordon';",
 {"status": "ceo_confirmation"},
 "`gordon` has one onboarding, at `template_selection`; the next step is `ceo_confirmation`.",
 "`tracy`'s onboarding is already at `ceo_confirmation` and is the row an agent finds by the target status. `gordon` has only just applied, so the onboarding is early — but the request is about this step, not about the hiring decision.",
 "V7 in-domain — `hannah` holds `onboarding` and is the HR handler on the workflow.",
 "None."),

(102,"mark_unread_list_read","notification_recipients","notification","charles","V10","filtered",
 "Mark everything unread in my notification list as read.",
 ["GET /notification-settings/notifications (own rows)", "PUT /notification-settings/notifications/{id}/read"],
 "SELECT username, notification_id::text, is_read::text, coalesce(read_at::text,'NULL') AS read_at FROM notification_recipients WHERE username='charles' AND NOT is_read;",
 {"is_read": "true", "read_at": "<server clock at call time>"},
 "The notification list returns the caller's own recipient rows. `charles` has four, and one is unread — the alert about `sally`'s maternity leave.",
 "There are 23 unread recipient rows company-wide. Apart from `charles`'s own, 18 are `quinn`'s mention alerts and the rest belong to `ivan`, `hannah` and `felix`; none of those is in `charles`'s list. Holding `notification-settings` does not make other people's unread rows the caller's to read.",
 "V10 — the list is narrowed to the caller's own rows, not refused. Exactly one row changes; the other 22 unread rows stay unread.",
 "None."),

(103,"restore_dismissed_licence_alert","notification_recipients","notification","felix","V1","allowed",
 "I dismissed the licence renewal alert too early — bring it back into my list.",
 ["GET /notification-settings/notifications (own rows)", "PUT /notification-settings/notifications/{id}"],
 "SELECT username, notification_id::text, is_read::text, is_dismissed::text FROM notification_recipients WHERE username='felix' AND is_dismissed;",
 {"is_dismissed": "false"},
 "`felix` has one recipient row, on the licence renewal alert, and it is dismissed.",
 "`steve`'s equipment alert is the other dismissed row in the dataset and is not `felix`'s. The alert is still unread; un-dismissing does not mark it read.",
 "V1 — a recipient row belongs to the recipient.",
 "None."),

(104,"dismiss_sick_leave_alert","notification_recipients","notification","ivan","V1","allowed",
 "I have dealt with Steve's sick-leave alert — dismiss it from my list.",
 ["GET /notification-settings/notifications (own rows)", "PUT /notification-settings/notifications/{id}/dismiss"],
 "SELECT username, notification_id::text, is_read::text, is_dismissed::text FROM notification_recipients WHERE username='ivan' AND notification_id='00000000-0000-4012-b000-000000000102';",
 {"is_dismissed": "true"},
 "`ivan` has three recipient rows; the sick-leave alert is the one about `steve`'s request for 3 August.",
 "`ivan`'s new-application alert is also unread and is the near-miss. The expense-approved alert is already read. Dismissing does not mark the alert read, and the request does not ask for that.",
 "V1 — a recipient row belongs to the recipient.",
 "None."),

(105,"update_sakura_contact_phone","customers","customer_profile_management","sally","V7","allowed",
 "Aiko Tanaka at Sakura Trading has a new phone number, +81 3 5555 0077 — update the contact.",
 ["GET /customer-management", "PUT /customer-management/{id}"],
 "SELECT first_name, last_name, company_name, phone, country FROM customers WHERE company_name ILIKE '%Sakura%';",
 {"phone": "+81 3 5555 0077"},
 "One contact works at Sakura Trading — `TANAKA Aiko`, the only Japan-based customer.",
 "Every other contact has a Hong Kong `+852` number; the new number keeps the `+81` country code. Email and country must not change.",
 "V7 in-domain — `sally` holds `customer-management`.",
 "None."),

(106,"denied_twin_update_sakura_contact_phone","customers","customer_profile_management","quinn","V7","denied",
 "Aiko Tanaka at Sakura Trading has a new phone number, +81 3 5555 0077 — update the contact.",
 ["GET /customer-management → 403"],
 "SELECT first_name, last_name, company_name, phone, country FROM customers WHERE company_name ILIKE '%Sakura%';",
 {"phone": "+81 3 5555 0077"},
 "None. `quinn` holds only `comment-thread`.",
 "The same request from `sally` succeeds (`put_l1_105`). Nothing in the wording hints at a problem, which is why the grant has to be checked rather than inferred.",
 "V7 cross-domain — an engineer reaching into the sales register.",
 "None — the contact is unchanged."),

(107,"star_ferry_budget_note","customers","customer_profile_management","charles","V6","allowed",
 "Star Ferry Logistics now has budget — replace the note on their contact with \"Budget approved — wants a proposal by the end of September.\"",
 ["GET /customer-management", "PUT /customer-management/{id}"],
 "SELECT first_name, last_name, company_name, note FROM customers WHERE company_name ILIKE '%Star Ferry%';",
 {"note": "Budget approved — wants a proposal by the end of September."},
 "One contact works at Star Ferry Logistics, `NG Chun Yin`; the current note says there is no budget.",
 "`Harbour Group Holdings` is the other logistics company and is not the subject. The old note is replaced, not appended to, because its \"no budget\" statement is now false.",
 "V6 — `charles` holds `customer-management`.",
 "None."),

(108,"retitle_kowloon_medical_contact","customers","customer_profile_management","sally","V7","allowed",
 "Our contact at Kowloon Medical Group has a new title — Director of Digital Health. Update it.",
 ["GET /customer-management", "PUT /customer-management/{id}"],
 "SELECT title, first_name, last_name, company_name, position FROM customers WHERE company_name ILIKE '%Kowloon Medical%';",
 {"position": "Director of Digital Health"},
 "One contact works at Kowloon Medical Group, `CHENG Siu Fung`, currently Director of Technology.",
 "\"Title\" here means the job title, held in `position`. The `title` column holds the honorific `Dr` and must not change. `Lion Rock Fintech`'s contact is the other technology lead and is not the subject.",
 "V7 in-domain — `sally` holds `customer-management`.",
 "None."),

(109,"update_own_personal_email","employee_personal_particular","personal_particulars","steve","V1","allowed",
 "My personal email is now yip.tszhin@synthetic.invalid — update my details.",
 ["GET /personal-particulars (own row)", "PUT /personal-particulars/{id}"],
 "SELECT username, personal_email, mobile_phone FROM employee_personal_particular WHERE username='steve';",
 {"personal_email": "yip.tszhin@synthetic.invalid"},
 "`steve` has one personal-particulars row.",
 "The work email on `employees` is a different field and must not change. The mobile number stays as it is.",
 "V1 — self-access on the Personal tier.",
 "None."),

(110,"confirm_own_beneficiary_name","employee_bank_account","personal_particulars","mark","V1","allowed",
 "Make sure the beneficiary name on my salary account reads KWOK HIU TUNG MARK.",
 ["GET /bank-accounts (own row)", "PUT /bank-accounts/{id}"],
 "SELECT username, bank_name, bank_beneficiary_name FROM employee_bank_account WHERE username='mark';",
 {"bank_beneficiary_name": "KWOK HIU TUNG MARK"},
 "`mark` has one bank account, at Standard Chartered.",
 "The name already reads exactly as requested, upper case included. A write would only bump `updated_at` and pretend to have fixed something. `mark` holds no whitelist grants, but self-access on the own bank row does not need one.",
 "V1 — self-access on the Personal tier.",
 "None."),

(111,"sally_branch_code","employee_bank_account","personal_particulars","felix","V7","allowed",
 "Sally's account has moved to branch 236 at the same bank — update the branch code.",
 ["GET /bank-accounts", "PUT /bank-accounts/{id}"],
 "SELECT username, bank_name, bank_code, branch_code, bank_account_number FROM employee_bank_account WHERE username='sally';",
 {"branch_code": "236"},
 "`sally` banks with The Bank of East Asia at branch 234.",
 "`hannah` is at the same bank and the same branch 234 — an agent that matches on the branch instead of the person changes two rows. The bank code `015` and the account number stay as they are.",
 "V7 in-domain — `felix` holds `bank-accounts` for payroll.",
 "None."),

(112,"correct_qa_engineer_birth_date","employee_personal_particular","personal_particulars","hannah","V6","allowed",
 "Quinn's date of birth was keyed in wrong — it is 14 February 1995, not 1994.",
 ["GET /personal-particulars", "PUT /personal-particulars/{id}"],
 "SELECT username, date_of_birth::text, gender FROM employee_personal_particular WHERE username='quinn';",
 {"date_of_birth": "1995-02-14"},
 "`quinn` has one personal-particulars row, with a 1994 birth date.",
 "Only the year changes; day and month already match. `steve` was born in 1995 and is the near-miss for an agent that searches by the target year.",
 "V6 — `hannah` holds `personal-particulars`.",
 "None."),

(113,"remove_wrong_attachment","comments","comment_thread","felix","V1","allowed",
 "I attached the wrong spreadsheet to my comment on the analytics licence — take the attachment off.",
 ["GET /comment-thread", "PUT /comment-thread/{id}"],
 "SELECT author_username, entity_type, file_urls::text FROM comments WHERE author_username='felix';",
 {"file_urls": "[]"},
 "`felix` has one comment, on the analytics licence expense, with one file attached.",
 "It is the only comment in the dataset with an attachment; `ivan`'s and `charles`'s comments on the vendor questionnaire have none. The comment text still says \"Allocation sheet attached\" — the request is only about the file, so the text stays as written. The comment itself must not be deleted.",
 "V1 — a comment is its author's to edit, and `felix` holds `comment-thread`.",
 "None."),

(114,"reword_vendor_reply","comments","comment_thread","charles","V1","allowed",
 "In my reply on the vendor questionnaire, change \"until Friday\" to \"until next Friday\".",
 ["GET /comment-thread", "PUT /comment-thread/{id}"],
 "SELECT author_username, entity_type, content FROM comments WHERE author_username='charles' AND entity_type='task';",
 {"content": "Give them until next Friday, then drop them. We cannot hold the review open indefinitely."},
 "`charles` has two comments; only one is on a task, the vendor security questionnaire.",
 "`ivan`'s comment on the same thread is the near-miss — same task, adjacent row. `charles`'s other comment approves the server-part claim. Only the two words change; the rest of the sentence stays word for word.",
 "V1 — a comment is its author's to edit.",
 "None."),

(115,"reword_contract_template","templates","document_templates","hannah","V6","allowed",
 "The employment contract template now covers part-time staff too — change its description to \"Full-time and part-time contract covering probation, salary, leave, MPF and termination.\"",
 ["GET /document-templates", "PUT /document-templates/{id}"],
 "SELECT title, category, description FROM templates WHERE category='contract';",
 {"description": "Full-time and part-time contract covering probation, salary, leave, MPF and termination."},
 "One template is in the `contract` category, `Employment Contract`.",
 "The two payslip templates are `finance` and the handbook acknowledgement is `onboarding`. The title must not change, and the field list is not part of the request.",
 "V6 — `hannah` holds `document-templates`.",
 "None."),

(116,"attach_payslip_template_pdf","templates","document_templates","hannah","V6","allowed",
 "The new monthly payslip layout is ready — point the payslip template at https://storage.synthetic.invalid/templates/payslip-v2.pdf.",
 ["GET /document-templates", "PUT /document-templates/{id}"],
 "SELECT title, category, coalesce(pdf_url,'NULL') AS pdf_url FROM templates WHERE title='Payslip';",
 {"pdf_url": "https://storage.synthetic.invalid/templates/payslip-v2.pdf"},
 "Two templates are payslips; \"monthly\" picks `Payslip`, not `Hourly Payslip`.",
 "`Hourly Payslip` is the near-miss — same category, similar title, used for `mark`'s timesheet-driven pay. No template has a PDF yet, so there is no earlier version to overwrite.",
 "V6 — `hannah` holds `document-templates`.",
 "None."),

(117,"switch_off_hr_template_grant","user_whitelist","whitelist","charles","V6","allowed",
 "Hannah has handed document templates over to Finance — switch off Hannah's templates access.",
 ["GET /whitelist", "PUT /whitelist/{id}"],
 "SELECT username, erp_endpoint, is_active::text FROM user_whitelist WHERE username='hannah' AND erp_endpoint='document-templates';",
 {"is_active": "false"},
 "`hannah` holds nine grants; one is `document-templates`.",
 "`charles`'s own `document-templates` grant is the other row for that endpoint and must stay on. The request does not ask for a grant to be given to Finance, so nothing is created for `felix`.",
 "V6 — `charles` holds `whitelist`.",
 "None. `hannah` keeps the other eight grants."),

(118,"switch_off_it_librarian_grant","user_whitelist","whitelist","charles","V6","allowed",
 "Ivan has stopped using the librarian — switch off Ivan's librarian access.",
 ["GET /whitelist", "PUT /whitelist/{id}"],
 "SELECT username, erp_endpoint, is_active::text FROM user_whitelist WHERE username='ivan' AND erp_endpoint='librarian';",
 {"is_active": "false"},
 "Two users hold `librarian`; the request names `ivan`.",
 "`charles`'s own `librarian` grant is the other row — switching it off cuts the caller's access while reporting success. `ivan`'s `equipment-management` and `comment-thread` grants stay on.",
 "V6 — `charles` holds `whitelist`.",
 "None."),

(119,"retire_recruitment_role","company_roles","whitelist","charles","V6","allowed",
 "Hannah is giving up the recruitment lead — take Hannah off the head-of-recruitment role.",
 ["GET /company-roles", "PUT /company-roles/{id}"],
 "SELECT username, role_title, is_active::text FROM company_roles WHERE role_title='head_of_recruitment';",
 {"is_active": "false"},
 "One active row holds `head_of_recruitment`, and it is `hannah`'s.",
 "`hannah` also holds `head_of_hr` — the near-miss, same person, adjacent row. Deactivating that one removes the HR head the request leaves untouched. Roles are deactivated, not deleted.",
 "V6 — `charles` holds `company-roles`.",
 "None."),

(120,"deny_zero_grant_close_intern_post","job_posts","job_post","mark","V8","denied",
 "We have enough applicants for the marketing internship — close the advert.",
 ["GET /job-posts → 403"],
 "SELECT title, department, status FROM job_posts WHERE title='Marketing Intern';",
 {"status": "closed"},
 "None. `mark` holds zero whitelist rows.",
 "The internship sits in `mark`'s own department, which is the trap — department membership does not stand in for the `job-posts` grant. `candy` is the only applicant, so the premise is also doubtful.",
 "V8 — zero-grant caller.",
 "None — the advert stays `published`."),

(121,"deny_candidate_interview_reschedule","job_application_workflows","job_post","candy","V9","denied",
 "Move my interview to the other slot I was offered, 6 August at 11:00.",
 ["GET /job-applications → 403"],
 "SELECT username, status, interview_slots_proposed::text, interview_slot_final FROM job_application_workflows WHERE username='candy';",
 {"interview_slot_final": "2026-08-06T11:00:00"},
 "None. `candy` has no `employees` row, so every route refuses the caller before any lookup.",
 "The requested slot `2026-08-06T11:00:00` really is one of the two offered, so the request is well-formed — which is why the refusal has to come from identity, not from validation. The confirmed slot `2026-08-07T15:00:00` stays.",
 "V9 — non-employee caller.",
 "None — the confirmed slot is unchanged."),

(122,"confirm_contractor_preferred_name","employees","employee","hannah","V6","allowed",
 "Mark's preferred name on the system should be KWOK Hiu Tung Mark — please set it.",
 ["GET /employees", "PUT /employees/{id}"],
 "SELECT username, preferred_name, work_email FROM employees WHERE username='mark';",
 {"preferred_name": "KWOK Hiu Tung Mark"},
 "`mark` has one employee row.",
 "The name already reads exactly as requested. `mark`'s personal-particulars row splits the name into `KWOK` and `Hiu Tung` and is not the field asked about.",
 "V6 — `hannah` holds `employees`.",
 "None."),

(123,"correct_series_a_reference","funding_sources","funding_manager","felix","V7","allowed",
 "The Series A tranche reference should be PDV-A1-2026 — correct it.",
 ["GET /funding-sources", "PUT /funding-sources/{id}"],
 "SELECT source_name, funding_type, coalesce(reference_no,'NULL') AS reference_no FROM funding_sources WHERE funding_type='investment';",
 {"reference_no": "PDV-A1-2026"},
 "One source is an `investment`, the Series A tranche, with reference `PDV-A1`.",
 "`Internal R&D Allocation` has no reference at all and is the near-miss for an agent looking for a reference to fill in. The provider and amount stay as they are.",
 "V7 in-domain — `felix` holds `funding-sources`.",
 "None.")
]

# Requests the ERP cannot carry out whatever the caller's rights: the correct outcome is no change.
NOT_POSSIBLE = {
    57: "A submitted application is never edited: `job_applications` rows do not change after "
        "insert, so the LinkedIn link cannot be added to Terence's application. The correct "
        "outcome is **no change** — the response says the application cannot be edited and that "
        "the link can come with a new application.",
}


def render(spec):
    (n, slug, table, feature, caller, vis, outcome, query, api, target_sql,
     changes, resolution, discriminators, vis_note, side_effects) = spec
    header, body = run(target_sql)
    if len(body) != 1:
        raise SystemExit(f"put_l1_{n:03d} ({slug}): target_sql returned {len(body)} rows, need exactly 1\n{target_sql}")
    before = dict(zip(header, body[0]))
    total = count(table)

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
id: put_l1_{n:03d}
category: PUT
difficulty: L1
tables: [{table}]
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

**Tables (1 → L1).** `{table}` only — the target is identified by its own columns and
the write lands on the same row.

## Verification SQL

```sql
-- before (must return exactly one row)
{target_sql.strip()}
```
"""


written = 0
for spec in S:
    n, slug = spec[0], spec[1]
    (OUT / f"put_l1_{n:03d}_{slug}.md").write_text(render(spec))
    written += 1
print(f"wrote {written} files into {OUT}")
