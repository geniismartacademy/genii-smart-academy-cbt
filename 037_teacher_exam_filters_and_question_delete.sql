-- Genii Smart Academy CBT — SQL 037
-- Ensures the teacher question-bank deletion RPC and full exam deletion RPC exist.
-- Existing exam history is protected: questions linked to exams are disabled, not erased.
BEGIN;

ALTER TABLE public.exams
  ADD COLUMN IF NOT EXISTS is_archived boolean NOT NULL DEFAULT false;

CREATE OR REPLACE FUNCTION public.cbt_teacher_delete_question_bank(
  p_subject_id uuid,
  p_question_id bigint DEFAULT NULL
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=public,pg_temp AS $$
DECLARE v_deleted integer := 0; v_preserved integer := 0;
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() <> 'teacher' THEN
    RAISE EXCEPTION 'Only a signed-in teacher can manage their question bank.';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.teacher_subjects
    WHERE teacher_id=auth.uid() AND subject_id=p_subject_id
  ) THEN
    RAISE EXCEPTION 'You are not assigned to this subject.';
  END IF;
  IF p_question_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM public.questions q
    JOIN public.subjects s ON s.id=p_subject_id
    WHERE q.id=p_question_id
      AND (q.subject_id=p_subject_id OR
           (q.subject_id IS NULL AND lower(trim(q.subject))=lower(trim(s.subject_name)))
  )) THEN
    RAISE EXCEPTION 'Question not found in this subject bank.';
  END IF;

  UPDATE public.questions q SET is_active=false
  WHERE (q.subject_id=p_subject_id OR
         (q.subject_id IS NULL AND q.subject=(SELECT subject_name FROM public.subjects WHERE id=p_subject_id)))
    AND (p_question_id IS NULL OR q.id=p_question_id)
    AND EXISTS (SELECT 1 FROM public.exam_questions eq WHERE eq.question_id=q.id);
  GET DIAGNOSTICS v_preserved = ROW_COUNT;

  DELETE FROM public.question_answer_keys k
  USING public.questions q
  WHERE k.question_id=q.id
    AND (q.subject_id=p_subject_id OR
         (q.subject_id IS NULL AND q.subject=(SELECT subject_name FROM public.subjects WHERE id=p_subject_id)))
    AND (p_question_id IS NULL OR q.id=p_question_id)
    AND NOT EXISTS (SELECT 1 FROM public.exam_questions eq WHERE eq.question_id=q.id);

  DELETE FROM public.questions q
  WHERE (q.subject_id=p_subject_id OR
         (q.subject_id IS NULL AND q.subject=(SELECT subject_name FROM public.subjects WHERE id=p_subject_id)))
    AND (p_question_id IS NULL OR q.id=p_question_id)
    AND NOT EXISTS (SELECT 1 FROM public.exam_questions eq WHERE eq.question_id=q.id);
  GET DIAGNOSTICS v_deleted = ROW_COUNT;
  RETURN jsonb_build_object('deleted',v_deleted,'preserved_for_exam_history',v_preserved);
END;
$$;

CREATE OR REPLACE FUNCTION public.cbt_teacher_delete_exam(
  p_exam_id uuid,
  p_delete_attempts boolean DEFAULT false
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=public,pg_temp AS $$
DECLARE
  v_exam public.exams%ROWTYPE;
  v_attempt_ids bigint[] := ARRAY[]::bigint[];
  v_attempts integer := 0;
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() <> 'teacher' THEN
    RAISE EXCEPTION 'Only a signed-in teacher can delete their own examination.';
  END IF;
  SELECT * INTO v_exam FROM public.exams
  WHERE id=p_exam_id AND created_by=auth.uid() FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Examination not found or it does not belong to your account.';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.teacher_subjects ts
    WHERE ts.teacher_id=auth.uid() AND ts.subject_id=v_exam.subject_id
  ) THEN
    RAISE EXCEPTION 'You are no longer assigned to this examination subject.';
  END IF;
  IF EXISTS (SELECT 1 FROM public.exam_retake_access WHERE source_exam_id=p_exam_id) THEN
    RAISE EXCEPTION 'This examination is the source of one or more targeted retakes. Delete those retake examinations first.';
  END IF;

  SELECT COALESCE(array_agg(id), ARRAY[]::bigint[]), count(*)::integer
    INTO v_attempt_ids, v_attempts
  FROM public.submissions WHERE exam_id=p_exam_id;

  IF v_attempts > 0 AND NOT p_delete_attempts THEN
    UPDATE public.exams SET is_archived=true, status='draft' WHERE id=p_exam_id;
    RETURN jsonb_build_object('result','archived','attempts_preserved',v_attempts);
  END IF;
  IF v_attempts > 0 THEN
    DELETE FROM public.mark_change_audit WHERE submission_id=ANY(v_attempt_ids);
    DELETE FROM public.submissions WHERE exam_id=p_exam_id;
    DELETE FROM public.mark_change_audit WHERE submission_id=ANY(v_attempt_ids);
  END IF;
  DELETE FROM public.exams WHERE id=p_exam_id;
  RETURN jsonb_build_object('result','deleted','attempts_deleted',v_attempts);
END;
$$;

REVOKE ALL ON FUNCTION public.cbt_teacher_delete_question_bank(uuid,bigint) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.cbt_teacher_delete_exam(uuid,boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.cbt_teacher_delete_question_bank(uuid,bigint) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cbt_teacher_delete_exam(uuid,boolean) TO authenticated;
NOTIFY pgrst, 'reload schema';
COMMIT;
