-- Genii Smart Academy CBT: secure report eligibility for one selected student.
-- Run after SQL 020/025 and the existing student exam-access migrations.
BEGIN;
CREATE OR REPLACE FUNCTION public.get_student_report_visible_exams(p_student_id uuid)
RETURNS TABLE (
  id uuid,
  title text,
  subject_id uuid,
  status text,
  starts_at timestamptz,
  ends_at timestamptz,
  subject_name text,
  is_targeted_retake boolean
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF auth.uid() IS NULL OR COALESCE(public.current_user_role(), '') <> 'admin' THEN
    RAISE EXCEPTION 'Only an authenticated administrator can generate a student parent report.';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.id = p_student_id AND p.role = 'student'
  ) THEN
    RAISE EXCEPTION 'The selected student account was not found.';
  END IF;
  RETURN QUERY
  SELECT e.id, e.title::text, e.subject_id, e.status::text,
         e.starts_at, e.ends_at, su.subject_name::text,
         COALESCE(e.is_targeted_retake, false)
  FROM public.exams e
  JOIN public.subjects su ON su.id = e.subject_id
  WHERE e.status = 'published'
    AND NOT EXISTS (
      SELECT 1 FROM public.cbt_exam_student_exclusions x
      WHERE x.exam_id = e.id AND x.student_id = p_student_id
    )
    AND (
      (COALESCE(e.is_targeted_retake, false) = false AND EXISTS (
        SELECT 1 FROM public.student_subjects ss
        WHERE ss.student_id = p_student_id AND ss.subject_id = e.subject_id
      ))
      OR
      (COALESCE(e.is_targeted_retake, false) = true AND EXISTS (
        SELECT 1 FROM public.exam_retake_access ra
        WHERE ra.exam_id = e.id AND ra.student_id = p_student_id
      ))
    );
END;
$$;
REVOKE ALL ON FUNCTION public.get_student_report_visible_exams(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_student_report_visible_exams(uuid) TO authenticated;
NOTIFY pgrst, 'reload schema';
COMMIT;
