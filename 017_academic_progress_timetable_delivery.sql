-- Genii-Smart Academy: Priority 1-6 completion migration
-- Adds an examination timetable and auditable parent WhatsApp link-open history.
-- WhatsApp click-to-chat cannot confirm message delivery; events are deliberately
-- named whatsapp_link_opened and must never be reported as delivered.

CREATE TABLE IF NOT EXISTS public.cbt_exam_timetable (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  class_id uuid NOT NULL REFERENCES public.classes(id) ON DELETE CASCADE,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  exam_id uuid NULL REFERENCES public.exams(id) ON DELETE SET NULL,
  starts_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL,
  notes text,
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT cbt_exam_timetable_valid_range CHECK (ends_at > starts_at)
);
CREATE INDEX IF NOT EXISTS cbt_exam_timetable_class_start_idx ON public.cbt_exam_timetable(class_id, starts_at);
CREATE INDEX IF NOT EXISTS cbt_exam_timetable_subject_start_idx ON public.cbt_exam_timetable(subject_id, starts_at);
ALTER TABLE public.cbt_exam_timetable ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS cbt_timetable_admin_all ON public.cbt_exam_timetable;
CREATE POLICY cbt_timetable_admin_all ON public.cbt_exam_timetable FOR ALL TO authenticated
  USING (public.current_user_role() = 'admin') WITH CHECK (public.current_user_role() = 'admin');
DROP POLICY IF EXISTS cbt_timetable_teacher_read ON public.cbt_exam_timetable;
CREATE POLICY cbt_timetable_teacher_read ON public.cbt_exam_timetable FOR SELECT TO authenticated
  USING (public.current_user_role() = 'teacher' AND EXISTS (
    SELECT 1 FROM public.teacher_subjects ts WHERE ts.teacher_id = auth.uid() AND ts.subject_id = cbt_exam_timetable.subject_id
  ));
DROP POLICY IF EXISTS cbt_timetable_student_read ON public.cbt_exam_timetable;
CREATE POLICY cbt_timetable_student_read ON public.cbt_exam_timetable FOR SELECT TO authenticated
  USING (public.current_user_role() = 'student' AND EXISTS (
    SELECT 1 FROM public.profiles p WHERE p.id = auth.uid() AND p.class_id = cbt_exam_timetable.class_id
  ));
GRANT SELECT, INSERT, UPDATE, DELETE ON public.cbt_exam_timetable TO authenticated;

CREATE TABLE IF NOT EXISTS public.parent_report_delivery_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  event_type text NOT NULL CHECK (event_type IN ('whatsapp_link_opened')),
  week_start date NOT NULL,
  week_end date NOT NULL,
  phone_last4 text,
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT parent_report_delivery_valid_range CHECK (week_end >= week_start)
);
CREATE INDEX IF NOT EXISTS parent_report_delivery_student_created_idx ON public.parent_report_delivery_events(student_id, created_at DESC);
ALTER TABLE public.parent_report_delivery_events ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS parent_report_delivery_admin_select ON public.parent_report_delivery_events;
CREATE POLICY parent_report_delivery_admin_select ON public.parent_report_delivery_events FOR SELECT TO authenticated
  USING (public.current_user_role() = 'admin');
DROP POLICY IF EXISTS parent_report_delivery_admin_insert ON public.parent_report_delivery_events;
CREATE POLICY parent_report_delivery_admin_insert ON public.parent_report_delivery_events FOR INSERT TO authenticated
  WITH CHECK (public.current_user_role() = 'admin' AND created_by = auth.uid() AND event_type = 'whatsapp_link_opened');
GRANT SELECT, INSERT ON public.parent_report_delivery_events TO authenticated;

-- Secure teacher feedback update: teachers may update only the overall feedback
-- on submissions belonging to examinations they created. Scores and publication
-- fields are not modified by this function.
CREATE OR REPLACE FUNCTION public.teacher_save_submission_feedback(p_submission_id uuid, p_feedback text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() IS DISTINCT FROM 'teacher' THEN
    RAISE EXCEPTION 'Only teachers can save examination feedback';
  END IF;
  UPDATE public.submissions s
     SET teacher_feedback = NULLIF(left(coalesce(p_feedback, ''), 4000), '')
    FROM public.exams e
   WHERE s.id = p_submission_id AND e.id = s.exam_id AND e.created_by = auth.uid();
  IF NOT FOUND THEN RAISE EXCEPTION 'Submission not found or not created by this teacher'; END IF;
END; $$;
REVOKE ALL ON FUNCTION public.teacher_save_submission_feedback(uuid, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.teacher_save_submission_feedback(uuid, text) FROM anon;
GRANT EXECUTE ON FUNCTION public.teacher_save_submission_feedback(uuid, text) TO authenticated;

-- Refresh the Supabase/PostgREST schema cache so the new table and RPC are visible.
NOTIFY pgrst, 'reload schema';
