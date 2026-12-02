-- Genii Smart Academy: allow teachers to delete only their own exams.
-- The existing cbt_prevent_exam_delete_with_attempts() trigger remains the
-- authoritative safeguard: any submission (including an in-progress attempt)
-- blocks deletion. Admin delete permissions are preserved.
BEGIN;

DROP POLICY IF EXISTS exams_teacher_delete_own ON public.exams;
CREATE POLICY exams_teacher_delete_own
ON public.exams
FOR DELETE
TO authenticated
USING (
  created_by = auth.uid()
  AND public.current_user_role() = 'teacher'
  AND public.is_assigned_teacher(subject_id, class_id)
);

NOTIFY pgrst, 'reload schema';
COMMIT;
