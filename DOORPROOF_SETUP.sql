-- ============================================================================
-- DoorProof AI — Complete Production Supabase Setup SQL (Idempotent & Safe)
-- Generated directly from audited application source code (api/*.js & src/*)
--
-- SAFETY GUARANTEES:
--   • Uses CREATE TABLE IF NOT EXISTS / CREATE INDEX IF NOT EXISTS
--   • NEVER drops tables, NEVER deletes existing users or production rows
--   • Uses non-recursive SECURITY DEFINER helper functions for RLS
--   • Safely re-creates policies & triggers without duplicate errors
--   • Creates all private Storage buckets with ON CONFLICT DO NOTHING
--
-- HOW TO RUN:
--   Open Supabase Dashboard → SQL Editor → New Query → Paste this entire file → Run.
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- SECTION 1: CORE MULTI-TENANT TABLES (Dependency Order)
-- ============================================================================

-- 1. Organizations
CREATE TABLE IF NOT EXISTS public.organizations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  phone text,
  email text,
  address text,
  website text,
  logo_url text,
  primary_color text DEFAULT '#1d4ed8',
  license_number text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- 2. User Profiles (1:1 with auth.users.id)
CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text NOT NULL,
  full_name text NOT NULL,
  phone text,
  job_title text,
  avatar_url text,
  active_organization_id uuid REFERENCES public.organizations(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 3. Clients (Commercial property owners / healthcare systems)
CREATE TABLE IF NOT EXISTS public.clients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  name text NOT NULL,
  company_code text,
  contact_name text,
  contact_email text,
  contact_phone text,
  billing_address text,
  service_tier text DEFAULT 'Annual Inspection',
  notes text,
  archived boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- 4. Organization Memberships & Roles (owner | admin | inspector | technician | client)
CREATE TABLE IF NOT EXISTS public.organization_members (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  user_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  email text NOT NULL,
  full_name text,
  role text NOT NULL CHECK (role IN ('owner', 'admin', 'inspector', 'technician', 'client')),
  client_id uuid REFERENCES public.clients(id) ON DELETE SET NULL,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'invited', 'inactive')),
  notification_preferences jsonb DEFAULT '{}'::jsonb,
  invited_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 5. Subscriptions & Usage Quotas
CREATE TABLE IF NOT EXISTS public.subscriptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  plan_tier text NOT NULL DEFAULT 'Professional' CHECK (plan_tier IN ('Starter', 'Professional', 'Business')),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'trialing', 'past_due', 'canceled')),
  max_doors integer DEFAULT 500,
  max_users integer DEFAULT 15,
  max_storage_mb integer DEFAULT 5000,
  stripe_customer_id text,
  stripe_subscription_id text,
  current_period_end timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 6. Buildings
CREATE TABLE IF NOT EXISTS public.buildings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  client_id uuid NOT NULL REFERENCES public.clients(id) ON DELETE CASCADE,
  name text NOT NULL,
  building_code text,
  address text NOT NULL,
  city text,
  state text,
  zip text,
  building_type text,
  total_floors integer DEFAULT 1,
  contact_name text,
  contact_phone text,
  contact_email text,
  notes text,
  archived boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 7. Floors or Areas
CREATE TABLE IF NOT EXISTS public.floors_or_areas (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  building_id uuid NOT NULL REFERENCES public.buildings(id) ON DELETE CASCADE,
  name text NOT NULL,
  floor_number text,
  area_type text,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 8. Fire Doors Registry
CREATE TABLE IF NOT EXISTS public.fire_doors (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  client_id uuid NOT NULL REFERENCES public.clients(id) ON DELETE CASCADE,
  building_id uuid NOT NULL REFERENCES public.buildings(id) ON DELETE CASCADE,
  floor_area_id uuid REFERENCES public.floors_or_areas(id) ON DELETE SET NULL,
  door_code text NOT NULL,
  floor text,
  room_location text NOT NULL,
  door_reference text,
  manufacturer text,
  door_type text,
  fire_rating text,
  frame_material text,
  installation_date text,
  last_inspection_date timestamptz,
  next_inspection_due text,
  status text NOT NULL DEFAULT 'Needs Inspection'
    CHECK (status IN ('Pass', 'Deficient', 'In Remediation', 'Needs Inspection')),
  qr_token text NOT NULL,
  notes text,
  archived boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 9. Inspection Templates (Configurable & Versionable)
CREATE TABLE IF NOT EXISTS public.inspection_templates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  name text NOT NULL,
  description text,
  is_default boolean NOT NULL DEFAULT false,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 10. Inspection Template Items
CREATE TABLE IF NOT EXISTS public.inspection_template_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  template_id uuid NOT NULL REFERENCES public.inspection_templates(id) ON DELETE CASCADE,
  category text NOT NULL,
  label text NOT NULL,
  guidance_note text,
  sort_order integer DEFAULT 0,
  required boolean NOT NULL DEFAULT true
);

-- 11. Inspections
CREATE TABLE IF NOT EXISTS public.inspections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  client_id uuid NOT NULL REFERENCES public.clients(id) ON DELETE CASCADE,
  building_id uuid NOT NULL REFERENCES public.buildings(id) ON DELETE CASCADE,
  template_id uuid REFERENCES public.inspection_templates(id) ON DELETE SET NULL,
  inspection_code text NOT NULL,
  title text NOT NULL,
  inspector_id uuid,
  inspector_name text,
  scheduled_date text,
  completed_at timestamptz,
  status text NOT NULL DEFAULT 'Draft'
    CHECK (status IN ('Draft', 'In Progress', 'Submitted', 'Completed')),
  door_ids jsonb NOT NULL DEFAULT '[]'::jsonb,
  summary_notes text,
  reviewer_disclaimer_accepted boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- 12. Inspection Results / Checklist Items
CREATE TABLE IF NOT EXISTS public.inspection_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  inspection_id uuid NOT NULL REFERENCES public.inspections(id) ON DELETE CASCADE,
  fire_door_id uuid NOT NULL REFERENCES public.fire_doors(id) ON DELETE CASCADE,
  template_item_id uuid REFERENCES public.inspection_template_items(id) ON DELETE SET NULL,
  category text NOT NULL,
  item_label text NOT NULL,
  result text NOT NULL DEFAULT 'Pending'
    CHECK (result IN ('Pending', 'Pass', 'Fail', 'N/A')),
  observation text,
  severity_suggested text,
  deficiency_created boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- 13. Deficiencies
CREATE TABLE IF NOT EXISTS public.deficiencies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  client_id uuid NOT NULL REFERENCES public.clients(id) ON DELETE CASCADE,
  building_id uuid NOT NULL REFERENCES public.buildings(id) ON DELETE CASCADE,
  fire_door_id uuid NOT NULL REFERENCES public.fire_doors(id) ON DELETE CASCADE,
  inspection_id uuid REFERENCES public.inspections(id) ON DELETE SET NULL,
  inspection_item_id uuid REFERENCES public.inspection_items(id) ON DELETE SET NULL,
  deficiency_code text NOT NULL,
  category text NOT NULL,
  title text NOT NULL,
  description text NOT NULL,
  severity text NOT NULL DEFAULT 'Medium'
    CHECK (severity IN ('Critical', 'High', 'Medium', 'Low')),
  priority text NOT NULL DEFAULT 'P2'
    CHECK (priority IN ('P1', 'P2', 'P3', 'P4')),
  status text NOT NULL DEFAULT 'Open'
    CHECK (status IN ('Open', 'Assigned', 'In Progress', 'Awaiting Parts', 'Ready for Verification', 'Verified', 'Closed')),
  assigned_technician_id uuid,
  assigned_technician_name text,
  due_date text,
  resolution_notes text,
  status_history jsonb NOT NULL DEFAULT '[]'::jsonb,
  verified_by text,
  verified_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- 14. Remediation Tasks / Repair Records
CREATE TABLE IF NOT EXISTS public.remediation_tasks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  deficiency_id uuid NOT NULL REFERENCES public.deficiencies(id) ON DELETE CASCADE,
  fire_door_id uuid NOT NULL REFERENCES public.fire_doors(id) ON DELETE CASCADE,
  building_id uuid NOT NULL REFERENCES public.buildings(id) ON DELETE CASCADE,
  client_id uuid NOT NULL REFERENCES public.clients(id) ON DELETE CASCADE,
  assigned_technician_id uuid,
  assigned_technician_name text,
  due_date text,
  status text NOT NULL DEFAULT 'Assigned'
    CHECK (status IN ('Assigned', 'In Progress', 'Awaiting Parts', 'Submitted for Verification', 'Rejected', 'Verified')),
  parts_needed text,
  repair_notes text,
  submitted_at timestamptz,
  verified_by_name text,
  verified_at timestamptz,
  rejection_reason text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- 15. Evidence Files (Covers BOTH Inspection Evidence & Remediation Evidence)
--     evidence_type: 'inspection_original' (immutable=true) | 'before_repair' | 'after_repair' | 'document'
CREATE TABLE IF NOT EXISTS public.evidence_files (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  client_id uuid REFERENCES public.clients(id) ON DELETE CASCADE,
  building_id uuid REFERENCES public.buildings(id) ON DELETE SET NULL,
  fire_door_id uuid REFERENCES public.fire_doors(id) ON DELETE SET NULL,
  inspection_id uuid REFERENCES public.inspections(id) ON DELETE SET NULL,
  deficiency_id uuid REFERENCES public.deficiencies(id) ON DELETE SET NULL,
  remediation_task_id uuid REFERENCES public.remediation_tasks(id) ON DELETE SET NULL,
  evidence_type text NOT NULL
    CHECK (evidence_type IN ('inspection_original', 'before_repair', 'after_repair', 'document')),
  immutable boolean NOT NULL DEFAULT false,
  file_name text NOT NULL,
  storage_path text NOT NULL,
  mime_type text,
  file_size integer,
  caption text,
  tags jsonb DEFAULT '[]'::jsonb,
  uploaded_by_name text,
  approved_for_client boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 16. Reports (Generated Branded PDF Packages)
CREATE TABLE IF NOT EXISTS public.reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  client_id uuid NOT NULL REFERENCES public.clients(id) ON DELETE CASCADE,
  building_id uuid REFERENCES public.buildings(id) ON DELETE SET NULL,
  fire_door_id uuid REFERENCES public.fire_doors(id) ON DELETE SET NULL,
  inspection_id uuid REFERENCES public.inspections(id) ON DELETE SET NULL,
  report_code text NOT NULL,
  report_type text NOT NULL,
  title text NOT NULL,
  storage_path text,
  share_token text NOT NULL,
  shared_with_client boolean NOT NULL DEFAULT false,
  generated_by_name text,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 17. Notifications (In-App + Resend Dispatch Log + Deduplication)
CREATE TABLE IF NOT EXISTS public.notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  recipient_user_id uuid,
  recipient_email text,
  event_type text NOT NULL,
  dedupe_key text,
  title text NOT NULL,
  message text NOT NULL,
  link_path text,
  read boolean NOT NULL DEFAULT false,
  email_status text NOT NULL DEFAULT 'skipped_no_resend_key',
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 18. Audit Logs
CREATE TABLE IF NOT EXISTS public.audit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  actor_user_id uuid,
  actor_name text,
  actor_role text,
  action text NOT NULL,
  entity_type text NOT NULL,
  entity_id text,
  details jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- ============================================================================
-- SECTION 2: PERFORMANCE INDEXES
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_clients_org ON public.clients(organization_id);
CREATE INDEX IF NOT EXISTS idx_org_members_org_user ON public.organization_members(organization_id, user_id);
CREATE INDEX IF NOT EXISTS idx_org_members_email ON public.organization_members(lower(email));
CREATE INDEX IF NOT EXISTS idx_buildings_org_client ON public.buildings(organization_id, client_id);
CREATE INDEX IF NOT EXISTS idx_floors_building ON public.floors_or_areas(building_id);
CREATE INDEX IF NOT EXISTS idx_fire_doors_org_bld ON public.fire_doors(organization_id, building_id);
CREATE INDEX IF NOT EXISTS idx_fire_doors_qr ON public.fire_doors(qr_token);
CREATE INDEX IF NOT EXISTS idx_inspections_org_bld ON public.inspections(organization_id, building_id);
CREATE INDEX IF NOT EXISTS idx_inspection_items_ins ON public.inspection_items(inspection_id);
CREATE INDEX IF NOT EXISTS idx_deficiencies_org_status ON public.deficiencies(organization_id, status);
CREATE INDEX IF NOT EXISTS idx_deficiencies_door ON public.deficiencies(fire_door_id);
CREATE INDEX IF NOT EXISTS idx_remediation_org_def ON public.remediation_tasks(organization_id, deficiency_id);
CREATE INDEX IF NOT EXISTS idx_evidence_org_door ON public.evidence_files(organization_id, fire_door_id);
CREATE INDEX IF NOT EXISTS idx_evidence_def ON public.evidence_files(deficiency_id);
CREATE INDEX IF NOT EXISTS idx_reports_org_client ON public.reports(organization_id, client_id);
CREATE INDEX IF NOT EXISTS idx_notifications_org_dedupe ON public.notifications(organization_id, dedupe_key);
CREATE INDEX IF NOT EXISTS idx_audit_logs_org_created ON public.audit_logs(organization_id, created_at DESC);

-- ============================================================================
-- SECTION 3: UPDATED_AT & AUTH SIGNUP TRIGGERS (Safe Re-Run)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

DO $$
DECLARE
  tbl text;
BEGIN
  FOREACH tbl IN ARRAY ARRAY['organizations', 'clients', 'inspections', 'inspection_items', 'deficiencies', 'remediation_tasks']
  LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS trg_%I_updated_at ON public.%I;', tbl, tbl);
    EXECUTE format('CREATE TRIGGER trg_%I_updated_at BEFORE UPDATE ON public.%I FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();', tbl, tbl);
  END LOOP;
END;
$$;

-- Auto-create public.profiles row & claim pending invitations when a user registers via Supabase Auth
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name)
  VALUES (
    NEW.id,
    lower(COALESCE(NEW.email, '')),
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name', split_part(COALESCE(NEW.email, 'user'), '@', 1))
  )
  ON CONFLICT (id) DO UPDATE
    SET email = EXCLUDED.email;

  -- Automatically link any pending team invitations matching this email
  UPDATE public.organization_members
  SET user_id = NEW.id, status = 'active'
  WHERE lower(email) = lower(NEW.email)
    AND status = 'invited'
    AND user_id IS NULL;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Backfill profiles safely for any user who ALREADY registered before this SQL was run
INSERT INTO public.profiles (id, email, full_name)
SELECT
  u.id,
  lower(COALESCE(u.email, '')),
  COALESCE(u.raw_user_meta_data->>'full_name', u.raw_user_meta_data->>'name', split_part(COALESCE(u.email, 'user'), '@', 1))
FROM auth.users u
ON CONFLICT (id) DO NOTHING;

-- ============================================================================
-- SECTION 4: NON-RECURSIVE SECURITY DEFINER RLS HELPER FUNCTIONS
-- ============================================================================

CREATE OR REPLACE FUNCTION public.get_my_org_ids()
RETURNS SETOF uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT organization_id
  FROM public.organization_members
  WHERE user_id = auth.uid()
    AND status = 'active';
$$;

CREATE OR REPLACE FUNCTION public.get_my_org_role(p_org_id uuid)
RETURNS text
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT role
  FROM public.organization_members
  WHERE organization_id = p_org_id
    AND user_id = auth.uid()
    AND status = 'active'
  LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION public.get_my_client_id(p_org_id uuid)
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT client_id
  FROM public.organization_members
  WHERE organization_id = p_org_id
    AND user_id = auth.uid()
    AND status = 'active'
  LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION public.is_org_admin(p_org_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.organization_members
    WHERE organization_id = p_org_id
      AND user_id = auth.uid()
      AND status = 'active'
      AND role IN ('owner', 'admin')
  );
$$;

CREATE OR REPLACE FUNCTION public.is_org_staff(p_org_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.organization_members
    WHERE organization_id = p_org_id
      AND user_id = auth.uid()
      AND status = 'active'
      AND role IN ('owner', 'admin', 'inspector', 'technician')
  );
$$;

-- ============================================================================
-- SECTION 5: STRICT MULTI-TENANT ROW LEVEL SECURITY (ALL 18 TABLES)
-- ============================================================================

ALTER TABLE public.organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.organization_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.buildings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.floors_or_areas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.fire_doors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inspection_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inspection_template_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inspections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inspection_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.deficiencies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.remediation_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.evidence_files ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- Profiles: Users read/update only their own profile
DROP POLICY IF EXISTS profiles_select_own ON public.profiles;
CREATE POLICY profiles_select_own ON public.profiles
  FOR SELECT TO authenticated USING (id = auth.uid());

DROP POLICY IF EXISTS profiles_update_own ON public.profiles;
CREATE POLICY profiles_update_own ON public.profiles
  FOR UPDATE TO authenticated USING (id = auth.uid()) WITH CHECK (id = auth.uid());

-- Organizations: Active members read; Owner/Admin update
DROP POLICY IF EXISTS orgs_select_member ON public.organizations;
CREATE POLICY orgs_select_member ON public.organizations
  FOR SELECT TO authenticated USING (id IN (SELECT public.get_my_org_ids()));

DROP POLICY IF EXISTS orgs_update_admin ON public.organizations;
CREATE POLICY orgs_update_admin ON public.organizations
  FOR UPDATE TO authenticated USING (public.is_org_admin(id)) WITH CHECK (public.is_org_admin(id));

-- Organization Members: Staff see org roster, Client sees only self; Admin/Owner manages
DROP POLICY IF EXISTS members_select_scoped ON public.organization_members;
CREATE POLICY members_select_scoped ON public.organization_members
  FOR SELECT TO authenticated USING (
    user_id = auth.uid() OR public.is_org_staff(organization_id)
  );

DROP POLICY IF EXISTS members_manage_admin ON public.organization_members;
CREATE POLICY members_manage_admin ON public.organization_members
  FOR ALL TO authenticated
  USING (public.is_org_admin(organization_id))
  WITH CHECK (public.is_org_admin(organization_id));

-- Subscriptions: Members read own org plan; Owner updates
DROP POLICY IF EXISTS subscriptions_select_member ON public.subscriptions;
CREATE POLICY subscriptions_select_member ON public.subscriptions
  FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()));

-- Clients: Staff see all org clients; Client role sees ONLY their assigned client_id
DROP POLICY IF EXISTS clients_select_scoped ON public.clients;
CREATE POLICY clients_select_scoped ON public.clients
  FOR SELECT TO authenticated USING (
    organization_id IN (SELECT public.get_my_org_ids())
    AND (
      public.is_org_staff(organization_id)
      OR id = public.get_my_client_id(organization_id)
    )
  );

DROP POLICY IF EXISTS clients_write_admin ON public.clients;
CREATE POLICY clients_write_admin ON public.clients
  FOR ALL TO authenticated
  USING (public.is_org_admin(organization_id))
  WITH CHECK (public.is_org_admin(organization_id));

-- Buildings: Staff see org buildings; Client sees ONLY their assigned client_id
DROP POLICY IF EXISTS buildings_select_scoped ON public.buildings;
CREATE POLICY buildings_select_scoped ON public.buildings
  FOR SELECT TO authenticated USING (
    organization_id IN (SELECT public.get_my_org_ids())
    AND (public.is_org_staff(organization_id) OR client_id = public.get_my_client_id(organization_id))
  );

DROP POLICY IF EXISTS buildings_write_admin ON public.buildings;
CREATE POLICY buildings_write_admin ON public.buildings
  FOR ALL TO authenticated
  USING (public.is_org_admin(organization_id))
  WITH CHECK (public.is_org_admin(organization_id));

-- Floors / Areas
DROP POLICY IF EXISTS floors_select_org ON public.floors_or_areas;
CREATE POLICY floors_select_org ON public.floors_or_areas
  FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()));

DROP POLICY IF EXISTS floors_write_staff ON public.floors_or_areas;
CREATE POLICY floors_write_staff ON public.floors_or_areas
  FOR ALL TO authenticated
  USING (public.get_my_org_role(organization_id) IN ('owner', 'admin', 'inspector'))
  WITH CHECK (public.get_my_org_role(organization_id) IN ('owner', 'admin', 'inspector'));

-- Fire Doors
DROP POLICY IF EXISTS doors_select_scoped ON public.fire_doors;
CREATE POLICY doors_select_scoped ON public.fire_doors
  FOR SELECT TO authenticated USING (
    organization_id IN (SELECT public.get_my_org_ids())
    AND (public.is_org_staff(organization_id) OR client_id = public.get_my_client_id(organization_id))
  );

DROP POLICY IF EXISTS doors_write_inspector ON public.fire_doors;
CREATE POLICY doors_write_inspector ON public.fire_doors
  FOR ALL TO authenticated
  USING (public.get_my_org_role(organization_id) IN ('owner', 'admin', 'inspector'))
  WITH CHECK (public.get_my_org_role(organization_id) IN ('owner', 'admin', 'inspector'));

-- Inspection Templates & Items
DROP POLICY IF EXISTS templates_select_org ON public.inspection_templates;
CREATE POLICY templates_select_org ON public.inspection_templates
  FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()));

DROP POLICY IF EXISTS templates_write_admin ON public.inspection_templates;
CREATE POLICY templates_write_admin ON public.inspection_templates
  FOR ALL TO authenticated
  USING (public.is_org_admin(organization_id))
  WITH CHECK (public.is_org_admin(organization_id));

DROP POLICY IF EXISTS template_items_select_org ON public.inspection_template_items;
CREATE POLICY template_items_select_org ON public.inspection_template_items
  FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()));

DROP POLICY IF EXISTS template_items_write_admin ON public.inspection_template_items;
CREATE POLICY template_items_write_admin ON public.inspection_template_items
  FOR ALL TO authenticated
  USING (public.is_org_admin(organization_id))
  WITH CHECK (public.is_org_admin(organization_id));

-- Inspections & Inspection Items
DROP POLICY IF EXISTS inspections_select_scoped ON public.inspections;
CREATE POLICY inspections_select_scoped ON public.inspections
  FOR SELECT TO authenticated USING (
    organization_id IN (SELECT public.get_my_org_ids())
    AND (public.is_org_staff(organization_id) OR client_id = public.get_my_client_id(organization_id))
  );

DROP POLICY IF EXISTS inspections_write_inspector ON public.inspections;
CREATE POLICY inspections_write_inspector ON public.inspections
  FOR ALL TO authenticated
  USING (public.get_my_org_role(organization_id) IN ('owner', 'admin', 'inspector'))
  WITH CHECK (public.get_my_org_role(organization_id) IN ('owner', 'admin', 'inspector'));

DROP POLICY IF EXISTS inspection_items_select_org ON public.inspection_items;
CREATE POLICY inspection_items_select_org ON public.inspection_items
  FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()));

DROP POLICY IF EXISTS inspection_items_write_inspector ON public.inspection_items;
CREATE POLICY inspection_items_write_inspector ON public.inspection_items
  FOR ALL TO authenticated
  USING (public.get_my_org_role(organization_id) IN ('owner', 'admin', 'inspector'))
  WITH CHECK (public.get_my_org_role(organization_id) IN ('owner', 'admin', 'inspector'));

-- Deficiencies & Remediation Tasks
DROP POLICY IF EXISTS deficiencies_select_scoped ON public.deficiencies;
CREATE POLICY deficiencies_select_scoped ON public.deficiencies
  FOR SELECT TO authenticated USING (
    organization_id IN (SELECT public.get_my_org_ids())
    AND (public.is_org_staff(organization_id) OR client_id = public.get_my_client_id(organization_id))
  );

DROP POLICY IF EXISTS deficiencies_write_staff ON public.deficiencies;
CREATE POLICY deficiencies_write_staff ON public.deficiencies
  FOR ALL TO authenticated
  USING (public.is_org_staff(organization_id))
  WITH CHECK (public.is_org_staff(organization_id));

DROP POLICY IF EXISTS remediation_select_scoped ON public.remediation_tasks;
CREATE POLICY remediation_select_scoped ON public.remediation_tasks
  FOR SELECT TO authenticated USING (
    organization_id IN (SELECT public.get_my_org_ids())
    AND (public.is_org_staff(organization_id) OR client_id = public.get_my_client_id(organization_id))
  );

DROP POLICY IF EXISTS remediation_write_staff ON public.remediation_tasks;
CREATE POLICY remediation_write_staff ON public.remediation_tasks
  FOR ALL TO authenticated
  USING (public.is_org_staff(organization_id))
  WITH CHECK (public.is_org_staff(organization_id));

-- Evidence Files (Clients see ONLY approved_for_client=true in their client_id; Immutable files cannot be deleted)
DROP POLICY IF EXISTS evidence_select_scoped ON public.evidence_files;
CREATE POLICY evidence_select_scoped ON public.evidence_files
  FOR SELECT TO authenticated USING (
    organization_id IN (SELECT public.get_my_org_ids())
    AND (
      public.is_org_staff(organization_id)
      OR (client_id = public.get_my_client_id(organization_id) AND approved_for_client = true)
    )
  );

DROP POLICY IF EXISTS evidence_insert_staff ON public.evidence_files;
CREATE POLICY evidence_insert_staff ON public.evidence_files
  FOR INSERT TO authenticated
  WITH CHECK (public.is_org_staff(organization_id));

DROP POLICY IF EXISTS evidence_delete_non_immutable ON public.evidence_files;
CREATE POLICY evidence_delete_non_immutable ON public.evidence_files
  FOR DELETE TO authenticated
  USING (public.is_org_admin(organization_id) AND immutable = false);

-- Reports (Clients see ONLY shared_with_client=true for their assigned client_id)
DROP POLICY IF EXISTS reports_select_scoped ON public.reports;
CREATE POLICY reports_select_scoped ON public.reports
  FOR SELECT TO authenticated USING (
    organization_id IN (SELECT public.get_my_org_ids())
    AND (
      public.is_org_staff(organization_id)
      OR (client_id = public.get_my_client_id(organization_id) AND shared_with_client = true)
    )
  );

DROP POLICY IF EXISTS reports_write_inspector ON public.reports;
CREATE POLICY reports_write_inspector ON public.reports
  FOR ALL TO authenticated
  USING (public.get_my_org_role(organization_id) IN ('owner', 'admin', 'inspector'))
  WITH CHECK (public.get_my_org_role(organization_id) IN ('owner', 'admin', 'inspector'));

-- Notifications & Audit Logs
DROP POLICY IF EXISTS notifications_select_org ON public.notifications;
CREATE POLICY notifications_select_org ON public.notifications
  FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()));

DROP POLICY IF EXISTS notifications_update_org ON public.notifications;
CREATE POLICY notifications_update_org ON public.notifications
  FOR UPDATE TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()));

DROP POLICY IF EXISTS audit_logs_select_staff ON public.audit_logs;
CREATE POLICY audit_logs_select_staff ON public.audit_logs
  FOR SELECT TO authenticated USING (public.is_org_staff(organization_id));

-- ============================================================================
-- SECTION 6: PRIVATE STORAGE BUCKETS & ORGANIZATION-FOLDER POLICIES
-- ============================================================================
-- Note: Creates the 4 requested private buckets PLUS 'doorproof-evidence' used
-- directly by api/evidence.js and api/reports.js for zero-breakage compatibility.

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('doorproof-evidence',   'doorproof-evidence',   false, 10485760, ARRAY['image/jpeg','image/png','image/webp','application/pdf']),
  ('inspection-evidence',  'inspection-evidence',  false, 10485760, ARRAY['image/jpeg','image/png','image/webp','application/pdf']),
  ('remediation-evidence', 'remediation-evidence', false, 10485760, ARRAY['image/jpeg','image/png','image/webp','application/pdf']),
  ('reports',              'reports',              false, 20971520, ARRAY['application/pdf']),
  ('organization-assets',  'organization-assets',  false,  5242880, ARRAY['image/jpeg','image/png','image/webp','image/svg+xml'])
ON CONFLICT (id) DO NOTHING;

-- Organization-folder isolation: first path segment MUST match an active organization_id of auth.uid()
DROP POLICY IF EXISTS dp_storage_select_org ON storage.objects;
CREATE POLICY dp_storage_select_org ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id IN ('doorproof-evidence', 'inspection-evidence', 'remediation-evidence', 'reports', 'organization-assets')
    AND (storage.foldername(name))[1] IN (SELECT id::text FROM public.get_my_org_ids() AS id)
  );

DROP POLICY IF EXISTS dp_storage_insert_staff ON storage.objects;
CREATE POLICY dp_storage_insert_staff ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id IN ('doorproof-evidence', 'inspection-evidence', 'remediation-evidence', 'reports', 'organization-assets')
    AND (storage.foldername(name))[1] IN (
      SELECT om.organization_id::text
      FROM public.organization_members om
      WHERE om.user_id = auth.uid()
        AND om.status = 'active'
        AND om.role IN ('owner', 'admin', 'inspector', 'technician')
    )
  );

DROP POLICY IF EXISTS dp_storage_delete_admin ON storage.objects;
CREATE POLICY dp_storage_delete_admin ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id IN ('doorproof-evidence', 'remediation-evidence', 'reports', 'organization-assets')
    AND (storage.foldername(name))[1] IN (
      SELECT om.organization_id::text
      FROM public.organization_members om
      WHERE om.user_id = auth.uid()
        AND om.status = 'active'
        AND om.role IN ('owner', 'admin')
    )
  );
