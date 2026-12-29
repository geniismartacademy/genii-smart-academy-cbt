-- GENII SMART ACADEMY CBT — SQL 054
-- Reliable individual submitted-script deletion.
-- Deletes only the selected attempt after checking teacher ownership and subject assignment.
-- Returns uploaded-file paths so the dashboard can remove the matching Storage objects.
-- Does not delete the exam, other students' attempts, or separate retake exams.

BEGIN;

CREATE OR REPLACE FUNCTION public.cbt_teacher_delete_submission(
    p_submission_id bigint
) RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $function$
DECLARE
    v_submission public.submissions%ROWTYPE;
    v_files jsonb := '[]'::jsonb;
    v_deleted integer := 0;
BEGIN
    IF auth.uid() IS NULL OR public.current_user_role() IS DISTINCT FROM 'teacher' THEN
        RAISE EXCEPTION 'Only a signed-in teacher can delete a submitted script.';
    END IF;

    SELECT s.* INTO v_submission
    FROM public.submissions s
    JOIN public.exams e ON e.id = s.exam_id
    WHERE s.id = p_submission_id
      AND e.created_by = auth.uid()
      AND EXISTS (
          SELECT 1
          FROM public.teacher_subjects ts
          WHERE ts.teacher_id = auth.uid()
            AND ts.subject_id = e.subject_id
      )
    FOR UPDATE OF s;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Script not found, or you are not authorised to delete it.';
    END IF;

    IF COALESCE(v_submission.is_graded, false)
       OR COALESCE(v_submission.result_published, false)
       OR v_submission.graded_by IS NOT NULL
       OR v_submission.graded_at IS NOT NULL
       OR v_submission.teacher_feedback IS NOT NULL THEN
        RAISE EXCEPTION 'This script has been graded, published, or teacher-reviewed and is protected from deletion.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.submission_marks sm
        WHERE sm.submission_id = p_submission_id
          AND (sm.marked_by IS NOT NULL OR sm.teacher_feedback IS NOT NULL)
    ) THEN
        RAISE EXCEPTION 'This script contains teacher-entered marks or feedback and is protected from deletion.';
    END IF;

    SELECT COALESCE(
        jsonb_agg(jsonb_build_object(
            'storage_path', f.storage_path,
            'marked_storage_path', f.marked_storage_path
        )),
        '[]'::jsonb
    )
    INTO v_files
    FROM public.submission_script_files f
    WHERE f.submission_id = p_submission_id;

    -- The mark audit table is append-only for ordinary users. This SECURITY
    -- DEFINER function removes this attempt's audit trail as part of the
    -- explicitly requested permanent deletion.
    DELETE FROM public.mark_change_audit
    WHERE submission_id = p_submission_id;

    DELETE FROM public.submission_marks
    WHERE submission_id = p_submission_id;

    -- The mark-delete audit trigger may have written fresh audit rows.
    DELETE FROM public.mark_change_audit
    WHERE submission_id = p_submission_id;

    DELETE FROM public.submission_script_files
    WHERE submission_id = p_submission_id;

    DELETE FROM public.submissions
    WHERE id = p_submission_id;

    GET DIAGNOSTICS v_deleted = ROW_COUNT;

    IF v_deleted <> 1 THEN
        RAISE EXCEPTION 'The selected script was not deleted. No success was reported.';
    END IF;

    -- Remove any audit rows emitted by cascaded/triggered cleanup.
    DELETE FROM public.mark_change_audit
    WHERE submission_id = p_submission_id;

    RETURN jsonb_build_object(
        'result', 'deleted',
        'submission_id', p_submission_id,
        'deleted_rows', v_deleted,
        'files', v_files
    );
END;
$function$;

REVOKE ALL ON FUNCTION public.cbt_teacher_delete_submission(bigint) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.cbt_teacher_delete_submission(bigint) TO authenticated;

NOTIFY pgrst, 'reload schema';
COMMIT;
