-- Genii Smart Academy CBT — Migration 012: individual question-bank management
-- Additive and data-preserving. Run after migration 010.
BEGIN;

ALTER TABLE public.questions ADD COLUMN IF NOT EXISTS is_active boolean NOT NULL DEFAULT true;
CREATE INDEX IF NOT EXISTS questions_subject_active_idx ON public.questions(subject_id, is_active);

-- Prevent edits to question content once any student has attempted an exam containing it.
-- Status changes (is_active) remain allowed so teachers can retire a question safely.
CREATE OR REPLACE FUNCTION public.cbt_guard_question_bank_history()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path=public, pg_temp AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    IF EXISTS (SELECT 1 FROM public.exam_questions eq WHERE eq.question_id=OLD.id) THEN
      RAISE EXCEPTION 'This question is attached to an examination. Disable it instead of deleting it.';
    END IF;
    RETURN OLD;
  END IF;
  IF (NEW.question_text IS DISTINCT FROM OLD.question_text
      OR NEW.question_type IS DISTINCT FROM OLD.question_type
      OR NEW.difficulty IS DISTINCT FROM OLD.difficulty
      OR NEW.options IS DISTINCT FROM OLD.options
      OR NEW.subject_id IS DISTINCT FROM OLD.subject_id
      OR NEW.subject IS DISTINCT FROM OLD.subject)
     AND EXISTS (
       SELECT 1 FROM public.exam_questions eq
       JOIN public.submissions s ON s.exam_id=eq.exam_id
       WHERE eq.question_id=OLD.id
     ) THEN
    RAISE EXCEPTION 'This question has been used in an attempted examination. Its content is locked to protect historical results; disable it instead.';
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS cbt_guard_question_bank_history ON public.questions;
CREATE TRIGGER cbt_guard_question_bank_history
BEFORE UPDATE OR DELETE ON public.questions
FOR EACH ROW EXECUTE FUNCTION public.cbt_guard_question_bank_history();

-- Keep answer keys immutable once the question has appeared in an attempted exam.
CREATE OR REPLACE FUNCTION public.cbt_guard_answer_key_history()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path=public, pg_temp AS $$
DECLARE
  v_old_question_id bigint;
  v_new_question_id bigint;
BEGIN
  IF TG_OP IN ('UPDATE','DELETE') THEN v_old_question_id := OLD.question_id; END IF;
  IF TG_OP IN ('INSERT','UPDATE') THEN v_new_question_id := NEW.question_id; END IF;
  IF EXISTS (
    SELECT 1 FROM public.exam_questions eq
    JOIN public.submissions s ON s.exam_id=eq.exam_id
    WHERE eq.question_id = v_old_question_id OR eq.question_id = v_new_question_id
  ) THEN
    RAISE EXCEPTION 'This answer key belongs to a question used in an attempted examination and cannot be added, changed or deleted.';
  END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END;
$$;
DROP TRIGGER IF EXISTS cbt_guard_answer_key_history ON public.question_answer_keys;
CREATE TRIGGER cbt_guard_answer_key_history
BEFORE INSERT OR UPDATE OR DELETE ON public.question_answer_keys
FOR EACH ROW EXECUTE FUNCTION public.cbt_guard_answer_key_history();

-- Keep legacy question rows (subject name populated, subject_id NULL) manageable
-- by teachers assigned to the matching subject.
DROP POLICY IF EXISTS question_answer_keys_teacher_admin_all ON public.question_answer_keys;
CREATE POLICY question_answer_keys_teacher_admin_all ON public.question_answer_keys
  FOR ALL TO authenticated
  USING (
    public.current_user_role() = 'admin' OR EXISTS (
      SELECT 1 FROM public.questions q
      JOIN public.teacher_subjects ts ON ts.teacher_id=auth.uid()
      JOIN public.subjects su ON su.id=ts.subject_id
      WHERE q.id=question_answer_keys.question_id
        AND (q.subject_id=ts.subject_id OR lower(trim(q.subject))=lower(trim(su.subject_name)))
    )
  )
  WITH CHECK (
    public.current_user_role() = 'admin' OR EXISTS (
      SELECT 1 FROM public.questions q
      JOIN public.teacher_subjects ts ON ts.teacher_id=auth.uid()
      JOIN public.subjects su ON su.id=ts.subject_id
      WHERE q.id=question_answer_keys.question_id
        AND (q.subject_id=ts.subject_id OR lower(trim(q.subject))=lower(trim(su.subject_name)))
    )
  );

