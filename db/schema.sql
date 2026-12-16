--
-- PostgreSQL database dump
--

-- Dumped from database version 14.17 (Homebrew)
-- Dumped by pg_dump version 14.17 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pg_trgm; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;


--
-- Name: EXTENSION pg_trgm; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';


--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: onboarding_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.onboarding_status AS ENUM (
    'template_selection',
    'ceo_confirmation',
    'talent_input',
    'hr_review',
    'ceo_signature',
    'completed',
    'cancelled'
);


--
-- Name: reimbursement_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.reimbursement_status AS ENUM (
    'pending_pre_approval',
    'pre_approved',
    'submitted',
    'approved',
    'pending_ceo',
    'paid',
    'confirmed',
    'rejected'
);


--
-- Name: task_priority; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.task_priority AS ENUM (
    'low',
    'medium',
    'high',
    'urgent',
    'critical'
);


--
-- Name: task_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.task_role AS ENUM (
    'member',
    'manager'
);


--
-- Name: task_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.task_status AS ENUM (
    'not_started',
    'in_queue',
    'in_progress',
    'blocked',
    'request_approval',
    'completed',
    'cancelled'
);


--
-- Name: timesheet_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.timesheet_status AS ENUM (
    'pending_entry',
    'submitted',
    'manager_approved',
    'rejected',
    'paid',
    'confirmed'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: comment_mentions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.comment_mentions (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    comment_id uuid NOT NULL,
    mentioned_username character varying(100) NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL
);


--
-- Name: comments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.comments (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    entity_type character varying(50) NOT NULL,
    entity_id uuid NOT NULL,
    content text NOT NULL,
    author_username character varying(100) NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone,
    is_active boolean DEFAULT true NOT NULL,
    file_urls jsonb DEFAULT '[]'::jsonb NOT NULL
);


--
-- Name: company_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.company_roles (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    username character varying(100) NOT NULL,
    role_title character varying(50) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100),
    CONSTRAINT company_roles_role_title_check CHECK (((role_title)::text = ANY ((ARRAY['ceo'::character varying, 'head_of_hr'::character varying, 'head_of_recruitment'::character varying, 'head_of_it'::character varying, 'head_of_finance'::character varying])::text[])))
);


--
-- Name: contracts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contracts (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    username character varying(100) NOT NULL,
    candidate_title character varying(10),
    candidate_first_name character varying(100),
    candidate_last_name character varying(100),
    address text,
    "position" character varying(200),
    work_location character varying(200),
    employment_type character varying(50),
    start_date date,
    employment_end_date date,
    probation_end_date date,
    contract_pay_type character varying(20) DEFAULT 'monthly'::character varying NOT NULL,
    monthly_salary numeric(12,2),
    hourly_rate numeric(12,2),
    living_allowance numeric(12,2),
    annual_leave_days integer,
    remote_work_days integer,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100),
    CONSTRAINT contracts_contract_pay_type_check CHECK (((contract_pay_type)::text = ANY ((ARRAY['monthly'::character varying, 'hourly'::character varying])::text[]))),
    CONSTRAINT contracts_employment_type_check CHECK (((employment_type IS NULL) OR ((employment_type)::text = ANY ((ARRAY['Full-time'::character varying, 'Part-time'::character varying, 'Contractor'::character varying, 'Intern'::character varying])::text[]))))
);


--
-- Name: customers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customers (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    title character varying(20),
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    "position" character varying(100),
    company_name character varying(255),
    email character varying(255),
    phone character varying(50),
    address text,
    country character varying(100),
    website character varying(255),
    linkedin character varying(255),
    industry character varying(100),
    source character varying(100),
    note text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100)
);


--
-- Name: employee_bank_account; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employee_bank_account (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    username character varying(100) NOT NULL,
    bank_name character varying(100),
    bank_code character varying(10),
    branch_code character varying(10),
    bank_account_number character varying(50),
    bank_beneficiary_name character varying(200),
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100)
);


--
-- Name: employee_personal_particular; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employee_personal_particular (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    username character varying(100) NOT NULL,
    family_name_english character varying(100),
    first_name_english character varying(100),
    full_name_chinese character varying(200),
    hkid character varying(20),
    date_of_birth date,
    gender character varying(20),
    mobile_phone character varying(50),
    personal_email character varying(200),
    residential_address text,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100)
);


--
-- Name: employees; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.employees (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    username character varying(100) NOT NULL,
    work_email character varying(200) NOT NULL,
    preferred_name character varying(100) NOT NULL,
    manager_username character varying(100),
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone,
    is_active boolean DEFAULT true NOT NULL
);


