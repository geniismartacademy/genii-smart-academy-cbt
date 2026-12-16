-- Genii Smart Academy CBT: per-exam student deselection control for teachers and admins.
-- Run once in the CBT Supabase project. Safe to re-run.
BEGIN;

CREATE TABLE IF NOT EXISTS public.cbt_exam_student_exclusions (
  exam_id uuid NOT NULL REFERENCES public.exams(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (exam_id, student_id)
);
CREATE INDEX IF NOT EXISTS cbt_exam_student_exclusions_student_idx
  ON public.cbt_exam_student_exclusions(student_id, exam_id);
ALTER TABLE public.cbt_exam_student_exclusions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS cbt_exam_exclusions_student_read_own ON public.cbt_exam_student_exclusions;
CREATE POLICY cbt_exam_exclusions_student_read_own
  ON public.cbt_exam_student_exclusions FOR SELECT TO authenticated
  USING (public.current_user_role() = 'student' AND student_id = auth.uid());
DROP POLICY IF EXISTS cbt_exam_exclusions_teacher_read_own ON public.cbt_exam_student_exclusions;
CREATE POLICY cbt_exam_exclusions_teacher_read_own
  ON public.cbt_exam_student_exclusions FOR SELECT TO authenticated
  USING (public.current_user_role() = 'teacher' AND EXISTS (
    SELECT 1 FROM public.exams e WHERE e.id = exam_id AND e.created_by = auth.uid()
  ));
DROP POLICY IF EXISTS cbt_exam_exclusions_admin_read ON public.cbt_exam_student_exclusions;
CREATE POLICY cbt_exam_exclusions_admin_read
  ON public.cbt_exam_student_exclusions FOR SELECT TO authenticated
  USING (public.current_user_role() = 'admin');
GRANT SELECT ON public.cbt_exam_student_exclusions TO authenticated;
REVOKE INSERT, UPDATE, DELETE ON public.cbt_exam_student_exclusions FROM authenticated;

-- Return only active students assigned to the exam subject. Teachers must own
-- the exam and be assigned to its subject; administrators can manage any exam.
CREATE OR REPLACE FUNCTION public.cbt_exam_student_roster(p_exam_id uuid)
RETURNS TABLE(student_id uuid, full_name text, login_id text, class_name text)
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE v_subject_id uuid; v_is_targeted boolean;
BEGIN
  IF auth.uid() IS NULL OR COALESCE(public.current_user_role(), '') NOT IN ('teacher','admin') THEN
    RAISE EXCEPTION 'Only an authenticated teacher or administrator can manage examination access.';
  END IF;
  SELECT e.subject_id, COALESCE(e.is_targeted_retake, false) INTO v_subject_id, v_is_targeted FROM public.exams e WHERE e.id = p_exam_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'Examination not found.'; END IF;
  IF public.current_user_role() = 'teacher' AND NOT EXISTS (
    SELECT 1 FROM public.exams e
    JOIN public.teacher_subjects ts ON ts.subject_id = e.subject_id AND ts.teacher_id = auth.uid()
    WHERE e.id = p_exam_id AND e.created_by = auth.uid()
  ) THEN
    RAISE EXCEPTION 'You can manage access only for examinations you created and subjects assigned to you.';
  END IF;
  RETURN QUERY
    SELECT DISTINCT p.id, p.full_name, p.login_id, c.class_name
    FROM public.student_subjects ss
    JOIN public.profiles p ON p.id = ss.student_id AND p.role = 'student' AND p.is_active = true
    LEFT JOIN public.classes c ON c.id = p.class_id
    WHERE ss.subject_id = v_subject_id
      AND (NOT v_is_targeted OR EXISTS (SELECT 1 FROM public.exam_retake_access ra WHERE ra.exam_id = p_exam_id AND ra.student_id = p.id))
    ORDER BY p.full_name;
END;
$$;
REVOKE ALL ON FUNCTION public.cbt_exam_student_roster(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.cbt_exam_student_roster(uuid) TO authenticated;

-- Save the excluded list atomically. An empty list means everyone assigned to
-- the subject remains eligible. This never changes subject assignments.
CREATE OR REPLACE FUNCTION public.teacher_set_exam_student_exclusions(
  p_exam_id uuid,
  p_excluded_student_ids uuid[]
) RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE v_count integer; v_subject_id uuid; v_is_targeted boolean;
BEGIN
  IF auth.uid() IS NULL OR COALESCE(public.current_user_role(), '') NOT IN ('teacher','admin') THEN
    RAISE EXCEPTION 'Only a teacher or administrator can change examination student access.';
  END IF;
  SELECT e.subject_id, COALESCE(e.is_targeted_retake, false) INTO v_subject_id, v_is_targeted FROM public.exams e WHERE e.id = p_exam_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'Examination not found.'; END IF;
  IF public.current_user_role() = 'teacher' AND NOT EXISTS (
    SELECT 1 FROM public.exams e
    JOIN public.teacher_subjects ts ON ts.subject_id = e.subject_id AND ts.teacher_id = auth.uid()
    WHERE e.id = p_exam_id AND e.created_by = auth.uid()
  ) THEN
    RAISE EXCEPTION 'You can change access only for examinations you created and subjects assigned to you.';
  END IF;
  IF EXISTS (
    SELECT 1 FROM unnest(COALESCE(p_excluded_student_ids, ARRAY[]::uuid[])) AS x(student_id)
    WHERE NOT EXISTS (
      SELECT 1 FROM public.student_subjects ss
      JOIN public.profiles p ON p.id = ss.student_id
      WHERE ss.subject_id = v_subject_id AND ss.student_id = x.student_id
        AND p.role = 'student' AND p.is_active = true
        AND (NOT v_is_targeted OR EXISTS (SELECT 1 FROM public.exam_retake_access ra WHERE ra.exam_id = p_exam_id AND ra.student_id = p.id))
    )
  ) THEN
    RAISE EXCEPTION 'One or more selected students are not active students assigned to this examination subject.';
  END IF;
  DELETE FROM public.cbt_exam_student_exclusions WHERE exam_id = p_exam_id;
  INSERT INTO public.cbt_exam_student_exclusions(exam_id, student_id)
  SELECT p_exam_id, x.student_id
  FROM (SELECT DISTINCT student_id FROM unnest(COALESCE(p_excluded_student_ids, ARRAY[]::uuid[])) AS ids(student_id)) x;
  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count;
END;
$$;
REVOKE ALL ON FUNCTION public.teacher_set_exam_student_exclusions(uuid, uuid[]) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.teacher_set_exam_student_exclusions(uuid, uuid[]) TO authenticated;

-- Database-level guard: a student cannot bypass the dashboard by calling the
-- start RPC or inserting a submission for an excluded examination.
CREATE OR REPLACE FUNCTION public.cbt_reject_excluded_exam_attempt()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM public.cbt_exam_student_exclusions x
    WHERE x.exam_id = NEW.exam_id AND x.student_id = NEW.student_id
  ) THEN
    RAISE EXCEPTION 'This examination is not available to your student account. Please contact your teacher.';
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS cbt_reject_excluded_exam_attempt ON public.submissions;
CREATE TRIGGER cbt_reject_excluded_exam_attempt
  BEFORE INSERT ON public.submissions
  FOR EACH ROW EXECUTE FUNCTION public.cbt_reject_excluded_exam_attempt();

-- Also prevent a previously-started, still-in-progress excluded attempt from
-- being resumed through the question-delivery RPC. Submitted scripts/results
-- remain available for normal result review and are not deleted.
CREATE OR REPLACE FUNCTION public.get_student_submission_questions(p_submission_id bigint)
RETURNS TABLE(id bigint, question_text text, question_type text, options jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE v_order jsonb;
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() <> 'student' THEN
    RAISE EXCEPTION 'Not authorized.';
  END IF;
  SELECT s.question_order INTO v_order
  FROM public.submissions s
  WHERE s.id = p_submission_id AND s.student_id = auth.uid()
    AND (s.status = 'in_progress' OR s.result_published = true)
    AND NOT (
      s.status = 'in_progress' AND EXISTS (
        SELECT 1 FROM public.cbt_exam_student_exclusions x
        WHERE x.exam_id = s.exam_id AND x.student_id = auth.uid()
      )
    );
  IF NOT FOUND THEN RAISE EXCEPTION 'This examination script is not available.'; END IF;
  RETURN QUERY
    SELECT q.id, q.question_text, q.question_type, q.options
    FROM jsonb_array_elements_text(COALESCE(v_order, '[]'::jsonb))
      WITH ORDINALITY AS selected(question_id, ordinality)
    JOIN public.questions q ON q.id = selected.question_id::bigint
    ORDER BY selected.ordinality;
END;
$$;
REVOKE ALL ON FUNCTION public.get_student_submission_questions(bigint) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_student_submission_questions(bigint) TO authenticated;

COMMENT ON TABLE public.cbt_exam_student_exclusions IS
  'Students excluded from a specific examination only; subject assignments, other exams, attempts and results are preserved.';
NOTIFY pgrst, 'reload schema';
COMMIT;
