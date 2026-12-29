# V6.32 — Objective marking and teacher-review safety

## Included changes

1. `049_objective_marking_and_teacher_review_safety.sql`
   - Future MCQ marking supports option letters and answer-key metadata suffixes.
   - Future Fill-in-the-Gap marking awards the main answer key only.
   - Configured alternative typed answers are not automatically awarded; they remain pending teacher verification.
   - Unmatched nonblank Fill-in-the-Gap answers are labelled `Awaiting teacher verification`.
   - Existing teacher-marked rows (`marked_by IS NOT NULL`) are not overwritten by the automatic marking function.
   - The function reads back the persisted marks so protected teacher decisions remain part of the score.
   - This migration does not rewrite historical submissions or publish results.

2. `teacher_dashboard.html`
   - Review screen now has separate actions: `Save review (keep unpublished)` and `Publish final result`.
   - Saving a review never sets `result_published`, `is_graded`, `status='graded'`, or grading metadata.
   - Publishing requires all required marks, answer keys, typed Fill-in-the-Gap decisions, objective review confirmation, and a separate confirmation prompt.
   - Published scripts are locked against casual edits from this review flow; they are not silently recalculated.
   - Existing saved MCQ marks and teacher-marked Fill-in-the-Gap decisions remain authoritative in the review display and score calculation.
   - Existing green correct-answer and blue student-selection visual treatment is retained.

3. `050_historical_marking_audit_read_only.sql`
   - Read-only historical audit for objective marking discrepancies, missing keys, missing objective mark rows, duplicate mark rows, and publication-state baseline.
   - It contains SELECT statements only. It does not alter any mark, answer, submission status, teacher decision, or publication state.

## Installation order

1. Run SQL 050 first and save all five result sets as the historical baseline. It is read-only.
2. Back up the Supabase database.
3. Run SQL 049 once in the CBT Supabase project. It changes future automatic objective marking only.
4. Do not run any historical repair until the audit rows have been reviewed and a specific repair scope is approved.
5. Deploy the website files only after SQL 049 succeeds and a controlled test confirms the new review flow.

## Important limits

- This package has not been connected to the live Supabase database and no live SQL has been run.
- The historical audit has not yet been executed; no claim is made that historical records are currently clean.
- SQL 049 affects future automatic objective marking only. Historical marks remain unchanged until the read-only audit is reviewed and any required repair is separately approved.
- Do not use a live student examination for testing. Use a controlled test account and a non-live test exam.
- No result is published by saving a review. Publishing is an explicit separate teacher action.
