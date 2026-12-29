GENII SMART ACADEMY CBT — V6.31 PRE-RELEASE STUDENT EXAM LAUNCH FIX

Root cause addressed:
The student dashboard treated an empty/missing `questions` array in the `start_student_exam` RPC response as a failed launch and immediately returned the student to the dashboard. The database may already have created an in-progress submission, leaving the attempt stranded.

Correction:
- After `start_student_exam` returns a saved submission, the dashboard checks its returned questions.
- If the question array is empty or missing, it calls `get_student_submission_questions` using that exact submission ID to recover the persisted question order.
- The exam is displayed only after questions are recovered.
- If recovery fails, the student is told the attempt was preserved and is directed to Resume Examination; it no longer claims the attempt failed before creation.
- No new attempt is created during recovery.
- Existing answer restoration, autosave, timer, security and submission flow remain unchanged.

Important deployment dependency:
The live Supabase project must have the `get_student_submission_questions(bigint)` RPC from migration 010 installed and granted to authenticated users. The package includes that migration. This package does not execute SQL against the live database.

Validation:
- Built from the exact V6.30 package uploaded in this conversation.
- ZIP integrity checked.
- Student dashboard inline JavaScript syntax checked.
- Not browser-tested, not connected to live Supabase, and not deployed.