--
-- Name: equipment_management; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.equipment_management (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    category character varying(20) NOT NULL,
    description text NOT NULL,
    serial_number character varying(255),
    purchase_date date,
    warranty_expiry date,
    purchase_price numeric(12,2),
    status character varying(20) DEFAULT 'available'::character varying NOT NULL,
    assigned_username character varying(255),
    assigned_date date,
    license_key text,
    total_seats integer,
    renewal_date date,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100),
    CONSTRAINT equipment_management_purchase_price_check CHECK (((purchase_price IS NULL) OR (purchase_price >= (0)::numeric))),
    CONSTRAINT equipment_management_status_check CHECK (((status)::text = ANY ((ARRAY['available'::character varying, 'assigned'::character varying, 'in_repair'::character varying, 'reserved'::character varying, 'retired'::character varying, 'lost'::character varying])::text[]))),
    CONSTRAINT equipment_management_total_seats_check CHECK (((total_seats IS NULL) OR (total_seats > 0)))
);


--
-- Name: expense_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expense_categories (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    title character varying(255) NOT NULL,
    description text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100)
);


--
-- Name: expenses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expenses (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    title character varying(255) NOT NULL,
    expense_category_id uuid NOT NULL,
    total_value numeric(15,2) NOT NULL,
    note text,
    file_urls jsonb DEFAULT '[]'::jsonb NOT NULL,
    funding_allocation jsonb DEFAULT '[]'::jsonb NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    approved_at timestamp with time zone,
    approved_by character varying(100),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100),
    CONSTRAINT expenses_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'ceo_approval'::character varying, 'finished'::character varying])::text[])))
);


--
-- Name: funding_sources; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.funding_sources (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    source_name character varying(255) NOT NULL,
    funding_type character varying(20) NOT NULL,
    provider character varying(255) NOT NULL,
    reference_no character varying(100),
    description text,
    total_approved numeric(15,2) NOT NULL,
    start_date date NOT NULL,
    end_date date,
    status character varying(20) DEFAULT 'active'::character varying NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100),
    CONSTRAINT chk_funding_sources_period CHECK (((end_date IS NULL) OR (end_date >= start_date))),
    CONSTRAINT funding_sources_funding_type_check CHECK (((funding_type)::text = ANY ((ARRAY['government'::character varying, 'corporate'::character varying, 'internal'::character varying, 'donation'::character varying, 'investment'::character varying])::text[]))),
    CONSTRAINT funding_sources_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'active'::character varying, 'completed'::character varying])::text[]))),
    CONSTRAINT funding_sources_total_approved_check CHECK ((total_approved >= (0)::numeric))
);


--
-- Name: job_application_workflows; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_application_workflows (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    job_application_ids jsonb DEFAULT '[]'::jsonb NOT NULL,
    username character varying(100) NOT NULL,
    status character varying(50) DEFAULT 'submitted'::character varying NOT NULL,
    exercise_github_url character varying(500),
    exercise_report_url character varying(500),
    exercise_score integer,
    exercise_scored_by character varying(100),
    exercise_scored_at timestamp with time zone,
    interview_slots_proposed jsonb,
    interview_slot_final character varying(50),
    interview_url character varying(500),
    interview_score integer,
    interview_scored_by character varying(100),
    interview_scored_at timestamp with time zone,
    interviewers jsonb,
    accepted_job_post_id uuid,
    bookmark boolean DEFAULT false NOT NULL,
    final_decision_by character varying(100),
    final_decision_at timestamp with time zone,
    rejection_reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: job_applications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_applications (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    job_post_id uuid NOT NULL,
    username character varying(100) NOT NULL,
    family_name character varying(255),
    given_name character varying(255),
    email character varying(255) NOT NULL,
    phone character varying(50) NOT NULL,
    linkedin_url character varying(500),
    portfolio_url character varying(500),
    resume_url character varying(500) NOT NULL,
    cover_letter text NOT NULL,
    additional_info text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: job_posts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_posts (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    title character varying(200) NOT NULL,
    department character varying(100) NOT NULL,
    job_type character varying(20) NOT NULL,
    location character varying(200),
    experience_years integer,
    application_deadline date,
    content_by_lang jsonb DEFAULT '{}'::jsonb NOT NULL,
    status character varying(20) DEFAULT 'draft'::character varying NOT NULL,
    published_at timestamp with time zone,
    closed_at timestamp with time zone,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100),
    CONSTRAINT job_posts_experience_years_check CHECK (((experience_years IS NULL) OR (experience_years >= 0))),
    CONSTRAINT job_posts_job_type_check CHECK (((job_type)::text = ANY ((ARRAY['full_time'::character varying, 'part_time'::character varying, 'contractor'::character varying, 'intern'::character varying])::text[]))),
    CONSTRAINT job_posts_status_check CHECK (((status)::text = ANY ((ARRAY['draft'::character varying, 'published'::character varying, 'closed'::character varying])::text[])))
);


--
-- Name: leave_entitlements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.leave_entitlements (
    id bigint NOT NULL,
    employee_username character varying(100) NOT NULL,
    leave_type character varying(20) NOT NULL,
    from_date date NOT NULL,
    end_date date NOT NULL,
    amount numeric(6,2) NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100),
    CONSTRAINT chk_leave_entitlements_period CHECK ((end_date >= from_date))
);


