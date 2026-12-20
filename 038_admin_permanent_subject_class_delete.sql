-- Genii Smart Academy CBT — SQL 038
-- Permanently remove mistakenly created subjects/classes only when unused.
-- Existing questions, examinations, student records and timetable history are protected.
BEGIN;

CREATE OR REPLACE FUNCTION public.cbt_admin_permanently_delete_subject(p_subject_id uuid)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=public,pg_temp AS $$
DECLARE
  v_name text;
  v_questions integer;
  v_exams integer;
  v_timetable integer;
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() IS DISTINCT FROM 'admin' THEN
    RAISE EXCEPTION 'Only a signed-in administrator can permanently delete a subject.';
  END IF;
  SELECT subject_name INTO v_name FROM public.subjects WHERE id=p_subject_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Subject not found.'; END IF;

  SELECT count(*) INTO v_questions FROM public.questions
   WHERE subject_id=p_subject_id OR (subject_id IS NULL AND lower(trim(subject))=lower(trim(v_name)));
  SELECT count(*) INTO v_exams FROM public.exams WHERE subject_id=p_subject_id;
  SELECT count(*) INTO v_timetable FROM public.cbt_exam_timetable WHERE subject_id=p_subject_id;
  IF v_questions>0 OR v_exams>0 OR v_timetable>0 THEN
    RAISE EXCEPTION 'Subject cannot be permanently deleted because it is in use: % question(s), % examination(s), % timetable record(s). Delete or safely resolve those records first, or archive the subject.', v_questions, v_exams, v_timetable;
  END IF;

  DELETE FROM public.teacher_subjects WHERE subject_id=p_subject_id;
  DELETE FROM public.student_subjects WHERE subject_id=p_subject_id;
  DELETE FROM public.subjects WHERE id=p_subject_id;
  RETURN jsonb_build_object('deleted',true,'subject_name',v_name,'message',format('Subject "%s" was permanently deleted.',v_name));
END;
$$;

CREATE OR REPLACE FUNCTION public.cbt_admin_permanently_delete_class(p_class_id uuid)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=public,pg_temp AS $$
DECLARE
  v_name text;
  v_students integer;
  v_exams integer;
  v_timetable integer;
  v_subject_links integer;
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() IS DISTINCT FROM 'admin' THEN
    RAISE EXCEPTION 'Only a signed-in administrator can permanently delete a class.';
  END IF;
  SELECT class_name INTO v_name FROM public.classes WHERE id=p_class_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Class not found.'; END IF;

  SELECT count(*) INTO v_students FROM public.profiles WHERE class_id=p_class_id;
  SELECT count(*) INTO v_exams FROM public.exams WHERE class_id=p_class_id;
  SELECT count(*) INTO v_timetable FROM public.cbt_exam_timetable WHERE class_id=p_class_id;
  SELECT count(*) INTO v_subject_links FROM public.student_subjects WHERE class_id=p_class_id;
  IF v_students>0 OR v_exams>0 OR v_timetable>0 OR v_subject_links>0 THEN
    RAISE EXCEPTION 'Class cannot be permanently deleted because it is in use: % account(s), % examination(s), % timetable record(s), % student-subject assignment(s). Move or resolve those records first, or archive the class.', v_students, v_exams, v_timetable, v_subject_links;
  END IF;

  DELETE FROM public.classes WHERE id=p_class_id;
  RETURN jsonb_build_object('deleted',true,'class_name',v_name,'message',format('Class "%s" was permanently deleted.',v_name));
END;
$$;

REVOKE ALL ON FUNCTION public.cbt_admin_permanently_delete_subject(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.cbt_admin_permanently_delete_class(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.cbt_admin_permanently_delete_subject(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cbt_admin_permanently_delete_class(uuid) TO authenticated;

COMMIT;
