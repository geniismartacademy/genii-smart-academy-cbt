-- Genii-Smart Academy CBT: private storage for parent report PDF links.
-- Run this once in the CBT Supabase SQL Editor before using the link fallback.
-- Existing CBT tables and exam data are not changed.

BEGIN;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('parent-report-pdfs', 'parent-report-pdfs', false, 20971520, ARRAY['application/pdf'])
ON CONFLICT (id) DO UPDATE
SET public = false,
    file_size_limit = 20971520,
    allowed_mime_types = ARRAY['application/pdf'];

DROP POLICY IF EXISTS parent_report_pdfs_staff_upload ON storage.objects;
CREATE POLICY parent_report_pdfs_staff_upload
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (
  bucket_id = 'parent-report-pdfs'
  AND (
    public.is_admin()
    OR (
      public.current_user_role() = 'teacher'
      AND EXISTS (
        SELECT 1
        FROM public.submissions s
        JOIN public.exams e ON e.id = s.exam_id
        WHERE s.student_id = (storage.foldername(name))[1]::uuid
          AND public.is_assigned_teacher(e.subject_id, e.class_id)
      )
    )
  )
);

DROP POLICY IF EXISTS parent_report_pdfs_staff_read ON storage.objects;
CREATE POLICY parent_report_pdfs_staff_read
ON storage.objects FOR SELECT TO authenticated
USING (
  bucket_id = 'parent-report-pdfs'
  AND (
    public.is_admin()
    OR (
      public.current_user_role() = 'teacher'
      AND EXISTS (
        SELECT 1
        FROM public.submissions s
        JOIN public.exams e ON e.id = s.exam_id
        WHERE s.student_id = (storage.foldername(name))[1]::uuid
          AND public.is_assigned_teacher(e.subject_id, e.class_id)
      )
    )
  )
);

COMMIT;
