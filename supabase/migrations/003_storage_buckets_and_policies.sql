-- Migration 003: Private Storage Buckets & Organization-Folder Isolation Policies
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('doorproof-evidence',   'doorproof-evidence',   false, 10485760, ARRAY['image/jpeg','image/png','image/webp','application/pdf']),
  ('inspection-evidence',  'inspection-evidence',  false, 10485760, ARRAY['image/jpeg','image/png','image/webp','application/pdf']),
  ('remediation-evidence', 'remediation-evidence', false, 10485760, ARRAY['image/jpeg','image/png','image/webp','application/pdf']),
  ('reports',              'reports',              false, 20971520, ARRAY['application/pdf']),
  ('organization-assets',  'organization-assets',  false,  5242880, ARRAY['image/jpeg','image/png','image/webp','image/svg+xml'])
ON CONFLICT (id) DO NOTHING;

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
      WHERE om.user_id = auth.uid() AND om.status = 'active' AND om.role IN ('owner', 'admin', 'inspector', 'technician')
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
      WHERE om.user_id = auth.uid() AND om.status = 'active' AND om.role IN ('owner', 'admin')
    )
  );
