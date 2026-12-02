GENII-SMART ACADEMY CBT PORTAL — PHASE 4

This release is built from the latest working bulk-question-upload package supplied for this conversation.

WHAT IS INCLUDED
- Genii-Smart Academy branding on login, admin, teacher and student pages.
- Calm navy/teal responsive theme; no image is included yet, as requested.
- Manual Theory, MCQ and Fill-in-the-Gap question entry.
- Easy / Medium / Difficult classification.
- Structured bulk imports for Excel/CSV and numbered DOCX/text-PDF formats, with question type, difficulty, options and answer keys.
- Objective exam combines MCQ and Fill-in-the-Gap in one sitting; Theory is a separate exam type/session.
- Teacher selects question pool, question count and duration.
- Objective difficulty split: 30% Easy, 40% Medium, 30% Difficult (integer rounding for small exam sizes).
- Each student receives a randomized sample from the pool and shuffled order; the order is saved for resume.
- Student numbered navigation, answered/unanswered indicators, previous/next, auto-save, persistent deadline and auto-submit.
- Database-side objective auto-marking; teacher can review/correct marks and publish.
- Theory manual marking remains 1–10 per question with feedback.
- Admin read-only progress overview for teachers and students.

IMPORTANT DATABASE STEPS FOR THE CURRENT JSONB QUESTION ORDER SCHEMA
The supplied app currently stores submissions.question_order as JSONB. Use the included updated JSONB-compatible Phase 3 alignment SQL, not an older copy that expects a bigint[] array.

1. Confirm Phase 1 schema migration has already been applied. Do NOT run Phase 1 again.
2. In Supabase SQL Editor, run database/002_cbt_phase3_alignment.sql from THIS package. This removes old public policies on questions/submissions and installs the authenticated role-based policies and submission protections. The included copy has been adjusted for JSONB question_order and sampled question pools.
3. Then run database/003_genii_smart_academy_phase4.sql once.
4. Then run database/004_exam_security_monitoring.sql once to enable exam security event logging.
5. Refresh the Supabase API schema if prompted; the SQL files also send NOTIFY pgrst reload schema.
6. Deploy the updated website files to the same hosting location as before. Keep supabase.js configured with the existing project URL and publishable key.

Do not delete existing questions or submissions. The existing Week 1 TEST submission is preserved.

BULK FILE SUPPORT
- Excel/CSV: Question, Type, Difficulty, Options, Correct Answer, Accepted Answers columns.
- DOCX/text PDF: numbered questions. MCQ options on separate lines as A. ..., Answer: B. For gap questions use Answer: ... and optional Accepted: alternate | another.
- Scanned PDF OCR is not included; old .doc is not supported (save as .docx).
- PDF.js, Mammoth and XLSX are loaded from CDNs, so document import needs internet access.

VALIDATION STATUS
- Static JavaScript syntax checks passed for the HTML pages and shared script.
- ZIP integrity check is performed on the release archive.
- This package has NOT been run against your live Supabase database or tested end-to-end in a real browser. Apply SQL in the stated order and use the checklist with a new test exam/student before production use.

EXAM SECURITY UPGRADE
Run database/004_exam_security_monitoring.sql after migrations 002 and 003. This creates an append-only security event log with student-own, assigned-teacher and admin read access. The student page records tab-hidden, window-blur, full-screen-exit, right-click, copy/cut/paste and selected keyboard-shortcut attempts. These are review signals, not proof of cheating. Browser controls cannot prevent use of a second device or guarantee lockdown.


SCHOOL-WIDE ACTIVITY MONITORING ADD-ON
- Run database/005_school_activity_monitoring.sql once after the previously applied migrations.
- Admin Dashboard > School-wide activity history shows the latest 500 records with search, role, activity and date filters.
- Records include sign-in/sign-out, account changes, exam creation/changes, question-bank changes, exam starts/submissions, grading/result changes, marks and subject assignments.
- Routine answer auto-saves are intentionally excluded to avoid flooding the audit history.
- The existing Exam Security Activity panel remains separate and records focus/full-screen/restricted-action events.
- The activity log is append-only for authenticated users: only the admin can read it, and users cannot edit or delete audit records.
- This add-on is additive and does not delete existing school data.
