# All tables

The 28 tables in the research dataset, with one line on what each one holds. They are
listed in the order the seed files in [`sql/`](sql/) write them. Each table name links to
its full schema in [`schemas/`](schemas/). Row counts come from the research dataset.

On 2026-12-14 the set was cut from 61 to these 28 core tables. The 33 removed
tables were dropped from the research databases, along with three columns that pointed
at them (`tasks.recurrence_id`, `tasks.ai_instruction_id`,
`job_application_workflows.exercise_id`). The removed tables were:
`ai_conversations`, `articles`, `audit_log`, `bank_statement_records`, `bank_statements`, `company_events`, `customer_requirement_attachments`, `customer_requirement_snapshots`, `customer_requirements`, `email_notification_settings`, `exercise_tag_links`, `exercise_tags`, `exercises`, `funding_opportunities`, `hr_ops_workflows`, `hr_requests`, `job_application_notes`, `leave_management_workflow_events`, `market_research_companies`, `narrative_user_stories`, `narrative_user_story_pages`, `onboarding_documents`, `onboarding_workflow_notes`, `personal_note_shares`, `personal_notes`, `renewal_contract_workflow`, `renewal_contract_workflow_note`, `task_ai_instructions`, `task_recurrence_members`, `task_recurrences`, `technical_reports`, `user_requirement_annotations`, `user_requirement_stories`.

| ID | Table | Seed file | Rows | Description |
|---:|---|---|---:|---|
| 1 | [`company_roles`](schemas/company_roles.md) | `001` | 5 | Company roles held by each user (`ceo`, `head_of_hr`, `head_of_finance`, …) |
| 2 | [`employees`](schemas/employees.md) | `001` | 8 | Core employee record: username, work email, preferred name, manager, active flag |
| 3 | [`user_whitelist`](schemas/user_whitelist.md) | `001` | 45 | Users allowed to call each ERP endpoint |
| 4 | [`expense_categories`](schemas/expense_categories.md) | `002` | 6 | Categories for expenses and reimbursements |
| 5 | [`funding_sources`](schemas/funding_sources.md) | `002` | 5 | Approved funding (grants and similar): provider, amount approved, dates, status |
| 6 | [`task_projects`](schemas/task_projects.md) | `002` | 5 | Projects that tasks are grouped under |
| 7 | [`templates`](schemas/templates.md) | `002` | 4 | Document templates (PDF and field list) that the payslip workflow fills in |
| 8 | [`contracts`](schemas/contracts.md) | `003` | 10 | Employment contracts: position, type, dates, pay, leave days, remote days |
| 9 | [`employee_bank_account`](schemas/employee_bank_account.md) | `003` | 8 | Each employee's bank account details for payroll |
| 10 | [`employee_personal_particular`](schemas/employee_personal_particular.md) | `003` | 8 | Personal details: legal names, HKID, birth date, phone, address |
| 11 | [`leave_entitlements`](schemas/leave_entitlements.md) | `003` | 17 | Leave days granted to an employee by leave type and date range |
| 12 | [`task_team_members`](schemas/task_team_members.md) | `004` | 29 | People and their roles on a task |
| 13 | [`tasks`](schemas/tasks.md) | `004` | 16 | Work tasks: title, priority, status, project, dates |
| 14 | [`leave_requests`](schemas/leave_requests.md) | `005` | 9 | Leave applications: type, periods, manager, status, reviewer |
| 15 | [`expenses`](schemas/expenses.md) | `006` | 6 | Company expenses: category, amount, funding allocation, approval status |
| 16 | [`payslip_workflow`](schemas/payslip_workflow.md) | `006` | 6 | Monthly payslip workflow: fields, linked expense, employee signature |
| 17 | [`reimbursement_requests`](schemas/reimbursement_requests.md) | `006` | 8 | Employee claims for money back, with the approval chain and status |
| 18 | [`timesheet_workflows`](schemas/timesheet_workflows.md) | `006` | 6 | Hourly-paid timesheets per period: entries, total hours, approval |
| 19 | [`job_application_workflows`](schemas/job_application_workflows.md) | `007` | 10 | Hiring pipeline for a candidate: exercise, interview, scores, final decision |
| 20 | [`job_applications`](schemas/job_applications.md) | `007` | 10 | Candidate applications to a job post: contact details, resume, cover letter |
| 21 | [`job_posts`](schemas/job_posts.md) | `007` | 6 | Job openings: title, department, type, deadline, status |
| 22 | [`onboarding_workflows`](schemas/onboarding_workflows.md) | `008` | 7 | Onboarding of a new hire, from talent submission to CEO sign-off |
| 23 | [`customers`](schemas/customers.md) | `009` | 8 | CRM contacts: name, company, industry, source, contact details |
| 24 | [`equipment_management`](schemas/equipment_management.md) | `009` | 10 | Company equipment and software licences: status, assignee, warranty, renewal |
| 25 | [`comment_mentions`](schemas/comment_mentions.md) | `012` | 4 | Users @-mentioned in a comment |
| 26 | [`comments`](schemas/comments.md) | `012` | 8 | Comments on any entity (by entity type and id) |
| 27 | [`notification_recipients`](schemas/notification_recipients.md) | `012` | 31 | Who received a notification, and whether they read or dismissed it |
| 28 | [`notifications`](schemas/notifications.md) | `012` | 30 | In-app notifications about an entity |
