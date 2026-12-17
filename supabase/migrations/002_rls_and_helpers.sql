-- Migration 002: Non-Recursive SECURITY DEFINER RLS Helpers & Table Policies
-- Safe to run standalone after 001_initial_schema.sql

CREATE OR REPLACE FUNCTION public.get_my_org_ids()
RETURNS SETOF uuid LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT organization_id FROM public.organization_members WHERE user_id = auth.uid() AND status = 'active';
$$;

CREATE OR REPLACE FUNCTION public.get_my_org_role(p_org_id uuid)
RETURNS text LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT role FROM public.organization_members WHERE organization_id = p_org_id AND user_id = auth.uid() AND status = 'active' LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION public.get_my_client_id(p_org_id uuid)
RETURNS uuid LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT client_id FROM public.organization_members WHERE organization_id = p_org_id AND user_id = auth.uid() AND status = 'active' LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION public.is_org_admin(p_org_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM public.organization_members WHERE organization_id = p_org_id AND user_id = auth.uid() AND status = 'active' AND role IN ('owner','admin'));
$$;

CREATE OR REPLACE FUNCTION public.is_org_staff(p_org_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM public.organization_members WHERE organization_id = p_org_id AND user_id = auth.uid() AND status = 'active' AND role IN ('owner','admin','inspector','technician'));
$$;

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

DROP POLICY IF EXISTS profiles_select_own ON public.profiles;
CREATE POLICY profiles_select_own ON public.profiles FOR SELECT TO authenticated USING (id = auth.uid());

DROP POLICY IF EXISTS profiles_update_own ON public.profiles;
CREATE POLICY profiles_update_own ON public.profiles FOR UPDATE TO authenticated USING (id = auth.uid()) WITH CHECK (id = auth.uid());

DROP POLICY IF EXISTS orgs_select_member ON public.organizations;
CREATE POLICY orgs_select_member ON public.organizations FOR SELECT TO authenticated USING (id IN (SELECT public.get_my_org_ids()));

DROP POLICY IF EXISTS orgs_update_admin ON public.organizations;
CREATE POLICY orgs_update_admin ON public.organizations FOR UPDATE TO authenticated USING (public.is_org_admin(id)) WITH CHECK (public.is_org_admin(id));

DROP POLICY IF EXISTS members_select_scoped ON public.organization_members;
CREATE POLICY members_select_scoped ON public.organization_members FOR SELECT TO authenticated USING (user_id = auth.uid() OR public.is_org_staff(organization_id));

DROP POLICY IF EXISTS members_manage_admin ON public.organization_members;
CREATE POLICY members_manage_admin ON public.organization_members FOR ALL TO authenticated USING (public.is_org_admin(organization_id)) WITH CHECK (public.is_org_admin(organization_id));

DROP POLICY IF EXISTS clients_select_scoped ON public.clients;
CREATE POLICY clients_select_scoped ON public.clients FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()) AND (public.is_org_staff(organization_id) OR id = public.get_my_client_id(organization_id)));

DROP POLICY IF EXISTS clients_write_admin ON public.clients;
CREATE POLICY clients_write_admin ON public.clients FOR ALL TO authenticated USING (public.is_org_admin(organization_id)) WITH CHECK (public.is_org_admin(organization_id));

DROP POLICY IF EXISTS buildings_select_scoped ON public.buildings;
CREATE POLICY buildings_select_scoped ON public.buildings FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()) AND (public.is_org_staff(organization_id) OR client_id = public.get_my_client_id(organization_id)));

DROP POLICY IF EXISTS doors_select_scoped ON public.fire_doors;
CREATE POLICY doors_select_scoped ON public.fire_doors FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()) AND (public.is_org_staff(organization_id) OR client_id = public.get_my_client_id(organization_id)));

DROP POLICY IF EXISTS inspections_select_scoped ON public.inspections;
CREATE POLICY inspections_select_scoped ON public.inspections FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()) AND (public.is_org_staff(organization_id) OR client_id = public.get_my_client_id(organization_id)));

DROP POLICY IF EXISTS deficiencies_select_scoped ON public.deficiencies;
CREATE POLICY deficiencies_select_scoped ON public.deficiencies FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()) AND (public.is_org_staff(organization_id) OR client_id = public.get_my_client_id(organization_id)));

DROP POLICY IF EXISTS remediation_select_scoped ON public.remediation_tasks;
CREATE POLICY remediation_select_scoped ON public.remediation_tasks FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()) AND (public.is_org_staff(organization_id) OR client_id = public.get_my_client_id(organization_id)));

DROP POLICY IF EXISTS evidence_select_scoped ON public.evidence_files;
CREATE POLICY evidence_select_scoped ON public.evidence_files FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()) AND (public.is_org_staff(organization_id) OR (client_id = public.get_my_client_id(organization_id) AND approved_for_client = true)));

DROP POLICY IF EXISTS reports_select_scoped ON public.reports;
CREATE POLICY reports_select_scoped ON public.reports FOR SELECT TO authenticated USING (organization_id IN (SELECT public.get_my_org_ids()) AND (public.is_org_staff(organization_id) OR (client_id = public.get_my_client_id(organization_id) AND shared_with_client = true)));