--
-- Name: leave_entitlements_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.leave_entitlements_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: leave_entitlements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.leave_entitlements_id_seq OWNED BY public.leave_entitlements.id;


--
-- Name: leave_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.leave_requests (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    employee_username character varying(100) NOT NULL,
    manager_username character varying(100) NOT NULL,
    leave_type character varying(20) NOT NULL,
    leave_periods jsonb NOT NULL,
    swap_work_periods jsonb,
    swap_pair_id uuid,
    supporting_document_urls jsonb DEFAULT '[]'::jsonb NOT NULL,
    remarks text,
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    reviewed_by character varying(100),
    reviewed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100),
    CONSTRAINT chk_leave_requests_status CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'approved'::character varying, 'rejected'::character varying])::text[])))
);


--
-- Name: notification_recipients; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notification_recipients (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    notification_id uuid NOT NULL,
    username character varying(100) NOT NULL,
    is_read boolean DEFAULT false NOT NULL,
    read_at timestamp with time zone,
    is_dismissed boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL
);


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    notification_type character varying(50) NOT NULL,
    entity_type character varying(50) NOT NULL,
    entity_id uuid NOT NULL,
    title character varying(255) NOT NULL,
    message text,
    extra_data jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_by character varying(100),
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL
);


--
-- Name: onboarding_workflows; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.onboarding_workflows (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    talent_email character varying(255) NOT NULL,
    talent_username character varying(255) NOT NULL,
    hr_username character varying(255) NOT NULL,
    ceo_username character varying(255) NOT NULL,
    status public.onboarding_status DEFAULT 'template_selection'::public.onboarding_status NOT NULL,
    talent_submitted_at timestamp with time zone,
    sent_to_ceo_at timestamp with time zone,
    cancel_reason text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: payslip_workflow; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payslip_workflow (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    employee_username character varying(100) NOT NULL,
    template_id uuid NOT NULL,
    payroll_month character varying(7) NOT NULL,
    status character varying(20) DEFAULT 'pending_payment'::character varying NOT NULL,
    field_values jsonb DEFAULT '{}'::jsonb NOT NULL,
    linked_expense_id uuid,
    signature_base64 text,
    signed_at timestamp with time zone,
    onedrive_url_employee text,
    onedrive_url_admin text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100),
    timesheet_workflow_id uuid,
    CONSTRAINT payslip_workflow_payroll_month_check CHECK (((payroll_month)::text ~ '^[0-9]{4}-(0[1-9]|1[0-2])$'::text)),
    CONSTRAINT payslip_workflow_status_check CHECK (((status)::text = ANY ((ARRAY['pending_payment'::character varying, 'ceo_approval'::character varying, 'employee_signature'::character varying, 'completed'::character varying])::text[])))
);


--
-- Name: reimbursement_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reimbursement_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    employee_username character varying(100) NOT NULL,
    manager_username character varying(100) NOT NULL,
    approver_username character varying(100),
    ceo_username character varying(100),
    title character varying(80) NOT NULL,
    reason text NOT NULL,
    estimated_amount numeric(12,2) NOT NULL,
    total_value numeric(12,2),
    expense_category_id uuid,
    status public.reimbursement_status DEFAULT 'pending_pre_approval'::public.reimbursement_status NOT NULL,
    file_urls jsonb DEFAULT '[]'::jsonb NOT NULL,
    employee_note text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    funding_allocation jsonb DEFAULT '[]'::jsonb NOT NULL,
    linked_expense_id uuid,
    CONSTRAINT reimbursement_requests_amount_chk CHECK ((estimated_amount > (0)::numeric))
);


--
-- Name: task_projects; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.task_projects (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    title character varying(255) NOT NULL,
    description text,
    color character varying(20) DEFAULT 'indigo'::character varying NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_at timestamp with time zone,
    updated_by character varying(100),
    CONSTRAINT task_projects_color_check CHECK (((color)::text = ANY ((ARRAY['indigo'::character varying, 'purple'::character varying, 'pink'::character varying, 'red'::character varying, 'orange'::character varying, 'yellow'::character varying, 'green'::character varying, 'teal'::character varying, 'sky_blue'::character varying, 'gray'::character varying])::text[])))
);


--
-- Name: task_team_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.task_team_members (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    task_id uuid NOT NULL,
    task_member_username character varying(100) NOT NULL,
    task_role public.task_role DEFAULT 'member'::public.task_role NOT NULL,
    added_at timestamp with time zone DEFAULT now() NOT NULL,
    added_by character varying(100) NOT NULL
);


--
-- Name: tasks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tasks (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    title character varying(500) NOT NULL,
    slug character varying(600) NOT NULL,
    description text,
    priority public.task_priority DEFAULT 'medium'::public.task_priority NOT NULL,
    status public.task_status DEFAULT 'not_started'::public.task_status NOT NULL,
    active_bot_comment boolean DEFAULT false NOT NULL,
    project_id uuid,
    start_date date DEFAULT CURRENT_DATE NOT NULL,
    end_date date,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    modified_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_by character varying(100) NOT NULL,
    CONSTRAINT chk_task_date_range CHECK (((end_date IS NULL) OR (end_date >= start_date)))
);


