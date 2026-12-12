-- Genii-Smart Academy CBT: weekly reports, parent WhatsApp contacts and teacher score-sheet roster
-- Additive migration. Does not alter existing CBT records or schema.

CREATE TABLE IF NOT EXISTS public.student_parent_contacts (
  student_id uuid PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  parent_name text,
  whatsapp_number text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT student_parent_contacts_phone_format CHECK (whatsapp_number IS NULL OR whatsapp_number ~ '^[0-9]{10,15}$')
);
ALTER TABLE public.student_parent_contacts ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS student_parent_contacts_admin_all ON public.student_parent_contacts;
CREATE POLICY student_parent_contacts_admin_all ON public.student_parent_contacts
  FOR ALL TO authenticated
  USING (public.current_user_role() = 'admin')
  WITH CHECK (public.current_user_role() = 'admin');
GRANT SELECT, INSERT, UPDATE, DELETE ON public.student_parent_contacts TO authenticated;
COMMENT ON TABLE public.student_parent_contacts IS 'Administrator-managed parent/guardian contact per student; one WhatsApp number may be reused for multiple children.';

-- Return the roster for one subject only to a teacher assigned to that subject.
-- SECURITY DEFINER avoids broadening direct student/profile table permissions.
CREATE OR REPLACE FUNCTION public.teacher_subject_score_roster(p_subject_id uuid)
RETURNS TABLE(student_id uuid, full_name text, login_id text, class_name text)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF auth.uid() IS NULL OR public.current_user_role() <> 'teacher' THEN
    RAISE EXCEPTION 'Only an authenticated teacher can view a score-sheet roster.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.teacher_subjects ts WHERE ts.teacher_id = auth.uid() AND ts.subject_id = p_subject_id) THEN
    RAISE EXCEPTION 'You are not assigned to this subject.';
  END IF;
  RETURN QUERY
    SELECT DISTINCT p.id, p.full_name, p.login_id, c.class_name
    FROM public.student_subjects ss
    JOIN public.profiles p ON p.id = ss.student_id AND p.role = 'student' AND p.is_active = true
    LEFT JOIN public.classes c ON c.id = p.class_id
    WHERE ss.subject_id = p_subject_id
    ORDER BY p.full_name;
END;
$$;
REVOKE ALL ON FUNCTION public.teacher_subject_score_roster(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.teacher_subject_score_roster(uuid) TO authenticated;

NOTIFY pgrst, 'reload schema';
