-- Genii-Smart Academy CBT: image-page fallback for parent weekly reports.
-- Run once in the CBT Supabase SQL Editor after migration 020.
-- Keeps the official PDF and adds flattened JPEG page images for browsers that do not preview PDFs.

BEGIN;

UPDATE storage.buckets
SET public = false,
    file_size_limit = 20971520,
    allowed_mime_types = ARRAY['application/pdf', 'image/jpeg']
WHERE id = 'parent-report-pdfs';

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('parent-report-pdfs', 'parent-report-pdfs', false, 20971520, ARRAY['application/pdf', 'image/jpeg'])
ON CONFLICT (id) DO UPDATE
SET public = false,
    file_size_limit = 20971520,
    allowed_mime_types = ARRAY['application/pdf', 'image/jpeg'];

CREATE TABLE IF NOT EXISTS public.student_weekly_report_images (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id uuid NOT NULL REFERENCES public.student_weekly_reports(id) ON DELETE CASCADE,
  page_number integer NOT NULL CHECK (page_number > 0),
  storage_path text NOT NULL UNIQUE,
  signed_url text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (report_id, page_number)
);

ALTER TABLE public.student_weekly_report_images ENABLE ROW LEVEL SECURITY;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.student_weekly_report_images TO authenticated;
DROP POLICY IF EXISTS student_weekly_report_images_admin_all ON public.student_weekly_report_images;
CREATE POLICY student_weekly_report_images_admin_all
ON public.student_weekly_report_images FOR ALL TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS parent_report_pdfs_admin_insert ON storage.objects;
CREATE POLICY parent_report_pdfs_admin_insert
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'parent-report-pdfs' AND public.is_admin());

DROP POLICY IF EXISTS parent_report_pdfs_admin_update ON storage.objects;
CREATE POLICY parent_report_pdfs_admin_update
ON storage.objects FOR UPDATE TO authenticated
USING (bucket_id = 'parent-report-pdfs' AND public.is_admin())
WITH CHECK (bucket_id = 'parent-report-pdfs' AND public.is_admin());

-- The prior SQL 020 function returns five columns. PostgreSQL cannot change a
-- TABLE-returning function's OUT-column shape with CREATE OR REPLACE, so drop and
-- recreate it inside this transaction before adding image_pages.
DROP FUNCTION IF EXISTS public.resolve_parent_weekly_report(text);

CREATE FUNCTION public.resolve_parent_weekly_report(p_code text)
RETURNS TABLE (
  student_name text,
  week_start date,
  week_end date,
  signed_url text,
  expires_at timestamptz,
  image_pages jsonb
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    p.full_name,
    r.week_start,
    r.week_end,
    r.signed_url,
    r.expires_at,
    COALESCE((
      SELECT jsonb_agg(
        jsonb_build_object('page_number', i.page_number, 'signed_url', i.signed_url)
        ORDER BY i.page_number
      )
      FROM public.student_weekly_report_images i
      WHERE i.report_id = r.id
    ), '[]'::jsonb)
  FROM public.student_weekly_reports r
  JOIN public.profiles p ON p.id = r.student_id
  WHERE r.short_code = p_code
    AND r.expires_at > now()
  LIMIT 1;
$$;

REVOKE ALL ON FUNCTION public.resolve_parent_weekly_report(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.resolve_parent_weekly_report(text) TO anon, authenticated;

COMMIT;
