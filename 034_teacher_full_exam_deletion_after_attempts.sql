-- Genii Smart Academy CBT — Migration 034
-- Allow the owning teacher to choose between preserving an attempted exam
-- and permanently deleting the exam together with all its submission records.
-- This is independent of whether a score sheet has previously been generated.
BEGIN;

CREATE OR REPLACE FUNCTION public.cbt_teacher_delete_exam(
  p_exam_id uuid,
  p_delete_attempts boolean DEFAULT false
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=public, pg_temp AS $$
DECLARE
  v_exam public.exams%ROWTYPE;
  v_attempt_ids bigint[] := ARRAY[]::bigint[];
  v_attempts integer := 0;
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() <> 'teacher' THEN
    RAISE EXCEPTION 'Only a signed-in teacher can delete their own examination.';
  END IF;

  SELECT * INTO v_exam
  FROM public.exams
  WHERE id=p_exam_id AND created_by=auth.uid()
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Examination not found or it does not belong to your account.';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.teacher_subjects ts
    WHERE ts.teacher_id=auth.uid() AND ts.subject_id=v_exam.subject_id
  ) THEN
    RAISE EXCEPTION 'You are no longer assigned to this examination subject.';
  END IF;

  -- A source exam cannot be removed while a targeted retake depends on it.
  IF EXISTS (SELECT 1 FROM public.exam_retake_access WHERE source_exam_id=p_exam_id) THEN
    RAISE EXCEPTION 'This examination is the source of one or more targeted retakes. Delete those retake examinations first, then delete this examination.';
  END IF;

  SELECT COALESCE(array_agg(id), ARRAY[]::bigint[]), count(*)::integer
    INTO v_attempt_ids, v_attempts
  FROM public.submissions
  WHERE exam_id=p_exam_id;

  IF v_attempts > 0 AND NOT p_delete_attempts THEN
    UPDATE public.exams SET is_archived=true, status='draft' WHERE id=p_exam_id;
    RETURN jsonb_build_object('result','archived','attempts_preserved',v_attempts);
  END IF;

  IF v_attempts > 0 THEN
    -- Remove the audit rows for these submissions as well. The mark-audit table
    -- intentionally has no FK, so it must be cleaned explicitly.
    DELETE FROM public.mark_change_audit
    WHERE submission_id = ANY(v_attempt_ids);

    -- Cascading FKs remove dependent answer/mark/security rows where configured.
    DELETE FROM public.submissions WHERE exam_id=p_exam_id;

    -- The mark-change trigger may write audit rows while dependent marks cascade.
    DELETE FROM public.mark_change_audit
    WHERE submission_id = ANY(v_attempt_ids);
  END IF;

  DELETE FROM public.exams WHERE id=p_exam_id;
  RETURN jsonb_build_object('result','deleted','attempts_deleted',v_attempts);
END;
$$;

REVOKE ALL ON FUNCTION public.cbt_teacher_delete_exam(uuid,boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.cbt_teacher_delete_exam(uuid,boolean) TO authenticated;
NOTIFY pgrst, 'reload schema';
COMMIT;
