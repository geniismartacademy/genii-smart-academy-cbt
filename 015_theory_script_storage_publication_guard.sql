-- Genii Smart Academy CBT: close pre-publication access to private script objects.
-- Run once AFTER migration 014. Safe/additive; does not alter submissions or marks.
BEGIN;

DROP POLICY IF EXISTS submission_scripts_read_authorized ON storage.objects;
CREATE POLICY submission_scripts_read_authorized ON storage.objects
FOR SELECT TO authenticated USING (
  bucket_id = 'submission-scripts'
  AND EXISTS (
    SELECT 1
    FROM public.submissions s
    JOIN public.exams e ON e.id = s.exam_id
    WHERE s.id = (storage.foldername(name))[1]::bigint
      AND (
        (s.student_id = auth.uid() AND (s.status = 'in_progress' OR s.result_published = true))
        OR public.is_admin()
        OR (public.current_user_role() = 'teacher' AND public.is_assigned_teacher(e.subject_id, e.class_id))
      )
  )
);

COMMIT;