--
-- Name: templates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.templates (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    title character varying(200) NOT NULL,
    description text,
    category character varying(50) NOT NULL,
    fields jsonb DEFAULT '[]'::jsonb NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    updated_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    pdf_url character varying(500),
    CONSTRAINT templates_category_check CHECK (((category)::text = ANY ((ARRAY['onboarding'::character varying, 'contract'::character varying, 'finance'::character varying])::text[])))
);


--
-- Name: timesheet_workflows; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.timesheet_workflows (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    employee_username character varying(100) NOT NULL,
    created_by_username character varying(100) NOT NULL,
    period_start_date date NOT NULL,
    period_end_date date NOT NULL,
    period_month character varying(7) NOT NULL,
    submission_deadline date,
    hourly_rate numeric(12,2) NOT NULL,
    status public.timesheet_status DEFAULT 'pending_entry'::public.timesheet_status NOT NULL,
    entries jsonb DEFAULT '[]'::jsonb NOT NULL,
    weekly_summaries jsonb DEFAULT '[]'::jsonb NOT NULL,
    total_hours numeric(8,2) DEFAULT 0 NOT NULL,
    approved_by_username character varying(100),
    approved_at timestamp with time zone,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT timesheet_workflows_hourly_rate_chk CHECK ((hourly_rate > (0)::numeric)),
    CONSTRAINT timesheet_workflows_period_chk CHECK ((period_end_date >= period_start_date))
);


--
-- Name: user_whitelist; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_whitelist (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    erp_endpoint character varying(50) NOT NULL,
    username character varying(100) NOT NULL,
    created_at timestamp with time zone DEFAULT (now() AT TIME ZONE 'utc'::text) NOT NULL,
    created_by character varying(100) NOT NULL,
    updated_by character varying(100),
    updated_at timestamp with time zone,
    is_active boolean DEFAULT true NOT NULL
);


--
-- Name: leave_entitlements id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leave_entitlements ALTER COLUMN id SET DEFAULT nextval('public.leave_entitlements_id_seq'::regclass);


--
-- Name: comment_mentions comment_mentions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comment_mentions
    ADD CONSTRAINT comment_mentions_pkey PRIMARY KEY (id);


--
-- Name: comments comments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comments
    ADD CONSTRAINT comments_pkey PRIMARY KEY (id);


--
-- Name: company_roles company_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_roles
    ADD CONSTRAINT company_roles_pkey PRIMARY KEY (id);


