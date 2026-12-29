-- GENII SMART ACADEMY CBT
-- SQL 044: Keep a student's own unfinished attempt visible so it can be resumed.
-- Published exams still require the normal subject/retake entitlement.
-- Explicit per-exam exclusions continue to block visibility and question delivery.
-- No exam, submission, answer, mark, assignment, or retake row is changed.

BEGIN;

CREATE OR REPLACE FUNCTION public.get_student_visible_exams()
RETURNS TABLE (
  id uuid,
  title text,
  created_at timestamptz,
  duration_minutes integer,
  instructions text,
  starts_at timestamptz,
  ends_at timestamptz,
  subject_id uuid,
  exam_type text,
  is_targeted_retake boolean,
  status text,
  subject_name text
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() <> 'student' THEN
    RAISE EXCEPTION 'Only an authenticated student can view available examinations.';
  END IF;

  RETURN QUERY
  SELECT
    e.id,
    e.title::text,
    e.created_at,
    e.duration_minutes::integer,
    e.instructions::text,
    e.starts_at,
    e.ends_at,
    e.subject_id,
    e.exam_type::text,
    COALESCE(e.is_targeted_retake, false),
    e.status::text,
    su.subject_name::text
  FROM public.exams e
  JOIN public.subjects su ON su.id = e.subject_id
  JOIN public.profiles p
    ON p.id = auth.uid()
   AND p.role = 'student'
   AND p.is_active = true
  WHERE NOT EXISTS (
    SELECT 1
    FROM public.cbt_exam_student_exclusions x
    WHERE x.exam_id = e.id
      AND x.student_id = auth.uid()
  )
  AND (
    -- New attempts: published and entitled by subject assignment or retake grant.
    (
      e.status = 'published'
      AND (
        (
          COALESCE(e.is_targeted_retake, false) = false
          AND EXISTS (
            SELECT 1
            FROM public.student_subjects ss
            WHERE ss.student_id = auth.uid()
              AND ss.subject_id = e.subject_id
          )
        )
        OR
        (
          COALESCE(e.is_targeted_retake, false) = true
          AND EXISTS (
            SELECT 1
            FROM public.exam_retake_access ra
            WHERE ra.exam_id = e.id
              AND ra.student_id = auth.uid()
          )
        )
      )
    )
    OR
    -- Existing unfinished attempts: allow the owner to find and resume them
    -- even if the exam was later disabled, its schedule ended, or assignment
    -- metadata changed. An explicit exclusion above still blocks access.
    EXISTS (
      SELECT 1
      FROM public.submissions s
      WHERE s.exam_id = e.id
        AND s.student_id = auth.uid()
        AND s.status = 'in_progress'
    )
  )
  ORDER BY e.created_at DESC NULLS LAST;
END;
$$;

REVOKE ALL ON FUNCTION public.get_student_visible_exams() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_student_visible_exams() TO authenticated;
NOTIFY pgrst, 'reload schema';
COMMIT;
