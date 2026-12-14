-- Genii-Smart Academy CBT: private retakes for teacher-selected students.
-- Additive: preserves original exams, submissions, answers, scores and marks.
BEGIN;

ALTER TABLE public.exams
  ADD COLUMN IF NOT EXISTS is_targeted_retake boolean NOT NULL DEFAULT false;

CREATE TABLE IF NOT EXISTS public.exam_retake_access (
  exam_id uuid NOT NULL REFERENCES public.exams(id) ON DELETE CASCADE,
  source_exam_id uuid NOT NULL REFERENCES public.exams(id) ON DELETE RESTRICT,
  student_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  granted_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (exam_id, student_id)
);

CREATE INDEX IF NOT EXISTS exam_retake_access_student_idx
  ON public.exam_retake_access(student_id, exam_id);

ALTER TABLE public.exam_retake_access ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS exam_retake_access_student_read ON public.exam_retake_access;
CREATE POLICY exam_retake_access_student_read
ON public.exam_retake_access FOR SELECT TO authenticated
USING (student_id = auth.uid());

DROP POLICY IF EXISTS exam_retake_access_teacher_read ON public.exam_retake_access;
CREATE POLICY exam_retake_access_teacher_read
ON public.exam_retake_access FOR SELECT TO authenticated
USING (
  public.current_user_role() = 'admin'
  OR EXISTS (SELECT 1 FROM public.exams e WHERE e.id = exam_retake_access.exam_id AND e.created_by = auth.uid())
);

DROP POLICY IF EXISTS exam_retake_access_teacher_insert ON public.exam_retake_access;
CREATE POLICY exam_retake_access_teacher_insert
ON public.exam_retake_access FOR INSERT TO authenticated
WITH CHECK (
  granted_by = auth.uid()
  AND EXISTS (
    SELECT 1 FROM public.exams e
    WHERE e.id = exam_retake_access.exam_id
      AND e.created_by = auth.uid()
      AND COALESCE(e.is_targeted_retake, false) = true
      AND e.subject_id IS NOT NULL
  )
  AND EXISTS (
    SELECT 1 FROM public.exams source
    WHERE source.id = exam_retake_access.source_exam_id
      AND source.created_by = auth.uid()
  )
  AND EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.id = exam_retake_access.student_id
      AND p.is_active = true
  )
);

DROP POLICY IF EXISTS exam_retake_access_teacher_delete ON public.exam_retake_access;
CREATE POLICY exam_retake_access_teacher_delete
ON public.exam_retake_access FOR DELETE TO authenticated
USING (
  EXISTS (SELECT 1 FROM public.exams e WHERE e.id = exam_retake_access.exam_id AND e.created_by = auth.uid())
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
  WHERE e.id = p_exam_id
    AND e.status = 'published'
    AND (e.starts_at IS NULL OR e.starts_at <= clock_timestamp())
    AND (e.ends_at IS NULL OR e.ends_at >= clock_timestamp())
    AND (
      (COALESCE(e.is_targeted_retake, false) = false AND EXISTS (
        SELECT 1 FROM public.student_subjects ss
        WHERE ss.student_id = p.id AND ss.subject_id = e.subject_id
      ))
      OR
      (COALESCE(e.is_targeted_retake, false) = true AND EXISTS (
        SELECT 1 FROM public.exam_retake_access ra
        WHERE ra.exam_id = e.id AND ra.student_id = p.id
      ))
    );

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

    -- First take as many questions as possible from each requested difficulty.
    -- Any remaining places are filled from other active objective questions in
    -- this exam's selected pool. Difficulty is a recommendation, not a blocker.
    WITH preferred AS (
      (SELECT q.id
       FROM public.exam_questions eq JOIN public.questions q ON q.id = eq.question_id
       WHERE eq.exam_id = p_exam_id AND q.question_type IN ('mcq', 'fill_gap')
         AND q.difficulty = 'easy' AND COALESCE(q.is_active, true) = true
       ORDER BY random() LIMIT COALESCE(v_exam.easy_count, 0))
      UNION ALL
      (SELECT q.id
       FROM public.exam_questions eq JOIN public.questions q ON q.id = eq.question_id
       WHERE eq.exam_id = p_exam_id AND q.question_type IN ('mcq', 'fill_gap')
         AND q.difficulty = 'medium' AND COALESCE(q.is_active, true) = true
       ORDER BY random() LIMIT COALESCE(v_exam.medium_count, 0))
      UNION ALL
      (SELECT q.id
       FROM public.exam_questions eq JOIN public.questions q ON q.id = eq.question_id
       WHERE eq.exam_id = p_exam_id AND q.question_type IN ('mcq', 'fill_gap')
         AND q.difficulty = 'difficult' AND COALESCE(q.is_active, true) = true
       ORDER BY random() LIMIT COALESCE(v_exam.difficult_count, 0))
    ), filled AS (
      SELECT id FROM preferred
      UNION ALL
      SELECT candidates.id
      FROM (
        SELECT q.id
        FROM public.exam_questions eq JOIN public.questions q ON q.id = eq.question_id
        WHERE eq.exam_id = p_exam_id
          AND q.question_type IN ('mcq', 'fill_gap')
          AND COALESCE(q.is_active, true) = true
          AND q.id NOT IN (SELECT id FROM preferred)
        ORDER BY random()
        LIMIT GREATEST(v_required - (SELECT count(*) FROM preferred), 0)
      ) AS candidates
    )
    SELECT COALESCE(jsonb_agg(to_jsonb(chosen.id) ORDER BY random()), '[]'::jsonb)
      INTO v_order FROM filled AS chosen;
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


GRANT SELECT, INSERT, DELETE ON public.exam_retake_access TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_student_exam(uuid) TO authenticated;
NOTIFY pgrst, 'reload schema';
COMMIT;
