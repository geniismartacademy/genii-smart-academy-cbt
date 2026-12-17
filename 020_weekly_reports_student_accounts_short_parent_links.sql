-- Genii-Smart Academy CBT: save weekly PDF reports to student accounts and issue short parent links.
-- Run once in the CBT Supabase SQL Editor. This migration does not alter exams, submissions, or grading.

BEGIN;

-- Keep PDFs private. Parents receive a short code that resolves to a 30-day signed URL.
UPDATE storage.buckets
SET public = false,
    file_size_limit = 20971520,
    allowed_mime_types = ARRAY['application/pdf']
WHERE id = 'parent-report-pdfs';

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('parent-report-pdfs', 'parent-report-pdfs', false, 20971520, ARRAY['application/pdf'])
ON CONFLICT (id) DO UPDATE
SET public = false,
    file_size_limit = 20971520,
    allowed_mime_types = ARRAY['application/pdf'];

CREATE TABLE IF NOT EXISTS public.student_weekly_reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  week_start date NOT NULL,
  week_end date NOT NULL,
  storage_path text NOT NULL UNIQUE,
  signed_url text NOT NULL,
  short_code text NOT NULL UNIQUE CHECK (short_code ~ '^[A-HJ-NP-Z2-9]{12}$'),
  generated_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  generated_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT student_weekly_reports_valid_week CHECK (week_end >= week_start),
  CONSTRAINT student_weekly_reports_unique_week UNIQUE (student_id, week_start, week_end)
);

ALTER TABLE public.student_weekly_reports ENABLE ROW LEVEL SECURITY;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.student_weekly_reports TO authenticated;

DROP POLICY IF EXISTS student_weekly_reports_admin_all ON public.student_weekly_reports;
CREATE POLICY student_weekly_reports_admin_all
ON public.student_weekly_reports FOR ALL TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS student_weekly_reports_student_read ON public.student_weekly_reports;
CREATE POLICY student_weekly_reports_student_read
ON public.student_weekly_reports FOR SELECT TO authenticated
USING (student_id = auth.uid() AND public.current_user_role() = 'student');

DROP POLICY IF EXISTS parent_report_pdfs_admin_insert ON storage.objects;
CREATE POLICY parent_report_pdfs_admin_insert
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'parent-report-pdfs' AND public.is_admin());

DROP POLICY IF EXISTS parent_report_pdfs_student_read ON storage.objects;
CREATE POLICY parent_report_pdfs_student_read
ON storage.objects FOR SELECT TO authenticated
USING (
  bucket_id = 'parent-report-pdfs'
  AND public.current_user_role() = 'student'
  AND (storage.foldername(name))[1] = auth.uid()::text
);

DROP POLICY IF EXISTS parent_report_pdfs_admin_update ON storage.objects;
CREATE POLICY parent_report_pdfs_admin_update
ON storage.objects FOR UPDATE TO authenticated
USING (bucket_id = 'parent-report-pdfs' AND public.is_admin())
WITH CHECK (bucket_id = 'parent-report-pdfs' AND public.is_admin());

-- Resolve an opaque code only while the 30-day parent link is active. The function returns
-- the already-created time-limited signed URL for this one report only.
CREATE OR REPLACE FUNCTION public.resolve_parent_weekly_report(p_code text)
RETURNS TABLE (
  student_name text,
  week_start date,
  week_end date,
  signed_url text,
  expires_at timestamptz
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT p.full_name, r.week_start, r.week_end, r.signed_url, r.expires_at
  FROM public.student_weekly_reports r
  JOIN public.profiles p ON p.id = r.student_id
  WHERE r.short_code = p_code
    AND r.expires_at > now()
  LIMIT 1;
$$;

REVOKE ALL ON FUNCTION public.resolve_parent_weekly_report(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.resolve_parent_weekly_report(text) TO anon, authenticated;

CREATE INDEX IF NOT EXISTS student_weekly_reports_student_week_idx
ON public.student_weekly_reports(student_id, week_start DESC);

COMMIT;
