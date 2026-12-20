-- Genii Smart Academy CBT — Migration 042
-- Allow a teacher to permanently delete one submitted script/attempt they own.
-- Does not delete the examination, other students' attempts, or separate retake exams.
BEGIN;

CREATE OR REPLACE FUNCTION public.cbt_teacher_delete_submission(
  p_submission_id bigint
) RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_submission public.submissions%ROWTYPE;
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() <> 'teacher' THEN
    RAISE EXCEPTION 'Only a signed-in teacher can delete a submitted script.';
  END IF;

  SELECT s.* INTO v_submission
  FROM public.submissions s
  JOIN public.exams e ON e.id = s.exam_id
  WHERE s.id = p_submission_id
    AND e.created_by = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.teacher_subjects ts
      WHERE ts.teacher_id = auth.uid() AND ts.subject_id = e.subject_id
    )
  FOR UPDATE OF s;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Script not found, or you are not authorised to delete it.';
  END IF;

  -- Remove child rows explicitly. The mark audit is append-only to normal users,
  -- but this SECURITY DEFINER routine may clean it as part of deleting its parent.
  DELETE FROM public.mark_change_audit WHERE submission_id = p_submission_id;
  DELETE FROM public.submission_marks WHERE submission_id = p_submission_id;
  DELETE FROM public.submission_script_files WHERE submission_id = p_submission_id;
  DELETE FROM public.submissions WHERE id = p_submission_id;
  DELETE FROM public.mark_change_audit WHERE submission_id = p_submission_id;

  RETURN jsonb_build_object('result', 'deleted', 'submission_id', p_submission_id);
END;
$$;

REVOKE ALL ON FUNCTION public.cbt_teacher_delete_submission(bigint) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.cbt_teacher_delete_submission(bigint) TO authenticated;
NOTIFY pgrst, 'reload schema';
COMMIT;
