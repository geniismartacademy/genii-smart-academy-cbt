GENII SMART ACADEMY CBT — V6.29 PRE-RELEASE FIX

Issue addressed
The teacher Submitted Scripts / Review Script interface recalculated MCQ marks in the browser from current answer keys and student responses, instead of using the saved, audited marks in submission_marks. This could make the review screen disagree with the repaired submission score and could overwrite saved marks when the teacher saved a review.

Changes
1. Existing saved MCQ marks are now authoritative in the teacher script review display and provisional objective total.
2. Existing teacher-verified Fill-in-the-Gap marks are also retained as authoritative. Unverified typed alternatives remain pending teacher verification.
3. Saving a review no longer rewrites existing saved objective marks merely because the teacher opened and saved the script. Missing objective rows can still be written, and an explicit changed Fill-in-the-Gap verification decision can still be saved.
4. Theory marking flow, answer display, and existing green-correct / blue-student-answer styling are retained.

Safety
- No Supabase SQL or live database data was changed.
- No result was published by this package change.
- Existing student answers and saved mark rows are not modified by simply opening the review screen.

Verification
- ZIP integrity check passed.
- All 12 non-empty inline JavaScript blocks across the six HTML pages passed `node --check`.
- This is a pre-release code fix. Browser testing, live Supabase verification, and deployment have not been performed.
