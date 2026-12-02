-- Genii Smart Academy: securely expose objective answer keys only to the
-- student who owns a submission, and only after the result is published.
-- Run once in Supabase SQL Editor after the existing CBT migrations.

CREATE OR REPLACE FUNCTION public.get_published_submission_answer_keys(p_submission_id bigint)
RETURNS TABLE(question_id bigint, correct_answer text, accepted_answers jsonb)
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT qak.question_id, qak.correct_answer, qak.accepted_answers
  FROM public.submissions s
  JOIN public.question_answer_keys qak
    ON qak.question_id IN (
      SELECT value::bigint
      FROM jsonb_array_elements_text(COALESCE(s.question_order, '[]'::jsonb)) AS item(value)
    )
  WHERE s.id = p_submission_id
    AND s.student_id = auth.uid()
    AND s.result_published = true;
$$;

REVOKE ALL ON FUNCTION public.get_published_submission_answer_keys(bigint) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_published_submission_answer_keys(bigint) TO authenticated;

COMMENT ON FUNCTION public.get_published_submission_answer_keys(bigint) IS
  'Returns objective answer keys only to the student who owns the specified published submission.';
