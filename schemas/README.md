# Table schemas

Column definitions, constraints, foreign keys and indexes for the 28 tables
carried by the research dataset, generated from the live
`api_gateway_erp_v2_research` database by [`generate.py`](generate.py).

Row counts are the research dataset's, not a schema property.

---

## [`001_personas.sql`](../sql/001_personas.sql)

| Table | Rows |
|---|---:|
| [`company_roles`](company_roles.md) | 5 |
| [`employees`](employees.md) | 8 |
| [`user_whitelist`](user_whitelist.md) | 45 |

## [`002_reference_data.sql`](../sql/002_reference_data.sql)

| Table | Rows |
|---|---:|
| [`expense_categories`](expense_categories.md) | 6 |
| [`funding_sources`](funding_sources.md) | 5 |
| [`task_projects`](task_projects.md) | 5 |
| [`templates`](templates.md) | 4 |

## [`003_employee_satellites.sql`](../sql/003_employee_satellites.sql)

| Table | Rows |
|---|---:|
| [`contracts`](contracts.md) | 10 |
| [`employee_bank_account`](employee_bank_account.md) | 8 |
| [`employee_personal_particular`](employee_personal_particular.md) | 8 |
| [`leave_entitlements`](leave_entitlements.md) | 17 |

## [`004_tasks.sql`](../sql/004_tasks.sql)

| Table | Rows |
|---|---:|
| [`task_team_members`](task_team_members.md) | 29 |
| [`tasks`](tasks.md) | 16 |

## [`005_leave.sql`](../sql/005_leave.sql)

| Table | Rows |
|---|---:|
| [`leave_requests`](leave_requests.md) | 9 |

## [`006_finance_workflows.sql`](../sql/006_finance_workflows.sql)

| Table | Rows |
|---|---:|
| [`expenses`](expenses.md) | 6 |
| [`payslip_workflow`](payslip_workflow.md) | 6 |
| [`reimbursement_requests`](reimbursement_requests.md) | 8 |
| [`timesheet_workflows`](timesheet_workflows.md) | 6 |

## [`007_recruitment.sql`](../sql/007_recruitment.sql)

| Table | Rows |
|---|---:|
| [`job_application_workflows`](job_application_workflows.md) | 10 |
| [`job_applications`](job_applications.md) | 10 |
| [`job_posts`](job_posts.md) | 6 |

## [`008_onboarding.sql`](../sql/008_onboarding.sql)

| Table | Rows |
|---|---:|
| [`onboarding_workflows`](onboarding_workflows.md) | 7 |

## [`009_customers_and_equipment.sql`](../sql/009_customers_and_equipment.sql)

| Table | Rows |
|---|---:|
| [`customers`](customers.md) | 8 |
| [`equipment_management`](equipment_management.md) | 10 |

## [`012_comments_notifications.sql`](../sql/012_comments_notifications.sql)

| Table | Rows |
|---|---:|
| [`comment_mentions`](comment_mentions.md) | 4 |
| [`comments`](comments.md) | 8 |
| [`notification_recipients`](notification_recipients.md) | 31 |
| [`notifications`](notifications.md) | 30 |
