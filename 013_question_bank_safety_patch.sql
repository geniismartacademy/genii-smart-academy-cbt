-- Genii Smart Academy CBT — Migration 013: answer-key history and legacy access hardening
-- Run after 012_question_bank_management.sql. Safe to run more than once.
BEGIN;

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

REVOKE ALL ON FUNCTION public.cbt_guard_answer_key_history() FROM PUBLIC, anon, authenticated;
NOTIFY pgrst, 'reload schema';
COMMIT;
