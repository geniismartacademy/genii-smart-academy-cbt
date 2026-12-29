-- GENII SMART ACADEMY CBT — SQL 053
-- PERMANENT OBJECTIVE MARKING CONSISTENCY PATCH (V6.40)
--
-- IMPORTANT: The live academy database already received this later function
-- definition during the 29-Dec-2026 historical repair. Do NOT run this file on
-- that live database. This source migration is for a separately verified CBT
-- database that still has an older objective-marking function.
-- Take a database backup and inspect migration state before installing anywhere.
-- This migration does not restore historical answers, regrade published scripts,
-- or publish results.
--
-- CURRENT AGREED RULES:
-- MCQ: compare only leading A-D option letters (ignore appended Difficulty text).
--      If neither value is an A-D letter, compare normalized exact text. Correct=1;
--      wrong or blank=0. Missing/placeholder key=NULL, teacher verification required.
-- Fill-gap: exact main correct_answer match after case-insensitive comparison and
--      trim/collapse whitespace=1. Any mismatch, blank, missing/placeholder key,
--      or accepted alternative only=NULL pending teacher verification.
-- Theory: teacher marked only.
-- Preserve teacher-marked rows and submission-level graded/published decisions.
-- Never publish automatically.

BEGIN;

CREATE OR REPLACE FUNCTION public.cbt_apply_objective_marks(
    p_submission_id bigint,
    p_question_order jsonb,
    p_answers_log jsonb,
    p_answers jsonb
)
RETURNS TABLE(total_score numeric, max_score integer)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $function$
DECLARE
    v_qid bigint;
    v_type text;
    v_answer text;
    v_key text;
    v_key_text text;
    v_options jsonb;
    v_qtext text;
    v_question_number integer := 0;
    v_total numeric := 0;
    v_max integer := 0;
    v_awarded numeric;
    v_correct boolean;
    v_student_choice text;
    v_key_choice text;
    v_student_norm text;
    v_key_norm text;
    v_grade text;
    v_is_placeholder boolean;
    v_submission public.submissions%ROWTYPE;
