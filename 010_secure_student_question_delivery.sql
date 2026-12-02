-- Genii Smart Academy CBT — Migration 010
-- Secure question delivery: question selection and submission creation happen in Postgres.
-- Students receive question content only; difficulty and answer keys stay server-side.
-- Additive migration: does not delete or rewrite existing accounts, questions, exams, or results.

BEGIN;

-- Remove any student-readable SELECT policy on the question bank. Teachers/admins
-- retain their existing management access through this replacement policy.
DO $$
DECLARE p record;
BEGIN
  FOR p IN
    SELECT policyname
    FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'questions'
      AND cmd IN ('SELECT', 'ALL')
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS %I ON public.questions', p.policyname);
  END LOOP;
END $$;

CREATE POLICY questions_read_admin_teacher_only
ON public.questions
FOR SELECT TO authenticated
USING (
  public.current_user_role() = 'admin'
  OR EXISTS (
    SELECT 1
    FROM public.teacher_subjects ts
    WHERE ts.teacher_id = auth.uid()
      AND (
        ts.subject_id = questions.subject_id
        OR EXISTS (
          SELECT 1 FROM public.subjects su
          WHERE su.id = ts.subject_id
            AND lower(trim(su.subject_name)) = lower(trim(questions.subject))
        )
      )
  )
);

