-- Genii Smart Academy CBT — SQL 039
-- Delete only theory questions from the selected subject bank.
-- Objective questions (MCQ and fill_gap) are never updated or deleted.
-- Theory questions already used by an exam are disabled and preserved for history.
BEGIN;

CREATE OR REPLACE FUNCTION public.cbt_teacher_delete_theory_questions(
  p_subject_id uuid
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=public,pg_temp AS $$
DECLARE
  v_deleted integer := 0;
  v_preserved integer := 0;
  v_subject_name text;
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() <> 'teacher' THEN
    RAISE EXCEPTION 'Only a signed-in teacher can manage their question bank.';
  END IF;

  SELECT subject_name INTO v_subject_name
  FROM public.subjects WHERE id=p_subject_id;
  IF v_subject_name IS NULL THEN
    RAISE EXCEPTION 'Selected subject was not found.';
  END IF;
  IF v_subject_name !~* 'jss\s*1\s*[-–]?\s*2' OR v_subject_name !~* 'english' THEN
    RAISE EXCEPTION 'This deletion is restricted to the JSS 1–2 English subject bank.';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.teacher_subjects
    WHERE teacher_id=auth.uid() AND subject_id=p_subject_id
  ) THEN
    RAISE EXCEPTION 'You are not assigned to this subject.';
  END IF;

  UPDATE public.questions q
  SET is_active=false
  WHERE (q.subject_id=p_subject_id OR
         (q.subject_id IS NULL AND lower(trim(q.subject))=lower(trim(v_subject_name)))
        )
    AND lower(trim(coalesce(q.question_type,'')))='theory'
    AND EXISTS (SELECT 1 FROM public.exam_questions eq WHERE eq.question_id=q.id);
  GET DIAGNOSTICS v_preserved = ROW_COUNT;

  DELETE FROM public.question_answer_keys k
  USING public.questions q
  WHERE k.question_id=q.id
    AND (q.subject_id=p_subject_id OR
         (q.subject_id IS NULL AND lower(trim(q.subject))=lower(trim(v_subject_name)))
        )
    AND lower(trim(coalesce(q.question_type,'')))='theory'
    AND NOT EXISTS (SELECT 1 FROM public.exam_questions eq WHERE eq.question_id=q.id);

  DELETE FROM public.questions q
  WHERE (q.subject_id=p_subject_id OR
         (q.subject_id IS NULL AND lower(trim(q.subject))=lower(trim(v_subject_name)))
        )
    AND lower(trim(coalesce(q.question_type,'')))='theory'
    AND NOT EXISTS (SELECT 1 FROM public.exam_questions eq WHERE eq.question_id=q.id);
  GET DIAGNOSTICS v_deleted = ROW_COUNT;

  RETURN jsonb_build_object(
    'deleted',v_deleted,
    'preserved_for_exam_history',v_preserved,
    'objective_questions_changed',0
  );
END;
$$;

REVOKE ALL ON FUNCTION public.cbt_teacher_delete_theory_questions(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.cbt_teacher_delete_theory_questions(uuid) TO authenticated;
NOTIFY pgrst, 'reload schema';
COMMIT;