--
-- Name: contracts contracts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contracts
    ADD CONSTRAINT contracts_pkey PRIMARY KEY (id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: employee_bank_account employee_bank_account_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_bank_account
    ADD CONSTRAINT employee_bank_account_pkey PRIMARY KEY (id);


--
-- Name: employee_bank_account employee_bank_account_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_bank_account
    ADD CONSTRAINT employee_bank_account_username_key UNIQUE (username);


--
-- Name: employee_personal_particular employee_personal_particular_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_personal_particular
    ADD CONSTRAINT employee_personal_particular_pkey PRIMARY KEY (id);


--
-- Name: employee_personal_particular employee_personal_particular_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_personal_particular
    ADD CONSTRAINT employee_personal_particular_username_key UNIQUE (username);


--
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (id);


--
-- Name: employees employees_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_username_key UNIQUE (username);


--
-- Name: employees employees_work_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_work_email_key UNIQUE (work_email);


--
-- Name: equipment_management equipment_management_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.equipment_management
    ADD CONSTRAINT equipment_management_pkey PRIMARY KEY (id);


--
-- Name: expense_categories expense_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expense_categories
    ADD CONSTRAINT expense_categories_pkey PRIMARY KEY (id);


--
-- Name: expense_categories expense_categories_title_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expense_categories
    ADD CONSTRAINT expense_categories_title_key UNIQUE (title);


--
-- Name: expenses expenses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_pkey PRIMARY KEY (id);


--
-- Name: funding_sources funding_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.funding_sources
    ADD CONSTRAINT funding_sources_pkey PRIMARY KEY (id);


--
-- Name: funding_sources funding_sources_source_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.funding_sources
    ADD CONSTRAINT funding_sources_source_name_key UNIQUE (source_name);


--
-- Name: job_application_workflows job_application_workflows_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_application_workflows
    ADD CONSTRAINT job_application_workflows_pkey PRIMARY KEY (id);


--
-- Name: job_applications job_applications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_applications
    ADD CONSTRAINT job_applications_pkey PRIMARY KEY (id);


--
-- Name: job_posts job_posts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_posts
    ADD CONSTRAINT job_posts_pkey PRIMARY KEY (id);


--
-- Name: leave_entitlements leave_entitlements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leave_entitlements
    ADD CONSTRAINT leave_entitlements_pkey PRIMARY KEY (id);


--
-- Name: leave_requests leave_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leave_requests
    ADD CONSTRAINT leave_requests_pkey PRIMARY KEY (id);


--
-- Name: notification_recipients notification_recipients_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_recipients
    ADD CONSTRAINT notification_recipients_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: onboarding_workflows onboarding_workflows_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.onboarding_workflows
    ADD CONSTRAINT onboarding_workflows_pkey PRIMARY KEY (id);


--
-- Name: payslip_workflow payslip_workflow_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payslip_workflow
    ADD CONSTRAINT payslip_workflow_pkey PRIMARY KEY (id);


--
-- Name: reimbursement_requests reimbursement_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reimbursement_requests
    ADD CONSTRAINT reimbursement_requests_pkey PRIMARY KEY (id);


--
-- Name: task_projects task_projects_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_projects
    ADD CONSTRAINT task_projects_pkey PRIMARY KEY (id);


--
-- Name: task_team_members task_team_members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_team_members
    ADD CONSTRAINT task_team_members_pkey PRIMARY KEY (id);


--
-- Name: tasks tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT tasks_pkey PRIMARY KEY (id);


--
-- Name: tasks tasks_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT tasks_slug_key UNIQUE (slug);


--
-- Name: templates templates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.templates
    ADD CONSTRAINT templates_pkey PRIMARY KEY (id);


--
-- Name: timesheet_workflows timesheet_workflows_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.timesheet_workflows
    ADD CONSTRAINT timesheet_workflows_pkey PRIMARY KEY (id);


--
-- Name: comment_mentions uq_comment_mention; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comment_mentions
    ADD CONSTRAINT uq_comment_mention UNIQUE (comment_id, mentioned_username);


--
-- Name: notification_recipients uq_notification_recipient; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_recipients
    ADD CONSTRAINT uq_notification_recipient UNIQUE (notification_id, username);


--
-- Name: user_whitelist user_whitelist_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_whitelist
    ADD CONSTRAINT user_whitelist_pkey PRIMARY KEY (id);


--
-- Name: idx_expense_categories_is_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_expense_categories_is_active ON public.expense_categories USING btree (is_active) WHERE (is_active = true);


--
-- Name: idx_expenses_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_expenses_category ON public.expenses USING btree (expense_category_id);


--
-- Name: idx_expenses_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_expenses_created_at ON public.expenses USING btree (created_at DESC);


--
-- Name: idx_expenses_created_by_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_expenses_created_by_status ON public.expenses USING btree (created_by, status) WHERE (is_active = true);


--
-- Name: idx_expenses_status_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_expenses_status_active ON public.expenses USING btree (status) WHERE (is_active = true);


--
-- Name: idx_onboarding_workflows_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_onboarding_workflows_created_at ON public.onboarding_workflows USING btree (created_at);


--
-- Name: idx_onboarding_workflows_hr_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_onboarding_workflows_hr_username ON public.onboarding_workflows USING btree (hr_username);


--
-- Name: idx_onboarding_workflows_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_onboarding_workflows_status ON public.onboarding_workflows USING btree (status, is_active);


--
-- Name: idx_onboarding_workflows_talent_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_onboarding_workflows_talent_email ON public.onboarding_workflows USING btree (talent_email);


--
-- Name: idx_onboarding_workflows_talent_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_onboarding_workflows_talent_username ON public.onboarding_workflows USING btree (talent_username);


--
-- Name: idx_payslip_workflow_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payslip_workflow_created_at ON public.payslip_workflow USING btree (created_at DESC);


--
-- Name: idx_payslip_workflow_created_by_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payslip_workflow_created_by_status ON public.payslip_workflow USING btree (created_by, status) WHERE (is_active = true);


--
-- Name: idx_payslip_workflow_employee_month_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payslip_workflow_employee_month_desc ON public.payslip_workflow USING btree (employee_username, payroll_month DESC);


--
-- Name: idx_payslip_workflow_linked_expense; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payslip_workflow_linked_expense ON public.payslip_workflow USING btree (linked_expense_id);


--
-- Name: idx_payslip_workflow_status_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payslip_workflow_status_active ON public.payslip_workflow USING btree (status) WHERE (is_active = true);


--
-- Name: idx_payslip_workflow_timesheet_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payslip_workflow_timesheet_id ON public.payslip_workflow USING btree (timesheet_workflow_id) WHERE (timesheet_workflow_id IS NOT NULL);


--
-- Name: idx_reimbursement_requests_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reimbursement_requests_category ON public.reimbursement_requests USING btree (expense_category_id);


--
-- Name: idx_reimbursement_requests_employee; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reimbursement_requests_employee ON public.reimbursement_requests USING btree (employee_username, is_active);


--
-- Name: idx_reimbursement_requests_linked_expense; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reimbursement_requests_linked_expense ON public.reimbursement_requests USING btree (linked_expense_id) WHERE (linked_expense_id IS NOT NULL);


--
-- Name: idx_reimbursement_requests_manager_pending; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reimbursement_requests_manager_pending ON public.reimbursement_requests USING btree (manager_username, status, is_active) WHERE ((status = 'pending_pre_approval'::public.reimbursement_status) AND is_active);


--
-- Name: idx_reimbursement_requests_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reimbursement_requests_status ON public.reimbursement_requests USING btree (status, is_active);


--
-- Name: idx_task_projects_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_task_projects_created_at ON public.task_projects USING btree (created_at DESC);


--
-- Name: idx_task_projects_is_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_task_projects_is_active ON public.task_projects USING btree (is_active) WHERE (is_active = true);


--
-- Name: idx_task_team_members_member; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_task_team_members_member ON public.task_team_members USING btree (task_member_username);


--
-- Name: idx_task_team_members_task_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_task_team_members_task_id ON public.task_team_members USING btree (task_id);


--
-- Name: idx_tasks_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasks_created_at ON public.tasks USING btree (created_at);


--
-- Name: idx_tasks_date_range; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasks_date_range ON public.tasks USING btree (start_date, end_date);


--
-- Name: idx_tasks_end_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasks_end_date ON public.tasks USING btree (end_date);


--
-- Name: idx_tasks_modified_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasks_modified_at ON public.tasks USING btree (modified_at);


--
-- Name: idx_tasks_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasks_project_id ON public.tasks USING btree (project_id);


--
-- Name: idx_tasks_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasks_slug ON public.tasks USING btree (slug);


--
-- Name: idx_tasks_start_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasks_start_date ON public.tasks USING btree (start_date);


--
-- Name: idx_tasks_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasks_status ON public.tasks USING btree (status);


--
-- Name: idx_templates_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_templates_category ON public.templates USING btree (category);


--
-- Name: idx_templates_is_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_templates_is_active ON public.templates USING btree (is_active) WHERE (is_active = true);


--
-- Name: idx_timesheet_workflows_employee_start_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_timesheet_workflows_employee_start_active ON public.timesheet_workflows USING btree (employee_username, period_start_date) WHERE (is_active = true);


--
-- Name: idx_timesheet_workflows_employee_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_timesheet_workflows_employee_status ON public.timesheet_workflows USING btree (employee_username, status) WHERE (is_active = true);


--
-- Name: idx_timesheet_workflows_period_month; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_timesheet_workflows_period_month ON public.timesheet_workflows USING btree (period_month) WHERE (is_active = true);


--
-- Name: idx_timesheet_workflows_status_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_timesheet_workflows_status_created ON public.timesheet_workflows USING btree (status, created_at DESC) WHERE (is_active = true);


--
-- Name: ix_bank_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_bank_username ON public.employee_bank_account USING btree (username);


--
-- Name: ix_comment_mentions_comment_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_comment_mentions_comment_id ON public.comment_mentions USING btree (comment_id);


--
-- Name: ix_comment_mentions_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_comment_mentions_username ON public.comment_mentions USING btree (mentioned_username);


--
-- Name: ix_comments_author; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_comments_author ON public.comments USING btree (author_username);


--
-- Name: ix_comments_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_comments_created_at ON public.comments USING btree (created_at);


--
-- Name: ix_comments_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_comments_entity ON public.comments USING btree (entity_type, entity_id, is_active, created_at);


--
-- Name: ix_comments_is_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_comments_is_active ON public.comments USING btree (is_active);


--
-- Name: ix_company_roles_role_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_company_roles_role_active ON public.company_roles USING btree (role_title, is_active);


--
-- Name: ix_company_roles_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_company_roles_username ON public.company_roles USING btree (username);


--
-- Name: ix_contracts_active_start_date_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_contracts_active_start_date_desc ON public.contracts USING btree (is_active, start_date DESC);


--
-- Name: ix_contracts_username_start_date_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_contracts_username_start_date_desc ON public.contracts USING btree (username, start_date DESC);


--
-- Name: ix_customers_company_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_customers_company_active ON public.customers USING btree (company_name) WHERE is_active;


--
-- Name: ix_customers_created_at_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_customers_created_at_active ON public.customers USING btree (created_at DESC) WHERE is_active;


--
-- Name: ix_customers_industry_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_customers_industry_active ON public.customers USING btree (industry) WHERE is_active;


--
-- Name: ix_customers_name_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_customers_name_active ON public.customers USING btree (first_name, last_name) WHERE is_active;


--
-- Name: ix_customers_source_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_customers_source_active ON public.customers USING btree (source) WHERE is_active;


--
-- Name: ix_employees_is_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employees_is_active ON public.employees USING btree (is_active);


--
-- Name: ix_employees_manager_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employees_manager_username ON public.employees USING btree (manager_username);


--
-- Name: ix_employees_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employees_username ON public.employees USING btree (username);


--
-- Name: ix_employees_work_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_employees_work_email ON public.employees USING btree (work_email);


--
-- Name: ix_equipment_management_assigned_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_equipment_management_assigned_username ON public.equipment_management USING btree (assigned_username);


--
-- Name: ix_equipment_management_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_equipment_management_category ON public.equipment_management USING btree (category);


--
-- Name: ix_equipment_management_renewal_due; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_equipment_management_renewal_due ON public.equipment_management USING btree (renewal_date) WHERE (((category)::text = 'software'::text) AND (renewal_date IS NOT NULL));


--
-- Name: ix_equipment_management_status_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_equipment_management_status_category ON public.equipment_management USING btree (status, category);


--
-- Name: ix_funding_sources_funding_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_funding_sources_funding_type ON public.funding_sources USING btree (funding_type);


--
-- Name: ix_funding_sources_status_is_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_funding_sources_status_is_active ON public.funding_sources USING btree (status, is_active);


--
-- Name: ix_job_application_workflows_accepted_job_post_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_job_application_workflows_accepted_job_post_id ON public.job_application_workflows USING btree (accepted_job_post_id) WHERE (accepted_job_post_id IS NOT NULL);


--
-- Name: ix_job_application_workflows_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_job_application_workflows_status ON public.job_application_workflows USING btree (status);


--
-- Name: ix_job_application_workflows_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_job_application_workflows_username ON public.job_application_workflows USING btree (username);


--
-- Name: ix_job_applications_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_job_applications_email ON public.job_applications USING btree (email);


--
-- Name: ix_job_applications_job_post_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_job_applications_job_post_id ON public.job_applications USING btree (job_post_id);


--
-- Name: ix_job_applications_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_job_applications_username ON public.job_applications USING btree (username);


--
-- Name: ix_job_posts_department; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_job_posts_department ON public.job_posts USING btree (department);


--
-- Name: ix_job_posts_job_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_job_posts_job_type ON public.job_posts USING btree (job_type);


--
-- Name: ix_job_posts_status_is_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_job_posts_status_is_active ON public.job_posts USING btree (status, is_active);


--
-- Name: ix_leave_entitlements_employee_type_window; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_leave_entitlements_employee_type_window ON public.leave_entitlements USING btree (employee_username, leave_type, from_date, end_date);


--
-- Name: ix_leave_requests_employee_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_leave_requests_employee_status ON public.leave_requests USING btree (employee_username, status);


--
-- Name: ix_leave_requests_manager_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_leave_requests_manager_status ON public.leave_requests USING btree (manager_username, status);


--
-- Name: ix_leave_requests_status_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_leave_requests_status_created_at ON public.leave_requests USING btree (status, created_at DESC);


--
-- Name: ix_leave_requests_swap_pair; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_leave_requests_swap_pair ON public.leave_requests USING btree (swap_pair_id) WHERE (swap_pair_id IS NOT NULL);


--
-- Name: ix_notification_recipients_notification_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notification_recipients_notification_id ON public.notification_recipients USING btree (notification_id);


--
-- Name: ix_notification_recipients_unread; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notification_recipients_unread ON public.notification_recipients USING btree (username, is_read, is_dismissed);


--
-- Name: ix_notification_recipients_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notification_recipients_username ON public.notification_recipients USING btree (username);


--
-- Name: ix_notifications_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notifications_created_at ON public.notifications USING btree (created_at);


--
-- Name: ix_notifications_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notifications_entity ON public.notifications USING btree (entity_type, entity_id);


--
-- Name: ix_notifications_notification_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notifications_notification_type ON public.notifications USING btree (notification_type);


--
-- Name: ix_pp_family_first; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pp_family_first ON public.employee_personal_particular USING btree (family_name_english, first_name_english);


--
-- Name: ix_pp_full_name_chinese; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pp_full_name_chinese ON public.employee_personal_particular USING btree (full_name_chinese);


--
-- Name: ix_pp_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pp_username ON public.employee_personal_particular USING btree (username);


--
-- Name: ix_user_whitelist_erp_endpoint; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_user_whitelist_erp_endpoint ON public.user_whitelist USING btree (erp_endpoint);


--
-- Name: ix_user_whitelist_is_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_user_whitelist_is_active ON public.user_whitelist USING btree (is_active);


--
-- Name: ix_user_whitelist_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_user_whitelist_username ON public.user_whitelist USING btree (username);


--
-- Name: uq_company_roles_active_role; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_company_roles_active_role ON public.company_roles USING btree (role_title) WHERE (is_active = true);


--
-- Name: uq_company_roles_username_role_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_company_roles_username_role_active ON public.company_roles USING btree (username, role_title) WHERE (is_active = true);


--
-- Name: uq_contracts_active_username; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_contracts_active_username ON public.contracts USING btree (username) WHERE (is_active = true);


--
-- Name: uq_payslip_workflow_active_month; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_payslip_workflow_active_month ON public.payslip_workflow USING btree (employee_username, payroll_month) WHERE (is_active = true);


--
-- Name: uq_templates_title_category_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_templates_title_category_active ON public.templates USING btree (title, category) WHERE (is_active = true);


--
-- Name: comment_mentions comment_mentions_comment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comment_mentions
    ADD CONSTRAINT comment_mentions_comment_id_fkey FOREIGN KEY (comment_id) REFERENCES public.comments(id) ON DELETE CASCADE;


--
-- Name: company_roles company_roles_username_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_roles
    ADD CONSTRAINT company_roles_username_fkey FOREIGN KEY (username) REFERENCES public.employees(username) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: expenses expenses_expense_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_expense_category_id_fkey FOREIGN KEY (expense_category_id) REFERENCES public.expense_categories(id) ON DELETE RESTRICT;


--
-- Name: employee_bank_account fk_bank_username; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_bank_account
    ADD CONSTRAINT fk_bank_username FOREIGN KEY (username) REFERENCES public.employees(username) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: contracts fk_contract_username; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contracts
    ADD CONSTRAINT fk_contract_username FOREIGN KEY (username) REFERENCES public.employees(username) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employees fk_employees_manager_username; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT fk_employees_manager_username FOREIGN KEY (manager_username) REFERENCES public.employees(username) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: leave_entitlements fk_leave_entitlements_employee_username; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leave_entitlements
    ADD CONSTRAINT fk_leave_entitlements_employee_username FOREIGN KEY (employee_username) REFERENCES public.employees(username) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: leave_requests fk_leave_requests_employee_username; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leave_requests
    ADD CONSTRAINT fk_leave_requests_employee_username FOREIGN KEY (employee_username) REFERENCES public.employees(username) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: leave_requests fk_leave_requests_manager_username; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leave_requests
    ADD CONSTRAINT fk_leave_requests_manager_username FOREIGN KEY (manager_username) REFERENCES public.employees(username) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_personal_particular fk_pp_username; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.employee_personal_particular
    ADD CONSTRAINT fk_pp_username FOREIGN KEY (username) REFERENCES public.employees(username) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: job_application_workflows job_application_workflows_accepted_job_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_application_workflows
    ADD CONSTRAINT job_application_workflows_accepted_job_post_id_fkey FOREIGN KEY (accepted_job_post_id) REFERENCES public.job_posts(id) ON DELETE SET NULL;


--
-- Name: job_applications job_applications_job_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_applications
    ADD CONSTRAINT job_applications_job_post_id_fkey FOREIGN KEY (job_post_id) REFERENCES public.job_posts(id) ON DELETE RESTRICT;


--
-- Name: notification_recipients notification_recipients_notification_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_recipients
    ADD CONSTRAINT notification_recipients_notification_id_fkey FOREIGN KEY (notification_id) REFERENCES public.notifications(id) ON DELETE CASCADE;


--
-- Name: payslip_workflow payslip_workflow_employee_username_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payslip_workflow
    ADD CONSTRAINT payslip_workflow_employee_username_fkey FOREIGN KEY (employee_username) REFERENCES public.employees(username) ON DELETE RESTRICT;


--
-- Name: payslip_workflow payslip_workflow_linked_expense_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payslip_workflow
    ADD CONSTRAINT payslip_workflow_linked_expense_id_fkey FOREIGN KEY (linked_expense_id) REFERENCES public.expenses(id) ON DELETE SET NULL;


--
-- Name: payslip_workflow payslip_workflow_template_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payslip_workflow
    ADD CONSTRAINT payslip_workflow_template_id_fkey FOREIGN KEY (template_id) REFERENCES public.templates(id) ON DELETE RESTRICT;


--
-- Name: payslip_workflow payslip_workflow_timesheet_workflow_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payslip_workflow
    ADD CONSTRAINT payslip_workflow_timesheet_workflow_id_fkey FOREIGN KEY (timesheet_workflow_id) REFERENCES public.timesheet_workflows(id) ON DELETE SET NULL;


--
-- Name: reimbursement_requests reimbursement_requests_expense_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reimbursement_requests
    ADD CONSTRAINT reimbursement_requests_expense_category_id_fkey FOREIGN KEY (expense_category_id) REFERENCES public.expense_categories(id) ON DELETE RESTRICT;


--
-- Name: reimbursement_requests reimbursement_requests_linked_expense_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reimbursement_requests
    ADD CONSTRAINT reimbursement_requests_linked_expense_id_fkey FOREIGN KEY (linked_expense_id) REFERENCES public.expenses(id) ON DELETE SET NULL;


--
-- Name: task_team_members task_team_members_task_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_team_members
    ADD CONSTRAINT task_team_members_task_id_fkey FOREIGN KEY (task_id) REFERENCES public.tasks(id) ON DELETE CASCADE;


--
-- Name: tasks tasks_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT tasks_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.task_projects(id);


--
-- PostgreSQL database dump complete
--