CREATE OR REPLACE FUNCTION public.start_student_exam(p_exam_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_exam record;
  v_pool_count integer;
  v_required integer;
  v_easy_available integer;
  v_medium_available integer;
  v_difficult_available integer;
  v_order jsonb;
  v_submission public.submissions%ROWTYPE;
  v_questions jsonb;
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() <> 'student' THEN
    RAISE EXCEPTION 'Only an active student can start an examination.';
  END IF;

  -- Serialize starts for this student/exam pair so two simultaneous requests
  -- cannot create duplicate attempts.
  PERFORM pg_advisory_xact_lock(hashtext(auth.uid()::text || ':' || p_exam_id::text));
  IF EXISTS (
    SELECT 1 FROM public.submissions s
    WHERE s.student_id = auth.uid() AND s.exam_id = p_exam_id
  ) THEN
    RAISE EXCEPTION 'You have already started or submitted this examination. Resume your existing attempt if it is still in progress.';
  END IF;

  SELECT e.*, su.subject_name, p.full_name
    INTO v_exam
  FROM public.exams e
  JOIN public.subjects su ON su.id = e.subject_id
  JOIN public.profiles p ON p.id = auth.uid() AND p.is_active = true
  JOIN public.student_subjects ss
    ON ss.student_id = p.id
   AND ss.subject_id = e.subject_id
   AND ss.class_id = e.class_id
  WHERE e.id = p_exam_id
    AND e.status = 'published'
    AND p.class_id = e.class_id
    AND (e.starts_at IS NULL OR e.starts_at <= clock_timestamp())
    AND (e.ends_at IS NULL OR e.ends_at >= clock_timestamp());

  IF NOT FOUND THEN
    RAISE EXCEPTION 'This examination is not available to this student.';
  END IF;

  SELECT count(*) INTO v_pool_count
  FROM public.exam_questions eq
  JOIN public.questions q ON q.id = eq.question_id
  WHERE eq.exam_id = p_exam_id AND COALESCE(q.is_active, true) = true;

  IF v_pool_count < 1 THEN
    RAISE EXCEPTION 'The teacher has not added questions to this examination.';
  END IF;

  v_required := COALESCE(v_exam.question_limit, v_pool_count);
  IF v_required < 1 OR v_required > v_pool_count THEN
    RAISE EXCEPTION 'The examination question count is not valid. Please contact your teacher.';
  END IF;

  IF v_exam.exam_type = 'objective' THEN
    IF COALESCE(v_exam.easy_count, 0) + COALESCE(v_exam.medium_count, 0)
       + COALESCE(v_exam.difficult_count, 0) <> v_required THEN
      RAISE EXCEPTION 'The examination difficulty settings do not add up to the question count.';
    END IF;

    SELECT count(*) FILTER (WHERE q.difficulty = 'easy'),
           count(*) FILTER (WHERE q.difficulty = 'medium'),
           count(*) FILTER (WHERE q.difficulty = 'difficult')
      INTO v_easy_available, v_medium_available, v_difficult_available
    FROM public.exam_questions eq
    JOIN public.questions q ON q.id = eq.question_id
    WHERE eq.exam_id = p_exam_id
      AND q.question_type IN ('mcq', 'fill_gap')
      AND COALESCE(q.is_active, true) = true;

    IF v_easy_available < COALESCE(v_exam.easy_count, 0)
       OR v_medium_available < COALESCE(v_exam.medium_count, 0)
       OR v_difficult_available < COALESCE(v_exam.difficult_count, 0) THEN
      RAISE EXCEPTION 'The question pool no longer contains enough questions for the examination difficulty settings.';
    END IF;

    SELECT COALESCE(jsonb_agg(to_jsonb(chosen.id) ORDER BY random()), '[]'::jsonb)
      INTO v_order
    FROM (
      (SELECT q.id
       FROM public.exam_questions eq
       JOIN public.questions q ON q.id = eq.question_id
       WHERE eq.exam_id = p_exam_id AND q.question_type IN ('mcq', 'fill_gap') AND q.difficulty = 'easy' AND COALESCE(q.is_active, true) = true
       ORDER BY random()
       LIMIT COALESCE(v_exam.easy_count, 0))
      UNION ALL
      (SELECT q.id
       FROM public.exam_questions eq
       JOIN public.questions q ON q.id = eq.question_id
       WHERE eq.exam_id = p_exam_id AND q.question_type IN ('mcq', 'fill_gap') AND q.difficulty = 'medium' AND COALESCE(q.is_active, true) = true
       ORDER BY random()
       LIMIT COALESCE(v_exam.medium_count, 0))
      UNION ALL
      (SELECT q.id
       FROM public.exam_questions eq
       JOIN public.questions q ON q.id = eq.question_id
       WHERE eq.exam_id = p_exam_id AND q.question_type IN ('mcq', 'fill_gap') AND q.difficulty = 'difficult' AND COALESCE(q.is_active, true) = true
       ORDER BY random()
       LIMIT COALESCE(v_exam.difficult_count, 0))
    ) AS chosen;
  ELSE
    SELECT COALESCE(jsonb_agg(to_jsonb(chosen.id) ORDER BY random()), '[]'::jsonb)
      INTO v_order
    FROM (
      SELECT q.id
      FROM public.exam_questions eq
      JOIN public.questions q ON q.id = eq.question_id
      WHERE eq.exam_id = p_exam_id AND q.question_type = 'theory' AND COALESCE(q.is_active, true) = true
      ORDER BY random()
      LIMIT v_required
    ) AS chosen;
  END IF;

  IF jsonb_array_length(COALESCE(v_order, '[]'::jsonb)) <> v_required THEN
    RAISE EXCEPTION 'The examination questions could not be selected. Please contact your teacher.';
  END IF;

  -- The existing Phase 3 BEFORE INSERT trigger sets the trusted name, subject,
  -- start time, deadline, status and initial answer objects.
  INSERT INTO public.submissions (
    student_id, exam_id, question_order, answers, answers_log, status
  ) VALUES (
    auth.uid(), p_exam_id, v_order, '{}'::jsonb, '{}'::jsonb, 'in_progress'
  )
  RETURNING * INTO v_submission;

  SELECT COALESCE(
    jsonb_agg(
      jsonb_build_object(
        'id', q.id,
        'question_text', q.question_text,
        'question_type', q.question_type,
        'options', q.options
      ) ORDER BY selected.ordinality
    ),
    '[]'::jsonb
  ) INTO v_questions
  FROM jsonb_array_elements_text(v_submission.question_order)
       WITH ORDINALITY AS selected(question_id, ordinality)
  JOIN public.questions q ON q.id = selected.question_id::bigint;

  RETURN jsonb_build_object(
    'submission', to_jsonb(v_submission),
    'questions', v_questions
  );
END;
$$;


REVOKE ALL ON FUNCTION public.cbt_guard_question_bank_history() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.cbt_guard_answer_key_history() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.start_student_exam(uuid) TO authenticated;
NOTIFY pgrst, 'reload schema';
COMMIT;