-- Students must not create submissions directly, because that would let the
-- browser choose question IDs. The SECURITY DEFINER start RPC below performs
-- the insert after selecting the question set itself.
DROP POLICY IF EXISTS phase3v2_submissions_student_insert ON public.submissions;
CREATE POLICY phase3v2_submissions_student_insert
ON public.submissions
FOR INSERT TO authenticated
WITH CHECK (public.current_user_role() <> 'student');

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
  WHERE eq.exam_id = p_exam_id;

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
      AND q.question_type IN ('mcq', 'fill_gap');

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
       WHERE eq.exam_id = p_exam_id AND q.question_type IN ('mcq', 'fill_gap') AND q.difficulty = 'easy'
       ORDER BY random()
       LIMIT COALESCE(v_exam.easy_count, 0))
      UNION ALL
      (SELECT q.id
       FROM public.exam_questions eq
       JOIN public.questions q ON q.id = eq.question_id
       WHERE eq.exam_id = p_exam_id AND q.question_type IN ('mcq', 'fill_gap') AND q.difficulty = 'medium'
       ORDER BY random()
       LIMIT COALESCE(v_exam.medium_count, 0))
      UNION ALL
      (SELECT q.id
       FROM public.exam_questions eq
       JOIN public.questions q ON q.id = eq.question_id
       WHERE eq.exam_id = p_exam_id AND q.question_type IN ('mcq', 'fill_gap') AND q.difficulty = 'difficult'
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
      WHERE eq.exam_id = p_exam_id AND q.question_type = 'theory'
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

-- Ensure a late submit cannot smuggle unsaved answers in after the server deadline.
-- This trigger is deliberately named to run before the objective auto-mark trigger.
CREATE OR REPLACE FUNCTION public.cbt_guard_expired_student_answers()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF auth.uid() = OLD.student_id
     AND public.current_user_role() = 'student'
     AND OLD.deadline_at IS NOT NULL
     AND OLD.deadline_at <= clock_timestamp()
     AND (NEW.answers IS DISTINCT FROM OLD.answers
          OR NEW.answers_log IS DISTINCT FROM OLD.answers_log) THEN
    IF NEW.status = 'submitted' THEN
      NEW.answers := OLD.answers;
      NEW.answers_log := OLD.answers_log;
    ELSE
      RAISE EXCEPTION 'The examination time has expired; submit the answers already saved.';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS a0_cbt_guard_expired_student_answers ON public.submissions;
CREATE TRIGGER a0_cbt_guard_expired_student_answers
BEFORE UPDATE OF answers, answers_log, status ON public.submissions
FOR EACH ROW EXECUTE FUNCTION public.cbt_guard_expired_student_answers();

-- Retain the Phase 3 immutable-field protection even when the trusted objective
-- auto-mark trigger runs. Only the auto-mark trigger may change score/result fields.
CREATE OR REPLACE FUNCTION public.phase3v2_protect_submission()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_auto_marking boolean := COALESCE(current_setting('app.cbt_auto_marking', true) = 'on', false);
BEGIN
  IF auth.uid() = OLD.student_id AND public.current_user_role() = 'student' THEN
    IF OLD.status <> 'in_progress'
       OR NEW.id IS DISTINCT FROM OLD.id
       OR NEW.student_id IS DISTINCT FROM OLD.student_id
       OR NEW.exam_id IS DISTINCT FROM OLD.exam_id
       OR NEW.student_name IS DISTINCT FROM OLD.student_name
       OR NEW.subject IS DISTINCT FROM OLD.subject
       OR NEW.created_at IS DISTINCT FROM OLD.created_at
       OR NEW.question_order IS DISTINCT FROM OLD.question_order
       OR NEW.started_at IS DISTINCT FROM OLD.started_at
       OR NEW.deadline_at IS DISTINCT FROM OLD.deadline_at
       OR NEW.status NOT IN ('in_progress', 'submitted') THEN
      RAISE EXCEPTION 'Students may only save answers or submit their own active examination.';
    END IF;

    IF NOT v_auto_marking AND (
         NEW.score IS DISTINCT FROM OLD.score
         OR NEW.total_score IS DISTINCT FROM OLD.total_score
         OR NEW.max_score IS DISTINCT FROM OLD.max_score
         OR NEW.percentage IS DISTINCT FROM OLD.percentage
         OR NEW.is_graded IS DISTINCT FROM OLD.is_graded
         OR NEW.graded_by IS DISTINCT FROM OLD.graded_by
         OR NEW.graded_at IS DISTINCT FROM OLD.graded_at
         OR NEW.teacher_feedback IS DISTINCT FROM OLD.teacher_feedback
         OR NEW.result_published IS DISTINCT FROM OLD.result_published
       ) THEN
      RAISE EXCEPTION 'Students cannot change marks or result fields.';
    END IF;

    IF NEW.status = 'submitted' THEN
      NEW.submitted_at := clock_timestamp();
    ELSE
      NEW.submitted_at := OLD.submitted_at;
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_student_submission_questions(p_submission_id bigint)
RETURNS TABLE (
  id bigint,
  question_text text,
  question_type text,
  options jsonb
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_order jsonb;
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() <> 'student' THEN
    RAISE EXCEPTION 'Not authorized.';
  END IF;

  SELECT s.question_order INTO v_order
  FROM public.submissions s
  WHERE s.id = p_submission_id
    AND s.student_id = auth.uid()
    AND (
      s.status = 'in_progress'
      OR s.result_published = true
    );

  IF NOT FOUND THEN
    RAISE EXCEPTION 'This examination script is not available.';
  END IF;

  RETURN QUERY
  SELECT q.id, q.question_text, q.question_type, q.options
  FROM jsonb_array_elements_text(COALESCE(v_order, '[]'::jsonb))
       WITH ORDINALITY AS selected(question_id, ordinality)
  JOIN public.questions q ON q.id = selected.question_id::bigint
  ORDER BY selected.ordinality;
END;
$$;

REVOKE ALL ON FUNCTION public.start_student_exam(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_student_submission_questions(bigint) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.cbt_guard_expired_student_answers() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.phase3v2_protect_submission() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.start_student_exam(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_student_submission_questions(bigint) TO authenticated;

COMMENT ON FUNCTION public.start_student_exam(uuid) IS
  'Selects exam questions on the server using difficulty settings, creates the student submission with a server deadline, and returns question content without difficulty or answer keys.';
COMMENT ON FUNCTION public.get_student_submission_questions(bigint) IS
  'Returns question content without difficulty only to the owning student during an active attempt or after result publication.';
COMMENT ON FUNCTION public.cbt_guard_expired_student_answers() IS
  'Prevents answers that were not saved before the server deadline from being submitted after time expires.';

NOTIFY pgrst, 'reload schema';

COMMIT;