BEGIN
    SELECT * INTO v_submission
    FROM public.submissions
    WHERE id = p_submission_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Submission % was not found.', p_submission_id;
    END IF;

    IF v_submission.status NOT IN ('in_progress', 'submitted')
       OR COALESCE(v_submission.is_graded, false)
       OR COALESCE(v_submission.result_published, false)
       OR v_submission.graded_by IS NOT NULL
       OR v_submission.graded_at IS NOT NULL
       OR v_submission.teacher_feedback IS NOT NULL THEN
        RETURN QUERY
        SELECT COALESCE(v_submission.total_score, 0)::numeric,
               COALESCE(v_submission.max_score, 0)::integer;
        RETURN;
    END IF;

    FOR v_qid IN
        SELECT jsonb_array_elements_text(
            COALESCE(p_question_order, '[]'::jsonb)
        )::bigint
    LOOP
        v_question_number := v_question_number + 1;

        SELECT q.question_type, q.question_text, q.options
          INTO v_type, v_qtext, v_options
        FROM public.questions q
        WHERE q.id = v_qid;

        IF lower(COALESCE(v_type, '')) NOT IN ('mcq', 'fill_gap') THEN
            CONTINUE;
        END IF;

        SELECT k.correct_answer
          INTO v_key
        FROM public.question_answer_keys k
        WHERE k.question_id = v_qid;

        -- If answers_log explicitly contains this question, its value (including
        -- an intentional blank) is authoritative. Only absent keys fall back to
        -- the legacy answers object.
        IF jsonb_typeof(p_answers_log) = 'object'
           AND p_answers_log ? v_qid::text THEN
            v_answer := NULLIF(btrim(p_answers_log ->> v_qid::text), '');
        ELSE
            v_answer := NULLIF(btrim(p_answers ->> v_qid::text), '');
        END IF;

        v_key_text := btrim(COALESCE(v_key, ''));
        v_is_placeholder :=
            v_key_text = ''
            OR lower(v_key_text) IN (
                'not indicated',
                'not indicated in the supplied answer key',
                'not provided',
                'no answer key',
                'missing answer key',
                'n/a', 'na', 'none', 'tbc', 'to be confirmed', '-'
            )
            OR lower(v_key_text) LIKE '%not indicated%'
            OR lower(v_key_text) LIKE '%not provided%'
            OR lower(v_key_text) LIKE '%no answer key%';

        v_correct := false;
        v_awarded := NULL;
        v_grade := 'Awaiting teacher verification';
        v_student_choice := NULL;
        v_key_choice := NULL;

        IF v_is_placeholder THEN
            -- A missing/placeholder official key is not evidence of a wrong
            -- response. Keep NULL and expose it for teacher verification.
            v_awarded := NULL;
            v_grade := 'Awaiting teacher verification';

        ELSIF lower(v_type) = 'mcq' THEN
            -- Extract only the leading option letter. This deliberately handles
            -- values such as ADifficulty: medium and B - Difficulty: Easy.
            v_student_choice := substring(
                upper(btrim(COALESCE(v_answer, '')))
                FROM '^([A-D])($|[[:space:]]|[.)|:–—-]|DIFFICULTY)'
            );
            v_key_choice := substring(
                upper(btrim(regexp_replace(
                    v_key_text,
                    '[[:space:]]*[|,;:–—-]?[[:space:]]*Difficulty[[:space:]]*:.*$',
                    '', 'i'
                )))
                FROM '^([A-D])($|[[:space:]]|[.)|:–—-]|DIFFICULTY)'
            );

            IF v_answer IS NULL THEN
                v_correct := false;
            ELSIF v_student_choice IS NOT NULL AND v_key_choice IS NOT NULL THEN
                v_correct := v_student_choice = v_key_choice;
            ELSIF v_student_choice IS NULL AND v_key_choice IS NULL THEN
                -- Support non-letter keys (including numeric/text keys) only
                -- when both the student's value and official key are non-letter.
                v_student_norm := regexp_replace(
                    lower(btrim(COALESCE(v_answer, ''))),
                    '[^[:alnum:]]+', '', 'g'
                );
                v_key_norm := regexp_replace(
                    lower(btrim(regexp_replace(
                        v_key_text,
                        '[[:space:]]*[|,;:–—-]?[[:space:]]*Difficulty[[:space:]]*:.*$',
                        '', 'i'
                    ))),
                    '[^[:alnum:]]+', '', 'g'
                );
                v_correct := v_student_norm <> '' AND v_student_norm = v_key_norm;
            ELSE
                v_correct := false;
            END IF;

            v_awarded := CASE WHEN v_correct THEN 1 ELSE 0 END;
            v_grade := CASE WHEN v_correct THEN 'Correct' ELSE 'Incorrect' END;

        ELSIF lower(v_type) = 'fill_gap' THEN
            -- Only exact normalized main-key matches auto-award. Alternatives,
            -- different wording, punctuation differences, and blanks stay NULL.
            IF v_answer IS NOT NULL
               AND lower(regexp_replace(btrim(v_answer), '[[:space:]]+', ' ', 'g'))
                   = lower(regexp_replace(btrim(v_key_text), '[[:space:]]+', ' ', 'g')) THEN
                v_correct := true;
                v_awarded := 1;
                v_grade := 'Correct';
            ELSE
                v_awarded := NULL;
                v_grade := 'Awaiting teacher verification';
            END IF;
        END IF;

        INSERT INTO public.submission_marks (
            submission_id, question_id, question_number,
            question_text_snapshot, student_answer, awarded_mark,
            grade_description, marked_at
        ) VALUES (
            p_submission_id, v_qid, v_question_number,
            COALESCE(v_qtext, ''), v_answer, v_awarded,
            v_grade,
            CASE WHEN v_awarded IS NULL THEN NULL ELSE clock_timestamp() END
        )
        ON CONFLICT (submission_id, question_number)
        DO UPDATE SET
            question_id = EXCLUDED.question_id,
            question_text_snapshot = EXCLUDED.question_text_snapshot,
            student_answer = EXCLUDED.student_answer,
            awarded_mark = EXCLUDED.awarded_mark,
            grade_description = EXCLUDED.grade_description,
            marked_at = EXCLUDED.marked_at
        WHERE submission_marks.marked_by IS NULL
          AND submission_marks.teacher_feedback IS NULL;

        SELECT sm.awarded_mark INTO v_awarded
        FROM public.submission_marks sm
        WHERE sm.submission_id = p_submission_id
          AND sm.question_number = v_question_number;

        v_max := v_max + 1;
        v_total := v_total + COALESCE(v_awarded, 0);
    END LOOP;

    RETURN QUERY SELECT v_total, v_max;
END;
$function$;

REVOKE ALL ON FUNCTION public.cbt_apply_objective_marks(bigint, jsonb, jsonb, jsonb) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.cbt_apply_objective_marks(bigint, jsonb, jsonb, jsonb) FROM anon, authenticated;

NOTIFY pgrst, 'reload schema';
COMMIT;
