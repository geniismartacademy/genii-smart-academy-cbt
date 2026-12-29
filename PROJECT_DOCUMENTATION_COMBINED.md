# Genii Smart Academy CBT — Combined Project Documentation

This file consolidates the standalone .txt guides, checklists, release notes and update notes from the supplied ZIP. The application files and SQL migrations remain separate and unchanged.

## Contents

- `ACTIVITY_MONITOR_RELEASE_NOTES.txt`
- `ADMIN_MANAGEMENT_UPDATE_README.txt`
- `ADMIN_MANAGEMENT_UPDATE_TEST_CHECKLIST.txt`
- `ANSWER_REVIEW_COLOUR_NOTES.txt`
- `BULK_IMPORT_FIX_NOTES.txt`
- `BULK_QUESTION_IMPORT_GUIDE.txt`
- `BULK_WHATSAPP_PARENT_REPORT_SENDER_UPDATE.txt`
- `CLASS_WIDE_SUBJECT_ASSIGNMENT_UPDATE.txt`
- `COMBINED_FINAL_RELEASE_NOTES.txt`
- `COMBINED_FINAL_TEST_CHECKLIST.txt`
- `COMBINED_UPGRADE_INSTALLATION_GUIDE.txt`
- `COMBINED_UPGRADE_TEST_CHECKLIST.txt`
- `CONSOLIDATED_DEC15_CORRECTION_NOTES.txt`
- `DASHBOARD_ORGANISATION_AND_STUDENT_EXAM_VISIBILITY_UPDATE.txt`
- `DATA_EFFICIENCY_UPGRADE_NOTES.txt`
- `DESIGN_REVIEW.txt`
- `EXAM_DELETION_REPAIR_NOTES.txt`
- `EXAM_DUPLICATE_AND_RETAKE_UPDATE.txt`
- `EXAM_QUESTION_COUNT_DISPLAY_FIX.txt`
- `EXAM_SECURITY_TEST_CHECKLIST.txt`
- `EXAM_SECURITY_UPDATE_README.txt`
- `EXAM_STUDENT_DESELECTION_GUIDE.txt`
- `EXAM_STUDENT_DESELECTION_QA.txt`
- `EXAM_STUDENT_VISIBILITY_UPDATE.txt`
- `FILE_MANIFEST.txt`
- `FINAL_INSPECTION_NOTES.txt`
- `FINAL_RELEASE_CHANGELOG.txt`
- `FLEXIBLE_EXAM_DIFFICULTY_UPDATE.txt`
- `GITHUB_PAGES_DEPLOYMENT_GUIDE.txt`
- `HELP_CENTRE_README.txt`
- `LIVE_EXAM_AND_TEACHER_EXAM_CREATION_FIX_NOTES.txt`
- `LOGIN_CONNECTION_FIX_NOTES.txt`
- `MULTI_SUBJECT_ASSIGNMENT_UPDATE.txt`
- `NOT_ATTEMPTED_EXAMS_PARENT_REPORT_UPDATE.txt`
- `OVERALL_QA_REVIEW.txt`
- `PARENT_REPORT_SHARING_PREFERENCE_UPDATE.txt`
- `PASSWORD_MANAGEMENT_REPAIR_NOTES.txt`
- `PASSWORD_PREVIEW_SIGN_IN_UPDATE.txt`
- `PDF_AND_SESSION_SECURITY_FIX_NOTES.txt`
- `PHASE1_PHASE4_CHANGELOG.txt`
- `PHASE1_PHASE4_INSTALLATION_GUIDE.txt`
- `PHASE1_PHASE4_RELEASE_NOTES.txt`
- `PHASE1_PHASE4_TEST_CHECKLIST.txt`
- `PHASE2_INTEGRATION_REVIEW.txt`
- `PHASE4_RELEASE_NOTES.txt`
- `PHASE4_TEST_CHECKLIST.txt`
- `PRIORITY_1_TO_6_IMPLEMENTATION_NOTES.txt`
- `PROVISIONAL_AND_FINAL_RESULT_TEACHER_UPDATE.txt`
- `QUESTION_BANK_MANAGEMENT_UPDATE.txt`
- `QUESTION_BANK_WEEKLY_USAGE_GUIDE.txt`
- `README-PARENT-REPORT-SHARING-FINAL.txt`
- `README-PARENT-REPORTS-FINAL.txt`
- `README-PDF-PARENT-REPORTS.txt`
- `README_PHASE1_PHASE4.txt`
- `README_PHASE3_ALIGNED.txt`
- `README_PHASE4_GENII_SMART_ACADEMY.txt`
- `REPORT_CARD_GRADING_UPDATE.txt`
- `SESSION_TIMEOUT_POLICY.txt`
- `STATIC_QA_REPORT.txt`
- `STUDENT_CURRENT_EXAM_RESULTS_CORRECTION_NOTES.txt`
- `STUDENT_DASHBOARD_NAVIGATION_AND_EXAM_FEED_FIX.txt`
- `STUDENT_EXAM_EXPIRY_DISPLAY_UPDATE.txt`
- `STUDENT_EXAM_FULLSCREEN_CORRECTION.txt`
- `SUBJECT_ONLY_ASSIGNMENT_UPDATE.txt`
- `TEACHER_MISSED_EXAM_REPORTING_UPDATE.txt`
- `TEACHER_OBJECTIVE_ANSWER_REVIEW_UPDATE.txt`
- `TEACHER_PERFORMANCE_AND_STUDENT_REPORT_CARDS_UPDATE.txt`
- `TEST_CHECKLIST.txt`
- `THEORY_SCRIPT_UPLOAD_GUIDE.txt`
- `THEORY_SCRIPT_UPLOAD_TEST_CHECKLIST.txt`
- `VISUAL_REFINEMENT_QA_REPORT.txt`
- `WEEKLY_REPORTS_PARENT_WHATSAPP_GUIDE.txt`
- `WEEKLY_REPORTS_STUDENT_ACCOUNT_AND_SHORT_LINKS_GUIDE.txt`
- `WHATSAPP_CLICKABLE_HTTPS_LINK_FIX.txt`

---

## ACTIVITY_MONITOR_RELEASE_NOTES.txt

GENII-SMART ACADEMY — SCHOOL ACTIVITY MONITORING ADD-ON

This add-on extends the supplied working portal. It retains the existing dashboards and exam security panel.

ADMIN DASHBOARD
- New School-wide activity history section.
- Search by person/activity.
- Filter by role, activity type and date.
- Displays the latest 500 audit records.
- Admin-only read access; users cannot edit or delete audit entries.

ACTIVITIES CAPTURED
- Sign in and sign out.
- Teacher/student account creation, update, disable/reactivate and deletion.
- Exam creation, update and deletion.
- Question-bank additions, updates and deletions.
- Student exam starts and submissions.
- Teacher marking and result review/release.
- Subject assignments and school class/subject setup.
- Existing exam focus/full-screen/security events remain in their separate panel.

INSTALLATION
1. Back up the current website folder.
2. In Supabase SQL Editor, run ONLY database/005_school_activity_monitoring.sql.
   The supplied portal's Phase 1, 002, 003 and 004 migrations are assumed to have been applied already.
   Do not rerun Phase 1, 002, 003 or 004.
3. Deploy the included admin-create-user Edge Function update.
4. Replace the hosted website files with the matching files in this package.
5. Sign in as admin and refresh the Admin Dashboard.

NOTES
- Routine answer auto-saves are not logged to prevent a flood of repetitive events.
- Activity history is read-only and is not proof of misconduct.
- This archive has passed static JavaScript syntax and ZIP integrity checks only. It has not been tested against your live Supabase project.

---

## ADMIN_MANAGEMENT_UPDATE_README.txt

GENII SMART ACADEMY CBT — ADMIN MANAGEMENT UPDATE
=================================================

This update adds the following administration controls:

1. Create additional Administrator accounts from the existing Create Account form.
2. Edit account name and login ID.
3. Change account role among Administrator, Teacher and Student.
4. Change a student's class. When an existing student changes class, the student's subject enrolments are copied to the new class; old class enrolment rows remain as history.
5. Disable/reactivate accounts and reset passwords.
6. Delete accounts only when no exam submissions or teacher-created exams depend on the account. Accounts with examination history must be disabled instead.
7. Edit class names/descriptions.
8. Archive classes (the UI labels this "Delete / Archive"). Active students must first be moved to another class. Archiving preserves references and historical data.
9. Edit subject names/descriptions.
10. Archive subjects while preserving exams, questions, assignments and results.
11. Update teacher/student subject assignments after initial assignment. Existing assignments for the selected class are loaded; checked subjects are retained/added and unchecked subjects for that class are removed. Assignments for other classes remain untouched.

IMPORTANT IMPLEMENTATION NOTES
------------------------------
- The existing database schema already has classes.is_active and subjects.is_active, and the teacher_subjects/student_subjects tables. No new SQL migration is included or required for these features in the inspected package.
- The update uses the existing Supabase Edge Functions folder.
- admin-manage-user must be deployed. The original package contained the source file but your live Supabase project list showed only admin-create-user, which explains why edit/delete calls could not reach a deployed function.
- admin-create-user is updated to permit creation of additional Admin accounts.
- Never expose the Supabase service-role key in browser files, GitHub, chat, or screenshots.

DEPLOYMENT
----------
1. Back up the currently published CBT project and the current Supabase function code.
2. Replace the matching files in your GitHub project with the files from this update:
   - admin_dashboard.html
   - supabase/functions/admin-create-user/index.ts
   - supabase/functions/admin-manage-user/index.ts
3. Deploy both Edge Functions to project loeckvakxiylypvjpirj:
   supabase functions deploy admin-create-user --project-ref loeckvakxiylypvjpirj
   supabase functions deploy admin-manage-user --project-ref loeckvakxiylypvjpirj
4. Confirm the Supabase Edge Function secrets include SUPABASE_URL, SUPABASE_ANON_KEY and SUPABASE_SERVICE_ROLE_KEY. These should be managed in Supabase, not added to frontend files.
5. Publish the updated website files through the existing Netlify/GitHub deployment workflow.
6. Sign out and sign back in as the original Admin, then test using a disposable test account first.

TEST CHECKLIST
--------------
[ ] Create a second Admin account.
[ ] Sign in with the second Admin account and confirm Admin Dashboard access.
[ ] Edit a test Teacher's name/login ID.
[ ] Change a test Teacher to Student and assign a class.
[ ] Change a test Student to Teacher.
[ ] Change a test Student's class and verify subject enrolments are copied to the new class.
[ ] Disable and reactivate a test account.
[ ] Delete a disposable account with no examination history.
[ ] Confirm deletion is refused for an account with exam history and that disabling remains available.
[ ] Correct a class spelling mistake.
[ ] Archive a class with no active students; verify it disappears from active class choices.
[ ] Correct a subject spelling mistake.
[ ] Archive a subject; verify it disappears from new assignment choices.
[ ] Add a subject to an existing teacher and student.
[ ] Uncheck a previously assigned subject and save; verify it is removed for the selected class.
[ ] Verify existing exam attempts, marks, results and question banks remain available.

SAFETY
------
"Delete / Archive" for classes and subjects is intentionally an archive operation. It does not physically erase rows because exams, questions, assignments and historical results may reference them. Account deletion is also blocked when examination records depend on the account. This protects the school's historical records.

This package is a source-code update. It has not been deployed to your live Supabase project or Netlify site from this chat. Complete the deployment steps and run the checklist before using the new controls on real school accounts.

---

## ADMIN_MANAGEMENT_UPDATE_TEST_CHECKLIST.txt

GENII SMART ACADEMY CBT — ADMIN UPDATE VERIFICATION
Use disposable test accounts before changing live accounts.

A. Deployment
[ ] admin-create-user appears in Supabase Edge Functions after deployment.
[ ] admin-manage-user appears in Supabase Edge Functions after deployment.
[ ] Netlify site has the updated admin_dashboard.html.
[ ] Browser is signed out and signed back in after deployment.

B. Admin accounts
[ ] Admin can create a second Administrator account.
[ ] Second Administrator can sign in and open Admin Dashboard.
[ ] Admin cannot delete/disable/demote the only active Administrator.
[ ] Admin cannot manage their own account through this screen.

C. Accounts
[ ] Edit account details.
[ ] Change Teacher to Student.
[ ] Change Student to Teacher.
[ ] Change Student class.
[ ] Existing subject enrolments copied to the new class on class change.
[ ] Disable and reactivate.
[ ] Reset password.
[ ] Delete a test account with no linked examination records.
[ ] Delete is refused when submissions or teacher-created exams exist.

D. Classes and subjects
[ ] Correct class name spelling.
[ ] Archive a class only after active students have been moved.
[ ] Correct subject name spelling.
[ ] Archive a subject without losing historical exam/question/result records.

E. Subject assignments
[ ] Existing selected subjects load when an account is selected.
[ ] Add a subject after initial assignment.
[ ] Remove an unchecked subject for the selected class.
[ ] Assignments for other classes remain untouched.

F. Regression
[ ] Student login and dashboard.
[ ] Teacher login and dashboard.
[ ] Admin login and dashboard.
[ ] Exam creation and publishing.
[ ] Student exam attempt and submission.
[ ] Marking, result review and report exports.
[ ] Question bank operations.
[ ] Theory script upload/marking workflow.

---

## ANSWER_REVIEW_COLOUR_NOTES.txt

GENII SMART ACADEMY CBT — ANSWER REVIEW COLOURS

In the student's published marked-script review:
- Correct MCQ options are highlighted RED.
- The student's chosen option is highlighted BLUE when it is incorrect.
- If the student selected the correct option, it remains RED and is labelled both
  "Your choice" and "Correct" so the two meanings remain clear.
- For objective fill-in-the-gap questions, the main answer key is shown separately
  from configured alternatives; the student's response is shown in BLUE. Configured
  alternatives are teacher-review references and do not receive automatic credit.
- Theory questions continue to show the student's response and teacher marking;
  the teacher's manual feedback remains authoritative.

Security:
Answer keys are returned only by the get_published_submission_answer_keys RPC,
which verifies that the logged-in student owns the submission and the result has
been published. Run database/009_published_answer_review.sql once before using
the updated student dashboard. No question, submission, mark, or answer-key data
is deleted by this migration.

---

## BULK_IMPORT_FIX_NOTES.txt

CBT BULK QUESTION IMPORT FIX

This update addresses the Word-reader error and improves import feedback.

Changes:
- Added the Mammoth browser library required to read .docx files.
- Added explicit browser-library checks for Word, PDF, Excel and CSV parsing.
- Added normalized question comparison (case, repeated spaces and common curly quotes) for duplicate detection.
- Improved preview status to show how many questions were detected, how many already exist, and how many are new.
- Improved the all-duplicates message so the teacher knows they can untick the duplicate-skip option to intentionally import repeats.

Important:
- The browser must have an internet connection when opening the Teacher Dashboard because the PDF.js, SheetJS and Mammoth libraries are loaded from public CDNs.
- Word import supports .docx, not legacy .doc files.
- PDF extraction works for text-based PDFs. Scanned/image-only PDFs need OCR and are not supported by this importer.
- Excel/CSV expects a column headed Question, Question Text, Questions, or similar; otherwise it reads the first column.
- This is a code/package correction only. It has passed local JavaScript syntax and ZIP integrity checks, but has not been tested against your live Supabase project.

---

## BULK_QUESTION_IMPORT_GUIDE.txt

BULK QUESTION IMPORT — GENII-SMART ACADEMY

Excel / CSV column headings:
Question | Type | Difficulty | Options | Correct Answer | Accepted Answers

Type values: theory, mcq, fill_gap
Difficulty values: easy, medium, difficult (hard is also accepted as difficult)
Options: pipe-separated (A. Choice one | B. Choice two | C. Choice three | D. Choice four)
Correct Answer: MCQ option label (e.g. B) or the main gap answer.
Accepted Answers: optional pipe-separated alternative gap answers.

For DOCX / text-based PDF:
- Number each question (1. or Q1.).
- MCQ choices: one per line, e.g. A. ... / B. ... / C. ... / D. ...
- Correct answer line: Answer: B
- Fill-gap answer line: Answer: accepted text
- Optional alternatives: Accepted: other answer | another answer
- Optional difficulty line: Difficulty: easy, medium, or difficult

The importer reads files in the browser; the source file itself is not uploaded. It appends to the existing question bank and offers preview/duplicate skipping. Scanned PDFs need OCR and are not supported. Old .doc files are not supported; save as .docx first.

---

## BULK_WHATSAPP_PARENT_REPORT_SENDER_UPDATE.txt

GENII-SMART ACADEMY CBT — BULK WHATSAPP PARENT REPORT SENDER

WHAT WAS ADDED
- A Bulk WhatsApp Parent Report Sender panel in Admin > Weekly parent reports.
- It queues all generated reports that have a saved parent WhatsApp number.
- It opens each parent's individual WhatsApp chat with that student's own 30-day HTTPS report link and a personalised message.
- The administrator presses Send in WhatsApp, returns to the CBT dashboard, and clicks “I sent this — open next parent”.
- The administrator can skip a parent or pause and resume the queue.
- Queue progress is saved in this browser for the selected week and class, so it can be resumed after a refresh on the same browser/device.
- Students without a saved parent WhatsApp number are excluded and counted in the status message.

IMPORTANT WHATSAPP LIMITATION
This works with ordinary WhatsApp and the WhatsApp Business phone app / WhatsApp Web. Those consumer apps do not provide the CBT website with a reliable confirmation that a message was actually sent or delivered. Therefore, “marked sent” means the administrator confirmed it after pressing Send; it is not a delivery receipt. One parent chat opens at a time and the administrator must press Send for each parent. Fully automatic background delivery would require the official WhatsApp Business Platform / Cloud API.

HOW TO USE
1. Deploy this complete CBT package to the existing Netlify site.
2. Open Admin > Weekly parent reports.
3. Select the week and class (choose All classes for the whole school).
4. Click Generate & save reports for students and wait until saving finishes.
5. Click Start / resume bulk sending.
6. In WhatsApp, verify the parent chat and message, then press Send.
7. Return to the CBT dashboard and click I sent this — open next parent.
8. Repeat. Use Skip this parent for a parent you cannot contact, or Pause to continue later.

The existing individual send buttons remain available. No database schema or SQL migration was changed. Existing parent contacts, student report records, short links, and 30-day link expiry are retained. Queue progress is local to the same browser/device and selected week/class; it is not a server-side delivery log.

---

## CLASS_WIDE_SUBJECT_ASSIGNMENT_UPDATE.txt

GENII-SMART ACADEMY CBT — CLASS-WIDE SUBJECT ASSIGNMENT

WHAT CHANGED
- Added an Admin dashboard section: “Assign subjects to an entire class”.
- Select one class, tick one or more subjects, and apply them to every active student currently registered in that class.
- Existing student-subject assignments are preserved. Only missing student/subject links are inserted.
- The operation checks the active class roster and reports the number of students and new assignments.
- This uses the existing student_subjects table and does not require a new SQL migration.

HOW TO USE
1. Sign in as Admin.
2. Open “Assign subjects to an entire class”.
3. Select the class.
4. Tick the subjects to add.
5. Click “Add selected subjects to all students in this class” and confirm the roster/count.
6. Students in that class should see the new subjects through their existing assigned-subject dashboard flow.

IMPORTANT
- This applies to active students currently registered in the selected class.
- It does not automatically apply to students who are registered in that class later. Run the same class-wide assignment again when new students are added, if they need those subjects.
- It does not remove any existing subject assignments and does not alter teacher assignments, exams, questions, submissions, grades, weekly reports, or SQL 020.
- No database SQL is required for this front-end feature.

---

## COMBINED_FINAL_RELEASE_NOTES.txt

GENII-SMART ACADEMY CBT — COMBINED FINAL UPDATE

This package is based on the latest CBT source ZIP supplied by the school and combines:
- The existing CBT corrections and features already present in that source package, including Admin/Teacher/Student dashboards, question-bank management, teacher score sheets and question analysis, report cards, weekly reports, parent contacts, exam security monitoring, password preview, and existing SQL migrations.
- Automatic inactivity sign-out is disabled for Admin, Teacher and Student. Supabase auto-refresh remains enabled; users sign out manually.
- Flattened weekly parent-report PDFs with preserved table/grade colours, native device sharing, saved parent-number display/copy, and private Supabase Storage download-link fallback through WhatsApp.

IMPORTANT DATABASE NOTE
- No SQL is required for the inactivity logout correction.
- Existing migrations 016, 017 and 018 are retained in the package but must not be rerun if already applied.
- New migration 019 is included for the private PDF storage fallback. Run it once in the CBT Supabase project if it has not already been applied. Direct native PDF sharing does not depend on migration 019; the secure-link fallback does.
- Do not apply any of these files to the separate Virtual Classroom project.

DEPLOYMENT
1. Back up the currently deployed CBT website folder.
2. Extract this ZIP and deploy the website files to the existing Genii Smart Academy CBT Netlify site, preserving the current `supabase.js` project URL and publishable/anon key.
3. In the CBT Supabase SQL Editor, run only `019_parent_report_pdf_share_storage.sql` if it has not already been run. Do not rerun earlier migrations.
4. Hard-refresh the website after deployment.
5. Complete the acceptance tests in `COMBINED_FINAL_TEST_CHECKLIST.txt`.

VALIDATION STATUS
- ZIP archive integrity and JavaScript syntax are checked before release.
- This environment cannot sign in to the school's live Supabase project or exercise WhatsApp/native sharing on the school's devices. Those live acceptance tests remain necessary.

---

## COMBINED_FINAL_TEST_CHECKLIST.txt

GENII-SMART ACADEMY CBT — FINAL ACCEPTANCE CHECKLIST

SESSION STABILITY
[ ] Admin remains signed in after more than 60 minutes idle.
[ ] Teacher remains signed in after more than 60 minutes idle.
[ ] Student remains signed in after more than 60 minutes idle.
[ ] Manual Sign out still works.
[ ] An interrupted student exam resumes with saved answers and the last viewed question on the same device, without being submitted.
[ ] Manual sign-out and change-password flows still work.

WEEKLY PARENT REPORT SHARING
[ ] Generate reports for a selected week and class.
[ ] Confirm only published/graded scores are disclosed; pending marks remain labelled.
[ ] Confirm the saved parent WhatsApp number is displayed for each child.
[ ] Confirm Copy number copies the saved number.
[ ] On a supported phone, Share PDF opens the native share menu with the flattened PDF.
[ ] Select WhatsApp, verify the correct saved parent conversation, and press Send.
[ ] On an unsupported browser/device, confirm secure upload and WhatsApp download-link fallback.
[ ] Open the signed link on a separate device and confirm PDF download.
[ ] Confirm PDF tables, borders and grade colours are preserved.
[ ] Confirm Download PDF and Print report still work.
[ ] Confirm the link expires after 30 days and does not expose a public bucket.

REGRESSION
[ ] Admin dashboard loads and existing account/class/subject/assignment tools work.
[ ] Teacher dashboard loads and existing exam, question bank, score sheet and analysis tools work.
[ ] Student dashboard loads and existing exam/submission/report-card tools work.
[ ] Existing exams, questions, submissions and marks remain present.

DATABASE
[ ] Run SQL 019 once in the CBT Supabase project if not already applied.
[ ] Do not rerun SQL 016, 017 or 018 if already applied.
[ ] Do not run CBT SQL in the separate Virtual Classroom project.

---

## COMBINED_UPGRADE_INSTALLATION_GUIDE.txt

GENII-SMART ACADEMY — COMBINED ACCOUNT, PASSWORD, EXAM AND RESULTS UPGRADE
Build based on the uploaded Teacher Marking Fix / School Activity Monitor ZIP.

CONTENTS
- Updated website dashboards and login page
- change_password.html
- database/006_combined_account_and_provisional_results.sql
- supabase/functions/admin-create-user/index.ts (updated)
- supabase/functions/admin-manage-user/index.ts (new)
- supabase/functions/change-own-password/index.ts (new)

BEFORE INSTALLING
1. Make a backup/export of your Supabase database and current website folder.
2. Do not rerun Phase 1, 002, 003 or 004. Those were already applied. The combined SQL safely reapplies 005 if it was installed earlier.
3. Run the supplied Genii_Smart_Academy_Combined_005_006_Upgrade.sql once in Supabase SQL Editor. It includes migration 005 (safe to rerun if already installed) followed by migration 006. Do not run 006 separately if you have already run the combined file.
4. Confirm it completes successfully before replacing the website files.

EDGE FUNCTIONS
Deploy/redeploy all three folders in Supabase Dashboard > Edge Functions:
- admin-create-user
- admin-manage-user
- change-own-password

For these functions, keep the project secrets SUPABASE_URL, SUPABASE_ANON_KEY and SUPABASE_SERVICE_ROLE_KEY configured. The service-role key must remain only in Edge Function secrets, never in browser files. These functions validate the signed-in user and their admin/owner role themselves. If the Dashboard asks about JWT verification, use the same setting as the existing admin-create-user function in this project; the function performs its own auth.getUser() validation.

WEBSITE
Replace the website files with the contents of this ZIP, preserving supabase.js values for your own project. Do not overwrite supabase.js with another project's credentials. Open index.html using the same hosting method you currently use.

FEATURES INCLUDED
- Admin account management: edit name/login ID/class, disable/reactivate, reset password, delete only if protected exam records do not exist.
- Admin-created accounts receive a first-login password-change requirement.
- Existing active teacher/student accounts are also required to change their current password on next sign-in after migration 006.
- Teachers and students can use Change password from their dashboards.
- Password values are sent to Supabase Auth and are not stored in plaintext in application tables.
- Teacher exam edit, disable/reactivate, and delete when there are no attempts. Database trigger blocks deletion when attempts exist.
- Objective submission trigger now calculates provisional objective score and percentage immediately. The result remains provisional until teacher review and release.
- Teacher marking continues to save question marks and release final results.
- Mark edits are captured in append-only mark_change_audit with actor and timestamp.
- Existing school activity monitor remains in place.

IMPORTANT LIMITATIONS / SECURITY NOTES
- Do not disable Supabase Auth email/password sign-in. The browser login uses password authentication with the administrator-issued login alias.
- Public sign-up should be disabled in Supabase Authentication settings. The app itself does not expose a sign-up form, and an unprofiled Auth user cannot enter a role dashboard.
- The admin account reset action lets the administrator set a temporary password. Share it privately with the account holder; they must change it at next login.
- Account deletion is intentionally blocked if the account owns exams or a student has submissions. Disable instead to preserve records.
- Teacher exam deletion is blocked by a database trigger if any submission exists. Disable the exam instead.
- Provisional auto-score is calculated for objective exams only. Theory answers remain for teacher marking.
- This package has passed local JavaScript syntax and ZIP integrity checks only. It has NOT been deployed or tested against the live Supabase project. Verify using a test teacher/student before production use.


PASSWORD MANAGEMENT REPAIR
--------------------------
Teacher and student passwords are now optional to change. First login goes
directly to the correct dashboard; no forced password-change redirect remains.
Users may open Change password from their dashboard whenever they wish.

For a fresh installation, use the corrected database/006_combined_account_and_provisional_results.sql.
For an installation where the previous 006 migration was already applied, run
database/007_optional_password_repair.sql once. This clears the legacy
must_change_password flag and restores current_user_role() so active accounts
are not blocked by that legacy flag.

Deploy the updated Supabase Edge Functions:
  supabase/functions/admin-create-user
  supabase/functions/admin-manage-user
  supabase/functions/change-own-password

Admin password resets continue to use admin-manage-user. Resetting a password
does not force the teacher/student to change it again at next login.
No exam attempts, submissions, marks, questions, or student records are deleted.


EXAM DELETION REPAIR (008)
For an existing installation, run database/008_teacher_delete_unattempted_exams.sql once in the Supabase SQL Editor. This adds teacher delete permission only for exams created by that teacher in an assigned subject/class. Existing database trigger protection continues to reject deletion if any submission/attempt exists. Admin permissions and all existing exam/mark data are preserved.

ANSWER-REVIEW COLOUR UPDATE (Migration 009)
------------------------------------------
To show correct answers in red and the student's selected answers in blue
when a published marked script is opened, run database/009_published_answer_review.sql
once in Supabase SQL Editor. Then upload the updated website files from this package.
The answer-key lookup is restricted to the authenticated student who owns the
submission and only works after result_published is true. Correct answers are not
made available during an active examination or before results are published.

SECURE STUDENT QUESTION DELIVERY (MIGRATION 010)
------------------------------------------------
For the secure-question-delivery update, run database/010_secure_student_question_delivery.sql
once in Supabase SQL Editor AFTER migrations 005–009 have been applied.

Then replace the website files with the updated files in this package. The student
examination page now calls start_student_exam() to let Supabase select the question
set using the exam's difficulty counts and create the attempt with its trusted server
deadline. Students receive only question text, type and options. They no longer read
the questions table directly or receive difficulty values. Resume and published-script
review use a student-owned submission RPC that also omits difficulty.

Migration 010 is additive and does not delete or rewrite existing accounts, questions,
exams, submissions, marks or results. It blocks direct student-side submission creation;
new attempts must be created through the secure RPC. Keep the service-role key out of
all browser files.

After applying it, test with a test student account: start an objective exam, confirm
that no difficulty field is returned in the browser's question payload, save and resume,
submit, then publish a result and open the marked script. Also confirm that a student
cannot select rows directly from public.questions. Teachers and admins should still be
able to manage the question bank. This package has not been tested against your live
Supabase project; verify with test accounts before a live examination.

---

## COMBINED_UPGRADE_TEST_CHECKLIST.txt

POST-INSTALLATION TEST CHECKLIST (use test accounts first)

1. Admin login
   - Sign in as admin.
   - Open Manage teacher and student accounts.
   - Edit a test user's name and login ID.
   - Disable the test account; confirm it cannot sign in.
   - Reactivate it.
   - Reset its password; sign in with the temporary password and confirm it is redirected to Change password.
   - Change password; confirm dashboard access returns.

2. Student provisional result
   - Use a test objective exam and a test student.
   - Submit answers.
   - Confirm the student sees Provisional Result with score and percentage immediately.
   - Confirm the result is not labelled Final and result_published remains false.
   - Have the teacher review marks and save.
   - Confirm the student then sees Final Result and can view the marked script.

3. Theory result
   - Submit a theory exam.
   - Confirm no automatic objective score is shown as a final result.
   - Teacher marks and releases the result.
   - Confirm the student sees the final result.

4. Teacher exam controls
   - Edit an exam with no attempts.
   - Disable and reactivate it.
   - Start a test attempt, then confirm settings cannot be edited and the exam cannot be deleted.
   - Confirm disabling does not delete the attempt.

5. Audit
   - Confirm admin activity monitor records login, account changes, exam changes, submissions and result actions.
   - Confirm mark_change_audit records teacher, time and old/new mark values.

Do not use a real student's account for destructive tests.


PASSWORD MANAGEMENT REGRESSION TESTS
[ ] Existing teacher signs in with the existing password and lands on teacher dashboard.
[ ] Existing student signs in with the existing password and lands on student dashboard.
[ ] Newly created teacher/student can sign in without a forced password-change screen.
[ ] Teacher can optionally change password using current-password verification.
[ ] Student can optionally change password using current-password verification.
[ ] Incorrect current password is rejected with a clear message.
[ ] Admin can reset a teacher password and the teacher can immediately sign in with it.
[ ] Admin can reset a student password and the student can immediately sign in with it.
[ ] Reset passwords do not trigger a compulsory password-change redirect.
[ ] Admin login and Admin dashboard remain functional.
[ ] Existing exam attempts, submissions, marks and student records remain present.

- [ ] Teacher can delete an exam they created when no student has started/attempted it.
- [ ] Teacher cannot delete an exam after any student attempt; existing attempt and marks remain intact.
- [ ] Teacher cannot delete another teacher's exam.
- [ ] Admin delete permissions remain unchanged.

---

## CONSOLIDATED_DEC15_CORRECTION_NOTES.txt

GENII-SMART ACADEMY CBT — CONSOLIDATED CORRECTION RELEASE

This package is based on the latest full data-efficient/session-stability build, with the following corrections applied:

1. NAVIGATION RESTORED
   - Restores the original fully visible navigation links on Admin, Teacher and Student dashboards.
   - Navigation menu items are not grouped into collapsible dropdowns.
   - The mobile sidebar open/close button remains available on small screens.

2. PAGE CONTENT SECTIONS
   - Individual dashboard content sections have their own Collapse/Expand control.
   - Collapsing one content section does not collapse navigation or other sections.
   - Sections open by default. The active exam panel and current-exam home panel are not wrapped in a collapse control.

3. TEACHER SUBJECT ORGANISATION
   - Teacher subjects are sorted by the class prefix in each subject name, then by class level and subject name.
   - Subject options are grouped with optgroup headings in manual question entry, bulk question upload, and exam creation.
   - My Subjects is also grouped by class.
   - This is a presentation-only change. It does not alter teacher assignments, subject IDs, questions or student enrolments.
   - The question pool follows the selected, already sorted exam subject.

4. SESSION STABILITY
   - Automatic inactivity sign-out is disabled for Admin, Teacher and Student. Users sign out only when they choose Sign out or their authentication is otherwise revoked.
   - Supabase automatic token refresh remains enabled.
   - Student exams remain governed by their configured server-side deadline, not the sign-in inactivity policy.
   - Before manual sign-out, the student page caches the active attempt and waits for pending answer saves when online.
   - Supabase automatic token refresh remains enabled.
   - Authentication storage remains tab-scoped in sessionStorage; only the last-activity timestamp is shared between same-origin tabs.

5. DATA AND EXAM FEATURES
   - Retains the data-efficiency changes, lazy-loaded teacher sections/question bank, local answer caching, current exam workflows, retake support and reporting features from the session-stability source package.
   - SQL migrations 024 and 025 are included as files. Run them only if not already applied; do not rerun successful migrations unnecessarily.

DATABASE
- No new SQL migration is required for the navigation, page-section controls, teacher subject sorting or inactivity policy changes in this release.
- Existing migrations 024/025 remain separate and should only be applied if still pending.

QA LIMITS
- Static JavaScript syntax, selector wiring, subject-ordering logic and ZIP integrity are checked in this release.
- Live Supabase authentication, Edge Functions, student exam submission, parent report delivery and actual browser/device behaviour require testing against the school's live environment. They are not represented as live-tested here.

NAVIGATION HOVER CONTRAST FOLLOW-UP
- Sidebar navigation links now use fully opaque solid backgrounds and white text in normal, hover, focus, and active states.
- Hover uses a solid blue background with a clear teal edge marker; it no longer relies on translucent rgba hover fills.
- Applied centrally in styles.css for Admin, Teacher, and Student dashboards.

---

## DASHBOARD_ORGANISATION_AND_STUDENT_EXAM_VISIBILITY_UPDATE.txt

GENII SMART ACADEMY CBT — DASHBOARD ORGANISATION & STUDENT EXAM VISIBILITY UPDATE

Implemented in this package:
1. Admin sidebar navigation grouped into seven collapsible sections.
2. Teacher sidebar navigation grouped into six collapsible sections.
3. Student sidebar navigation grouped into five collapsible sections.
4. Student navigation order now starts with Subjects, then Current Exams; Expired Exams is last.
5. Student current exam cards display the teacher-created examination title and the subject separately.
6. Student examination-taking screen displays the examination title and subject.
7. Student result history and marked-result view display the examination title and subject.
8. Submission confirmation identifies the examination title and subject.
9. Student examination retrieval explicitly fetches the student's subject assignments and the student's targeted-retake grants before fetching eligible published examinations.
10. Student dashboard refreshes examination lists when the page is restored or the browser tab becomes visible again.
11. Existing examination, answer saving, timer, retake, marking, report and Supabase functions have been retained.

IMPORTANT DATABASE NOTE:
- 024_fix_selected_retake_start_union_order.sql is included. If the live CBT Supabase project has only had SQL 023 applied, run SQL 024 in the CBT project's Supabase SQL Editor to fix the selected-retake UNION/ORDER BY error.
- Do not run CBT SQL files in the separate Virtual Classroom Supabase project.
- The student dashboard can only display rows that the live Supabase Row Level Security policies permit the signed-in student to read. This front-end update uses student_subjects and exam_retake_access as the eligibility sources, but a live database/RLS test requires access to the school's Supabase project.

LOCAL QA:
- Inline JavaScript syntax checked for all three dashboards.
- All sidebar links checked against existing page anchors.
- Confirmed all original Admin and Teacher navigation destinations remain present.
- Confirmed SQL 024 remains included.

LIVE QA LIMITATION:
No live Supabase credentials or student accounts were provided, so actual multi-device and RLS behavior could not be exercised against the production database. Test with at least two student accounts and compare their assigned subjects on phone and computer after publishing.

---

## DATA_EFFICIENCY_UPGRADE_NOTES.txt

GENII SMART ACADEMY CBT — DATA EFFICIENCY UPGRADE

This release reduces avoidable data use without changing database schema or requiring a new SQL migration.

CHANGES
1. Teacher dashboard no longer downloads the entire question bank, exam list, scripts, timetable and security activity on first login. Large sections load only when opened.
2. PDF.js, SheetJS (Excel/XLS), and Mammoth (DOCX) are no longer downloaded on every teacher login. The matching reader is downloaded only when the teacher chooses to parse that file type; CSV uses a small built-in parser and needs no extra library.
3. The teacher question bank no longer re-fetches already-linked questions through the legacy subject-name query; that compatibility query now retrieves only rows with no subject_id.
4. Admin monitoring, security activity, audit history, promotion history, academic reports, weekly parent-report contacts, timetable and parent-delivery history load only when the relevant section is opened.
5. Admin class and subject lists request only the fields the dashboard uses.
6. Student weekly PDF signed links are created only when the student clicks a report, rather than creating a signed URL for every report on dashboard startup. Student timetable and saved PDF list are deferred until opened.
7. Student exam start/resume queries request only the exam/submission columns needed by the exam screen.
8. Large handwritten script photos are resized to a maximum 1,800-pixel edge and JPEG-compressed where this reduces file size; PDFs and Word files are preserved unchanged.
9. Student answer autosave waits 1.8 seconds after the latest edit (local device cache is still updated immediately), and writes the canonical answers_log JSON once rather than uploading the same answer JSON into both answers and answers_log columns. Pending saves are flushed when the student hides the exam tab, reconnects, manually saves, or submits.

SAFETY NOTES
- No exam duration, deadline, eligibility, retake, scoring, submission, or RLS policy was changed.
- No SQL migration is required for this data-efficiency release.
- The app still requires internet access for live Supabase authentication, exam delivery, synchronisation and final submission.
- The browser's local answer cache is preserved; it is not a replacement for confirmed server saves. Students should wait for the save confirmation before closing the exam.

VALIDATION
Run the normal school test checklist before publishing: admin login, teacher question bank and exam creation, file import for PDF/DOCX/XLSX, student start/resume, autosave, offline/reconnect, submit, retake, marking, parent report and dashboard section navigation.

---

## DESIGN_REVIEW.txt

INTERFACE REVIEW — CBT PORTAL
=============================

The previous interface was functional-looking but visually basic: a flat page
background, simple rectangular cards, limited spacing hierarchy, and minimal
mobile-specific styling.

This revision applies a consistent visual system across all four pages:
- Deep navy school-portal header with a subtle brand motif.
- Soft blue/teal ambient page background.
- Rounded white cards, light borders and restrained shadows.
- Clear heading hierarchy and colored section accents.
- Consistent form controls, focus rings, button states and status pills.
- Responsive single-column layouts on narrow screens.
- Horizontal table overflow on small devices.
- Reduced-motion support and stronger keyboard focus visibility.
- No external image or font dependency; styling remains self-contained.

This is a visual polish pass, not a live usability certification. The pages
still need browser testing at desktop and mobile widths, plus end-to-end testing
against the live Supabase project. Some data-heavy screens may benefit from
further refinement after real school data is loaded.

---

## EXAM_DELETION_REPAIR_NOTES.txt

GENII-SMART ACADEMY CBT — EXAM DELETION REPAIR

Root cause
The original database RLS policy allowed exam deletion only for admins. The teacher dashboard displayed a Delete action, but Supabase silently filtered teacher DELETE requests because teachers had no matching DELETE policy. This made the button appear ineffective.

Repair
1. Added database/008_teacher_delete_unattempted_exams.sql.
2. Teachers may delete only exams they created and only where they are assigned to that subject/class.
3. The existing database trigger still blocks deletion whenever any submission exists, including an in-progress attempt. Admin deletion policy is untouched.
4. The teacher dashboard now verifies that a row was actually deleted and displays clear success/error messages.

Installation
For the live database, run database/008_teacher_delete_unattempted_exams.sql once in Supabase SQL Editor. Then replace the website files with this updated package (or at minimum replace teacher_dashboard.html). No existing exams, submissions, marks, or student records are deleted by this migration.

Validation
The migration is additive and preserves the existing attempt-protection trigger. Test with a newly created exam that has no student attempt, then test an exam with a student attempt and confirm the latter is blocked.

---

## EXAM_DUPLICATE_AND_RETAKE_UPDATE.txt

GENII-SMART ACADEMY CBT — EXAM DUPLICATION / RETAKE UPDATE

Teacher dashboard update:
- Added “Duplicate for retake” to each examination in the teacher's examination list.
- The duplicate copies the original exam settings and linked question pool into a NEW examination record.
- The new copy is published immediately and has no inherited start/end dates, so expired scheduling on the original does not block the retake.
- Students who already attempted the original can take the new copy because it has a new examination ID and therefore a separate attempt record.
- Original student submissions, answers, scores and marks are not changed.
- Existing “Reactivate” continues to republish the SAME examination. Students who already attempted that same exam remain blocked from starting another attempt; use “Duplicate for retake” for them.
- The teacher is asked to confirm before creating the retake copy. If copying its question links fails, the incomplete copy is deleted.

DATABASE:
No new SQL migration is required for this feature. It uses the existing exams, exam_questions and submissions tables and the existing start_student_exam RPC. Keep the previously deployed SQL 022 flexible difficulty migration in place.

TESTING:
JavaScript syntax check passed. A live Supabase end-to-end test requires the school's connected project and teacher/student accounts.

---

## EXAM_QUESTION_COUNT_DISPLAY_FIX.txt

GENII SMART ACADEMY — EXAM QUESTION COUNT DISPLAY FIX

Change:
- Teacher Dashboard exam list now retrieves the existing exams.question_limit value.
- Each exam card displays “N questions per student” beside the subject, duration and exam type.
- Older exam records with no saved question_limit show “Question count not recorded” rather than a misleading zero.

Important:
- Exam creation already saves question_limit as the number each student receives.
- This is a front-end display fix. No database migration is required.
- It does not change the selected question-bank pool or exam delivery logic.

Deployment:
- Replace the existing teacher_dashboard.html in the deployed site with this updated file.
- No SQL script needs to be run for this change.

---

## EXAM_SECURITY_TEST_CHECKLIST.txt

GENII-SMART ACADEMY CBT — EXAM SECURITY TEST CHECKLIST

Before live use, install 018_exam_security_monitoring.sql and deploy the website files. Use a test student account and a short test examination.

1. Start/resume gate
- Click Start examination.
- Confirm the browser requests full-screen mode before the exam starts.
- Deny full-screen and confirm the exam does not start.
- Allow full-screen and confirm the exam starts.

2. Focus and tab switching
- Switch to another browser tab, then return.
- Confirm a warning appears and the event is recorded.
- Confirm one tab switch is counted once even if both TAB HIDDEN and WINDOW BLUR are recorded.
- Repeat until three counted violations are reached; confirm the exam submits and the server confirms submission.

3. Full-screen exit
- Exit full-screen while an exam is active.
- Confirm FULLSCREEN EXIT is recorded and counts as a violation.

4. Restricted actions
- Try right-click, copy and cut in the exam page; confirm they are blocked and recorded.
- In an objective exam, try paste; confirm it is blocked and recorded.
- In a theory exam, confirm normal answer typing remains available; paste is not blocked by the page-level paste handler.

5. Randomization and marking
- Start the same test exam with two different student accounts.
- Confirm question order differs where the random selection allows it.
- Confirm MCQ option display order is shuffled while the original option-to-answer mapping remains correct.
- Submit and confirm objective auto-marking still awards the correct score.

6. Teacher/Admin security reports
- Sign in as the teacher who created the exam and refresh Exam security activity.
- Confirm the student's name, exam, counted violations and event timestamps appear.
- Sign in as Admin and confirm school-wide security events appear.

7. Session and interrupted-exam continuity
- Leave Admin, Teacher and Student accounts idle for more than 60 minutes; confirm automatic sign-out does not occur.
- Confirm manual Sign out still works.
- During a student exam, answer questions and move to a later question, then use Sign out.
- Sign back in on the same device and resume the in-progress attempt; confirm saved answers and the last viewed question are restored.
- Confirm the attempt remains in_progress and has not been submitted by sign-out.
- Confirm the configured exam deadline continues to apply and is not paused by sign-out.

IMPORTANT: Browser security signals are deterrents and audit records, not conclusive proof of misconduct. Three-violation auto-submit requires internet connectivity and successful server confirmation. Test before a live examination.

---

## EXAM_SECURITY_UPDATE_README.txt

GENII-SMART ACADEMY CBT — EXAM SECURITY UPDATE

WHAT THIS UPDATE ADDS
- Requires browser full-screen mode before a student can start or resume an examination.
- Records tab-hidden, window-blur, full-screen exit, right-click, copy/cut, restricted shortcuts and objective-exam paste attempts.
- Groups the tab-hidden + window-blur signals from one focus change so they are not double-counted.
- Warns the student after each recorded violation and automatically submits after 3 counted violations.
- Shuffles selected question order (already performed by the secure database start function) and shuffles MCQ option display order per attempt while retaining each option's original answer label for accurate marking.
- Teacher and Admin security dashboards can review recorded incidents; teacher view includes counted violation totals and timestamps.
- Disables automatic inactivity sign-out for all roles. Supabase auto-refresh remains enabled.

DATABASE STEP — REQUIRED ONCE
1. Back up the existing Supabase database first.
2. Open Supabase Dashboard > SQL Editor.
3. Run 018_exam_security_monitoring.sql once.
4. Do not rerun migrations 001–017 and do not install any Virtual Classroom SQL here.
5. Confirm the migration succeeds before deploying the website files.

DEPLOYMENT
- Upload the contents of this CBT package to the existing CBT hosting directory, replacing the previous website files.
- Keep the current CBT Supabase URL, publishable/anon key and existing Edge Functions unchanged.
- Hard-refresh the site after deployment.

IMPORTANT LIMITATIONS
- Browser monitoring is a deterrent and audit trail, not proof of cheating. A browser cannot reliably detect a student using another phone/computer or prevent all external assistance.
- Full-screen mode can still be exited; the app records it and applies the violation rule. Some browsers/devices may not support full-screen mode.
- Automatic submission requires an internet connection and successful server confirmation. If offline, the app reports the issue and keeps the answer cache for retry; the three-violation rule cannot be guaranteed while offline.
- Test with a dedicated student account and a short unpublished/test exam before using this with a live class.

---

## EXAM_STUDENT_DESELECTION_GUIDE.txt

GENII SMART ACADEMY CBT — EXAM STUDENT DESELECTION

WHAT CHANGES
- Teachers and administrators can open Manage student access for an examination.
- Every active student assigned to that exam's subject is selected by default.
- Untick only the students who should not see that particular examination.
- Select all and Deselect all are available for convenience.
- Save student access to apply the list to that examination only.
- No Morning/Afternoon labels, reusable categories, or student groups are created.

SECURITY AND DATA SAFETY
- Excluded students are hidden from Current Examination and Expired Exams.
- Excluded students cannot start the exam through a direct link or direct start request.
- An excluded student cannot resume an in-progress attempt through the question-delivery RPC.
- Submitted results remain available. Subject assignments and other exams are unchanged.
- Saving an empty exclusion list means all active students assigned to the subject can see the exam.

DEPLOYMENT
1. Run 028_exam_student_deselection_control.sql in the CBT Supabase SQL Editor.
2. Publish the complete contents of this folder to the existing Genii Smart Academy CBT Netlify site.
3. Do not run the old category migration 027_teacher_student_categories.sql. This release does not use categories.
4. This migration is additive and safe to re-run; it does not delete or rewrite existing submissions, answers, marks, results, or student-subject assignments.

VALIDATION
Static JavaScript syntax checks and ZIP integrity checks are included in the release QA. The migration and UI still require testing against the live CBT Supabase project with a teacher, administrator, included student, and excluded student account.

---

## EXAM_STUDENT_DESELECTION_QA.txt

EXAM STUDENT DESELECTION RELEASE — STATIC QA

Passed:
- JavaScript syntax validation for teacher_dashboard.html inline scripts.
- JavaScript syntax validation for student_dashboard.html inline scripts.
- JavaScript syntax validation for admin_dashboard.html inline scripts.
- No duplicate HTML IDs in the three modified dashboards.
- Teacher access dialog defaults all eligible roster students to selected.
- Teacher has Select all / Deselect all and saves the exclusion list through the secure RPC.
- Administrator has a school-wide examination access section with the same controls.
- Student dashboard filters excluded exams, including excluded in-progress entries.
- SQL authorizes teacher/admin only, validates teacher ownership and subject assignment, and supports administrator access.
- Targeted retake roster is limited to students already granted that retake.
- SQL blocks excluded students from creating a submission directly and from resuming an excluded in-progress attempt through question delivery.
- No teacher-created category migration or category UI is included.
- ZIP archive integrity verified after packaging.

Not tested:
- The SQL migration has not been executed against the live Supabase project in this environment.
- Teacher/admin/student account workflows have not been browser-tested against the live site.
- The final Netlify deployment has not been performed.

---

## EXAM_STUDENT_VISIBILITY_UPDATE.txt

GENII SMART ACADEMY CBT — PER-EXAM STUDENT DESELECTION

Teacher and administrator workflow
1. Open My Examinations (teacher) or Exam student access (administrator).
2. Choose Manage student access beside the examination.
3. All active students assigned to that examination's subject are selected by default.
4. Untick students who should not see that particular examination.
5. Use Select all or Deselect all if needed, then Save student access.

Effect
- The saved exclusion list applies to this examination only.
- Excluded students are hidden from Current Examination and Expired Exams.
- The database blocks excluded students from starting through a direct link or direct start request.
- Excluded students cannot resume an in-progress attempt through the question-delivery RPC.
- Submitted results remain available. Subject assignments, other examinations, attempts and results are not deleted or rewritten.
- An empty exclusion list means all active students assigned to the subject can see the examination.

Deployment
Run 028_exam_student_deselection_control.sql once in the CBT Supabase SQL Editor, then publish the complete site folder. No Morning/Afternoon categories, teacher-created categories, or student groups are added.

---

## FILE_MANIFEST.txt

GENII-SMART ACADEMY CBT — FINAL RECHECKED PACKAGE MANIFEST

AUTHORITATIVE WEBSITE FILES
- index.html
- admin_dashboard.html
- teacher_dashboard.html
- student_dashboard.html
- parent-report.html
- change_password.html
- supabase.js
- shared.js
- styles.css
- _redirects

DATABASE SQL FILES INCLUDED FOR REFERENCE
- Genii_Smart_Academy_Combined_005_006_Upgrade.sql
- 007_optional_password_repair.sql
- 008_teacher_delete_unattempted_exams.sql
- 009_published_answer_review.sql
- 010_secure_student_question_delivery.sql
- 012_question_bank_management.sql
- 013_question_bank_safety_patch.sql
- 015_theory_script_storage_publication_guard.sql
- 016_weekly_parent_reports.sql
- 017_academic_progress_timetable_delivery.sql
- 018_exam_security_monitoring.sql
- 019_parent_report_pdf_share_storage.sql
- 020_weekly_reports_student_accounts_short_parent_links.sql

IMPORTANT DATABASE STATUS
- The school administrator has confirmed SQL 020 ran successfully. Do not rerun SQL 020 for this package.
- This frontend correction adds no SQL migration. Keep the existing CBT database schema and private parent-report bucket policies in place.
- SQL files are retained for reference/history. Do not rerun earlier migrations that have already been applied.
- Keep the CBT Supabase project separate from the Virtual Classroom project.

CURRENT FRONTEND FIXES IN THIS PACKAGE
- Replaced the CDN-dependent html2pdf report builder with an internal SVG-to-image PDF renderer and PDF assembler.
- Added checks for blank report pages and invalid/incomplete PDF output.
- Supports multi-page weekly PDFs and students with no examinations in the selected week.
- The same generated PDF is used for admin download, student-account storage and attachment sharing.
- Fixed the parent short-link page to use the signed_url returned by SQL 020's resolve_parent_weekly_report function.
- Student dashboard lists official stored PDF reports with a download link and retains the weekly report summary.
- Supabase login now uses tab-scoped sessionStorage; the old persistent localStorage auth token is cleared.
- Automatic inactivity sign-out is disabled; authentication remains tab-scoped in sessionStorage.

DEPLOYMENT NOTES
- Publish the complete folder to the existing Genii-Smart Academy CBT Netlify site.
- Keep the current CBT Supabase URL and publishable key. Never put a service-role key in browser files.
- Existing Supabase Edge Functions are not changed by this frontend package; leave the working deployed functions in place.
- Users must sign in again after deployment because the authentication storage has changed.

VALIDATION
- JavaScript syntax checks passed for the app scripts.
- SVG weekly report layouts were rendered and visually inspected, including multi-row and no-examination examples.
- Generated sample PDFs passed signature, PDF parser and multi-page checks.
- ZIP archive integrity is checked after packaging.
- Live Netlify/Supabase/WhatsApp and the school's actual browsers still require post-deployment testing.


EXAM STUDENT DESELECTION RELEASE
- 028_exam_student_deselection_control.sql — teacher/admin per-exam student exclusion control and server-side enforcement.
- EXAM_STUDENT_DESELECTION_GUIDE.txt — deployment and usage instructions.

029_student_visible_exams_rpc.sql — secure student-visible exam feed for dashboard
STUDENT_DASHBOARD_NAVIGATION_AND_EXAM_FEED_FIX.txt — navigation and exam-feed release notes

---

## FINAL_INSPECTION_NOTES.txt

GENII SMART ACADEMY CBT — FINAL STATIC INSPECTION
=================================================

Package inspected: Multi-Subject Assignment Update (single-school build)

Checks completed:
- ZIP archive integrity: passed.
- JavaScript syntax checks across the main HTML pages and shared/browser scripts: passed.
- Multi-subject assignment UI and bulk upsert: inspected; it uses the existing teacher_subjects and student_subjects tables and does not require a new SQL migration.
- Student question delivery RPC: inspected; its return columns are question id, text, type and options, not answer keys or difficulty.
- Submission RPC: inspected; it authenticates the student, checks attempt ownership and is idempotent for already-submitted attempts.
- Edge Function source: inspected; deployment and configured secrets still require verification in the Supabase project.

Reliability correction in this inspection build:
- Student answer autosave now tracks answer revisions and serializes server writes.
- If answers change while a save is in flight, the save loop sends the newer revision before it finishes.
- Manual Save and on-time Submit use the same flush routine.
- Cached answers are queued for synchronization when connectivity returns.
- Duplicate submit clicks are guarded in the student page.

Important limitations:
- These are static/source-level checks, not a live browser or Supabase integration test.
- The application must still be rehearsed using separate Admin, Teacher and Student accounts.
- Before a real examination, verify role access, Edge Function deployment, RLS, objective marking, theory marking, result publication, reports, CSV/PDF export, term/session tools, promotion, bulk registration and multi-subject assignments.
- Test offline recovery on the same device/browser that began the attempt.
- Confirm a current database backup and retain the previous deployed website files for rollback.

SQL:
- The multi-subject assignment change itself requires no new SQL.
- The project package includes migrations 010 and 011 for reference; do not rerun migrations already successfully applied. The user previously confirmed migration 011 succeeded.

---

## FINAL_RELEASE_CHANGELOG.txt

GENII SMART ACADEMY CBT — DASHBOARD NAVIGATION & ADMIN UX UPDATE

Changes in this package:
1. Added sticky, horizontally scrollable navigation links to Admin, Teacher and Student dashboards.
2. Added Admin account-role filter: All accounts, Students only, Teachers only.
3. Updated account management action buttons with distinct colours:
   - Edit: blue
   - Disable/reactivate: amber
   - Reset password: purple
   - Delete: red
4. Removed Easy/Medium/Difficult labels from the student examination question display. Question difficulty remains available internally for the existing randomised difficulty selection logic; it is not printed in the student interface.
5. Added responsive navigation, account filter, action-button wrapping and horizontal table handling for narrow screens.
6. Added section anchors and scroll offsets so navigation does not cover section headings.

Files changed:
- admin_dashboard.html
- teacher_dashboard.html
- student_dashboard.html
- styles.css

No database schema or SQL migration is required for these interface changes.

Validation performed:
- JavaScript syntax check passed for all three dashboard pages using Node.js.
- Navigation target checks passed for all three dashboard pages.
- Confirmed the student question display no longer renders the difficulty label.

Important deployment note:
This is a front-end package review. Live Supabase authentication, RLS, Edge Function behaviour, and real-device/browser testing still need to be verified in the deployed environment.

MIGRATION 010 — SECURE QUESTION DELIVERY
- Moved student question selection and attempt creation into a Supabase SECURITY DEFINER RPC.
- Difficulty is used by the database for objective question selection and is not returned to students.
- Removed student direct SELECT access to the questions table.
- Added owner-checked question retrieval for active attempts and published script review.
- Blocked direct student-side submission inserts so clients cannot choose their own question IDs.
- Preserved existing records and all teacher/admin question-bank access.

---

## FLEXIBLE_EXAM_DIFFICULTY_UPDATE.txt

GENII-SMART ACADEMY CBT — FLEXIBLE EXAM DIFFICULTY UPDATE

Teacher dashboard:
- The 30/40/30 objective difficulty mix remains the recommended target.
- If the selected question pool is short in one or more difficulty levels, the teacher sees a clear warning showing the shortfall.
- The teacher can cancel or confirm and publish anyway.

Student exam delivery:
- Apply 022_flexible_exam_difficulty_selection.sql in the Supabase SQL Editor.
- The RPC first selects as many questions as possible from the requested difficulty levels, then fills any remaining places randomly from other active MCQ/fill-in-the-gap questions in that exam's selected pool.
- The requested total number of questions is still enforced. The exam cannot start if the pool has fewer active objective questions than the requested total.
- No fixed exam duration is introduced.

Deploy the updated site files after applying the SQL migration.

---

## GITHUB_PAGES_DEPLOYMENT_GUIDE.txt

GENII SMART ACADEMY CBT — GITHUB PAGES DEPLOYMENT
=================================================

BEFORE YOU START
----------------
- Keep a backup of the currently working GitHub repository (download its ZIP or create a separate backup branch).
- Confirm that the repository is connected to the CBT Supabase project, not the separate Genii-Smart Academy website/blog project.
- The included supabase.js already points to the CBT project URL. Do not replace it with the website project's URL.
- Migration 014 has already been run. Migration 015 has been run by the administrator. Do not run either migration again during this file deployment.

DEPLOY THE UPDATED PORTAL FILES
-------------------------------
1. Download and extract this upgrade ZIP on your computer.
2. Open the extracted CBT_Complete_Integrated folder.
3. Open your CBT GitHub repository in a browser.
4. Make sure you are on the branch used by GitHub Pages (often main).
5. Upload/replace the portal files from inside CBT_Complete_Integrated at the same repository paths. Do not upload the parent folder as an extra nested folder unless your existing Pages setup already uses that structure.
6. Preserve any repository-specific GitHub Pages workflow/configuration files that are not part of this CBT package.
7. Commit the changes.
8. In GitHub, open Settings > Pages and confirm the configured branch and folder (usually main / root, or the existing configured folder). Do not change this setting unless you know the current deployment uses a different location.
9. Wait for the Pages deployment to finish, then open the existing HTTPS portal URL and hard-refresh it.

CAMERA REQUIREMENTS
-------------------
- Phone camera file input should work in supported mobile browsers.
- The in-page computer webcam requires browser camera permission and a secure HTTPS page (GitHub Pages supplies HTTPS).
- If the browser denies camera permission, use Choose files instead.

POST-DEPLOYMENT TEST
--------------------
Use a test student and assigned test teacher, not real student accounts.
1. Start a theory examination.
2. Type an answer in at least one question.
3. Select several page photos. Check that image previews appear and remove one unclear page.
4. Add a page using the phone camera or webcam where available.
5. Click Upload selected pages/files and confirm the files appear in the uploaded list.
6. Submit the examination.
7. Sign in as the assigned teacher, open the script, view each uploaded page, annotate an image, and save the marked copy.
8. Upload an externally marked PDF/Word copy if testing those formats.
9. Save marks and publish the result.
10. Sign in as the test student and confirm the marked copy is available.
11. Confirm a different test student cannot access the first student's files.

IMPORTANT
---------
A successful GitHub Pages deployment does not prove that Supabase policies and real user uploads work. Complete the authenticated tests above before using the feature in a live examination. Never put a Supabase service-role key in this repository; the browser must use only the existing publishable/anon key.

---

## HELP_CENTRE_README.txt

HELP & DOWNLOADS
The Admin and Teacher dashboards include a Help & Downloads section. It contains the CBT user guide PDF and MCQ, fill-in-the-gap, and theory templates in DOCX, XLSX, and PDF. Excel templates use the exact column headings expected by the bulk question importer. No database migration is required for this static help content.

---

## LIVE_EXAM_AND_TEACHER_EXAM_CREATION_FIX_NOTES.txt

GENII-SMART ACADEMY CBT — LIVE EXAM AND TEACHER EXAM CREATION PATCH

Changes in this patch:
1. Security events (tab hidden, window blur, fullscreen exit, restricted actions) are still logged, but reaching three events no longer automatically submits a student's exam.
2. The attempt timer now recalculates from the saved server-issued submissions.deadline_at each second rather than decrementing a local counter. This avoids timer drift and does not hard-code any duration.
3. Teacher-created exams may have class_id NULL, matching the subject-only assignment workflow. Migration 021 drops the NOT NULL requirement on exams.class_id.
4. start_student_exam now validates the student's assigned subject without requiring the student's class to match the exam class. Existing class_id values on older exams are retained.

IMPORTANT DEPLOYMENT:
- Apply 021_subject_based_exam_creation_and_eligibility_fix.sql in the CBT Supabase SQL Editor before publishing the updated site files.
- Publish the updated HTML/JS files to the existing CBT site.
- Do not apply this migration to the separate Virtual Classroom Supabase project.
- Existing attempts keep their original deadline_at; this patch does not extend or reset an active attempt.
- Exam duration remains editable per exam. No permanent 75-minute setting is introduced.

QA performed locally: JavaScript syntax parsing and SQL text consistency checks. A live Supabase integration test cannot be performed without access to the school's database.

---

## LOGIN_CONNECTION_FIX_NOTES.txt

GENII SMART ACADEMY CBT — LOGIN CONNECTION INITIALIZATION FIX

What was changed:
- Supabase client initialization is now exposed consistently as the browser-global `dbClient` variable for the login page, shared utilities and dashboards.
- Added a clear startup diagnostic if the Supabase JavaScript SDK fails to load, instead of allowing a later undefined-client error to obscure the cause.
- Login now displays a useful connection initialization message when the client is unavailable.

What was preserved:
- Existing Supabase project URL and publishable key in supabase.js were not changed.
- No database tables, policies, RPCs or SQL migrations were changed or added.
- Existing exam expiry display, weekly reports, score sheets, parent contact features, teacher answer review and disabled automatic inactivity logout were retained.

Validation:
- JavaScript syntax checks passed for supabase.js, shared.js, and inline scripts in index.html.
- ZIP integrity check passed.
- This is a static code check only. A live login test against the school's Supabase project is still required.

---

## MULTI_SUBJECT_ASSIGNMENT_UPDATE.txt

GENII SMART ACADEMY CBT — MULTI-SUBJECT ASSIGNMENT UPDATE
=========================================================

WHAT CHANGED
------------
The Admin > Assignments section now supports selecting multiple subjects for one teacher or student and saving them together.

HOW TO USE
----------
1. Sign in as Admin and open Assignments.
2. Select the teacher or student account.
3. Select the class for this assignment batch.
4. Tick all subjects the person should teach or study.
5. Use Select all or Clear selection if useful.
6. Click Save selected subjects.

IMPORTANT BEHAVIOUR
-------------------
- Students are automatically restricted to the class attached to their student account. The class selector is locked for students.
- For teachers, select the class where the selected subjects will be taught. If the teacher teaches the same subjects in another class, repeat the assignment for that class.
- Existing assignment records are preserved. The update uses the existing teacher_subjects and student_subjects tables and their unique constraints.
- This is a website-only change. No new SQL migration is required because the current database schema already supports multiple subject-assignment rows per person.
- Existing subject assignments are not deleted when new subjects are assigned.

DEPLOYMENT
----------
Replace the existing admin_dashboard.html and styles.css with the versions in this package. Other application files and Supabase migrations do not need to be changed for this feature.

TESTING
-------
1. Assign at least three subjects to a test teacher in one save.
2. Sign in as that teacher and confirm all three subject/class combinations appear in the teacher dashboard.
3. Assign at least three subjects to a test student in one save.
4. Sign in as that student and confirm the assigned subjects are available as expected.
5. Try changing the student's class in the assignment form; the class should remain fixed to the student's registered class.
6. Assign the same subjects again; no duplicate assignment rows should be created.

---

## NOT_ATTEMPTED_EXAMS_PARENT_REPORT_UPDATE.txt

GENII-SMART ACADEMY CBT — NOT-ATTEMPTED EXAMS IN PARENT REPORT

The weekly parent report now includes published examinations whose expiry date falls inside the selected reporting week, even when a student has no submission for that examination.

Such a row is labelled NOT ATTEMPTED and includes the comment:
“Student did not attempt this examination before it expired.”

The exam name, subject and expiry date are shown. Score, percentage and grade are left blank; a missed exam is not misrepresented as a submitted exam with zero marks. The report summary also counts exams not attempted. The PDF output includes the same row and comment.

Existing submissions are checked across the student's submission history so an older attempt is not incorrectly labelled as missed merely because it falls outside the selected week's submission date range.

No database schema or SQL changes are included. Existing SQL 020 and the parent PDF storage/short-link workflow remain unchanged. The change is in the admin weekly report generation and PDF rendering. Deploy the full package and test with a student who had an exam expire during the selected week without ever starting it.

---

## OVERALL_QA_REVIEW.txt

GENII-SMART ACADEMY CBT — OVERALL STATIC QA REVIEW
================================================

SOURCE
------
Reviewed the latest uploaded project archive and the subject-only dashboard update.

CHECKS COMPLETED
----------------
- JavaScript syntax validation passed for inline scripts in index.html, admin_dashboard.html, teacher_dashboard.html, student_dashboard.html and change_password.html.
- HTML checks found no duplicate element IDs, broken in-page anchor targets, or labels pointing to missing controls in those pages.
- Subject assignment UI uses subject_id only; it no longer requests or writes a class for teacher/student subject assignments.
- Teacher exam creation sends class_id: null and uses the selected subject_id.
- Student dashboard relies on the database exam visibility policy and no longer filters or displays exams by class.
- Teacher question bank and exam listing are subject-based.
- Admin report class filter/display uses the student's registered profile class, not the exam class.
- Existing student registration and account-edit workflows retain the student's registered class.
- Existing promotion UI explains that subject assignments remain unchanged.
- Supabase browser configuration file was retained unchanged.
- ZIP archive integrity was checked after packaging.

NOT VERIFIED IN THIS ENVIRONMENT
--------------------------------
- No live browser session was available to sign in as Admin, Teacher or Student.
- No live Supabase API calls were made; therefore RLS behavior, Edge Function deployment, storage, and actual exam attempts were not end-to-end tested here.
- The admin-manage-user Edge Function is deployed separately and is not bundled in this website ZIP. Its subject-only assignment action must remain deployed.
- Existing database migrations and the latest subject-only migration were not re-executed by this review. The administrator previously reported the subject-only migration succeeded.

REQUIRED LIVE ACCEPTANCE TESTS
------------------------------
1. Admin assigns one subject to a teacher and to a student without choosing a class in the assignment screen.
2. Confirm the teacher assignment is saved in teacher_subjects and the student assignment in student_subjects.
3. Assign Primary 1–2 Mathematics to a student whose registered class is SS3.
4. Teacher adds questions and publishes an exam for Primary 1–2 Mathematics.
5. Confirm the new exam has class_id IS NULL.
6. Confirm the SS3 student sees and starts that exam.
7. Confirm a student not assigned Primary 1–2 Mathematics cannot see or start it.
8. Submit an attempt, confirm it is saved, auto-marking works for objective questions, and the result workflow remains intact.
9. Confirm teacher can see/mark scripts for students assigned to the same subject even if their registered classes differ.
10. Promote a test student and confirm profile.class_id changes while their subject assignments remain unchanged.
11. Confirm admin reports filter by each student's registered class.
12. Recheck password change/reset, account disable/reactivate, question management, exam edit/delete protections, and mobile layouts.

DEPLOYMENT SAFETY
-----------------
Back up the current website files before deployment. Keep supabase.js configured for the intended Supabase project. Never put a service-role key in browser files.

---

## PARENT_REPORT_SHARING_PREFERENCE_UPDATE.txt

PARENT WEEKLY REPORT DELIVERY — CURRENT BEHAVIOUR

1. Admin generates and saves weekly PDF reports for all active students.
2. The PDF is stored in the student's account and is downloadable from the student dashboard.
3. Admin can send the parent a short WhatsApp link (`/r/CODE`) that opens the PDF directly without requiring the parent to sign in.
4. The short parent link expires after 30 days.
5. “Share PDF attachment” remains available. Supported devices may pass the file to the native share sheet. On ordinary laptop browsers, the teacher must download the PDF and attach it manually in WhatsApp Web; a website cannot silently attach a local file.
6. Download PDF and Print report remain available.

The short link is a bearer link: anyone with the link can open that student's report until it expires. The WhatsApp message is prefilled; the admin must press Send.

UPDATE: PARENT REPORT IMAGE-PAGE FALLBACK
- Run 025_parent_report_image_pages_fallback.sql after SQL 020 in the CBT Supabase project.
- The weekly report generator now saves both the official PDF and flattened JPEG page images.
- The parent-report page displays the JPEG pages directly, which avoids relying on PDF preview support in WhatsApp/in-app browsers. Parents can still open/download the PDF or print the displayed report.
- Regenerate the weekly reports after deploying the updated app and running SQL 025 so image pages are created for each parent link.

---

## PASSWORD_MANAGEMENT_REPAIR_NOTES.txt

GENII-SMART ACADEMY CBT — PASSWORD MANAGEMENT REPAIR

Changes:
1. Teacher/student first login now opens the normal role dashboard.
2. No dashboard guard redirects users to change_password.html.
3. Password changes are optional from the dashboard link.
4. The password page verifies the current password and updates Supabase Auth.
5. Admin-created accounts are not flagged for mandatory password changes.
6. Admin password resets remain available and no longer force a password change.
7. The legacy must_change_password column is retained for compatibility, but it
   no longer blocks login or role-based database access.
8. SQL 007 repairs existing deployments where the original 006 was already run.

Deployment:
- Replace the current website files with this package.
- Deploy the updated admin-create-user, admin-manage-user, and
  change-own-password Supabase functions.
- If the original combined 006 migration has already been applied, run
  database/007_optional_password_repair.sql once.
- If installing fresh, use the corrected combined 005/006 SQL package.
- Do not drop tables or reset student/exam data.

Validation performed:
- Static search for forced first-login redirects and mandatory reset messaging.
- JavaScript syntax checks are included in the build verification where available.
- Live Supabase deployment/authentication must still be tested in the target project.

---

## PASSWORD_PREVIEW_SIGN_IN_UPDATE.txt

GENII-SMART ACADEMY CBT — PASSWORD PREVIEW UPDATE

The shared sign-in page (index.html) is used by Administrator, Teacher and Student accounts.
A Show/Hide button has been added beside the password field. Passwords remain hidden by default.
Selecting Show reveals the password; selecting Hide conceals it again. The control is keyboard accessible
and does not change the login ID, Supabase authentication flow, account credentials, or database schema.

No SQL migration is required.

---

## PDF_AND_SESSION_SECURITY_FIX_NOTES.txt

GENII-SMART ACADEMY CBT — FINAL PDF, STUDENT REPORT AND SESSION FIX

Included in this package:
- Weekly report PDFs are generated locally from the report data as flattened, image-based PDF pages. The old html2pdf CDN dependency has been removed.
- PDF rendering checks that the page contains visible report content before download, upload or sharing. Empty weeks still produce a readable report with a clear no-examinations row.
- The same PDF generator is used for Download PDF, saving the official PDF into the student account, and sharing the attachment.
- Parent WhatsApp sharing continues to support a 12-character short link, with the link valid for 30 days. Laptop WhatsApp Web still requires manual paperclip > Document > select downloaded PDF > Send for direct attachment; the short-link option is the simpler laptop route.
- Fixed the parent-report page to validate the signed_url returned by SQL 020. The resolver does not return storage_path.
- Student dashboard keeps the official PDF reports under My Weekly Report Cards with a download link; it also shows weekly report summaries.
- Supabase authentication now uses tab-scoped sessionStorage and clears the old localStorage auth token. Closing a tab should require a fresh login when the CBT link is opened in a new tab.
- Automatic inactivity sign-out is disabled; authentication remains tab-scoped in sessionStorage.

DATABASE: SQL 020 is already reported successful by the school administrator. Do not run it again for this update. No new SQL is included or required.

VALIDATION LIMIT: JavaScript syntax, package contents and PDF file structure are checked in this environment. The live Netlify site, live Supabase data, WhatsApp delivery, and the user's actual browser must still be tested after deployment.

---

## PHASE1_PHASE4_CHANGELOG.txt

GENII SMART ACADEMY CBT — UPDATE CHANGELOG

- Added database/011_phase1_reliability_phase2_4_school_tools.sql.
- Added server-side idempotent student exam submission RPC.
- Added local answer cache and online reconnection synchronisation to student_dashboard.html.
- Added same-device cached attempt recovery support.
- Added academic session and term administration.
- Added optional academic term assignment to teacher-created examinations.
- Added admin report filters, per-exam rankings, CSV export and printable report cards.
- Added transactional class promotion and promotion history.
- Added CSV bulk account creation using the existing admin-create-user Edge Function.
- Preserved single-school scope and existing records.

---

## PHASE1_PHASE4_INSTALLATION_GUIDE.txt

INSTALLATION GUIDE — GENII SMART ACADEMY CBT
============================================

BEFORE YOU START
----------------
1. Take a fresh Supabase database backup.
2. Confirm that migrations 005, 006, 007, 008, 009 and 010 are already applied (the administrator confirmed this for the current project).
3. Do not rerun old migrations 005–010.
4. Keep a copy of the currently deployed website folder so you can restore it if required.

DATABASE UPDATE
---------------
1. Open Supabase Dashboard > SQL Editor.
2. Open database/011_phase1_reliability_phase2_4_school_tools.sql from this package.
3. Review the SQL, then run it once.
4. Confirm the query completes successfully.
5. The migration is additive: it adds an idempotent submission RPC, academic session/term tables, promotion history, a nullable academic_term_id on exams, and the promotion RPC. It does not delete existing questions, exams, submissions, accounts or results.
6. If SQL reports an error, stop and share the exact error before attempting a manual repair. Do not repeatedly rerun a partially applied migration without inspecting the database state.

WEBSITE UPDATE
--------------
1. Extract the ZIP.
2. Upload the contents of CBT_Complete_Integrated to the same hosting directory as the existing portal, replacing the old website files.
3. Keep your existing Supabase project URL and publishable/anon key in supabase.js. Do not replace it with a different project's credentials.
4. Do not put the Supabase service-role key in any browser file.
5. Confirm the existing Supabase Edge Functions admin-create-user and admin-manage-user remain deployed. Bulk registration uses admin-create-user.
6. Hard-refresh the website after deployment.

FIRST ADMIN CHECKS
------------------
- Sign in as Admin.
- Create an academic session (e.g. 2026/2027), set it current, then create First Term and set it current.
- Refresh the Teacher dashboard and confirm the term appears in the examination form.
- Create a small test exam and attach the term.
- Confirm the Admin reports page can filter the exam by class, exam and term.

SAFE PROMOTION
--------------
- Confirm the destination class already exists and is active.
- Review the source class student list before promoting.
- Promotion moves all active students in the selected source class. It preserves their old submissions/results and old subject-enrolment records, copies existing subject enrolments to the destination class, and writes promotion history.
- Test with a small test class before using the feature for a full cohort.

BULK REGISTRATION CSV
---------------------
Use UTF-8 CSV with these headings:
full_name,login_id,password,role,class_name

Example rows:
Ada Example,STU101,TempPass123!,student,JSS 1
Tunde Example,TCH101,TempPass456!,teacher,

Use unique login IDs and temporary passwords of at least 8 characters. Keep the CSV private because it contains passwords. Delete the local CSV securely after successful account creation and distribute credentials privately. Subject assignments must be made separately in Admin > Assignments.

ROLLBACK
--------
If the new website has an issue, restore the previous website files. Do not drop the new database tables or columns as a first response; they are additive and may already contain academic data. Share the error and inspect the state before any database rollback.


LATEST ADD-ON: Migration 012 enables teacher individual question management. Run 013_question_bank_safety_patch.sql after 012 for final answer-key history and legacy-subject safeguards. See QUESTION_BANK_MANAGEMENT_UPDATE.txt.

---

## PHASE1_PHASE4_RELEASE_NOTES.txt

GENII-SMART ACADEMY CBT — PHASE 1 COMPLETION + PHASES 2–4 UPDATE
================================================================
Scope: one school only. No multi-school tenancy, subscriptions, or SaaS billing.

WHAT IS INCLUDED
----------------
PHASE 1 — SECURITY AND RELIABILITY
- Builds on Migration 010, which moves student question selection to PostgreSQL and returns question text/options without difficulty or answer keys.
- Adds Migration 011 with submit_student_exam(bigint), an authenticated, row-locked and idempotent submission endpoint. Repeated submit requests return the existing submitted state.
- Student answer drafts are cached on the active browser device and synchronised when the connection returns.
- The student screen reports offline/online save state and preserves cached attempt details for same-device recovery.
- The database deadline remains authoritative. A browser clock or local cache cannot extend the server deadline or force unsaved late answers into the attempt.

PHASE 2 — DASHBOARD AND WORKFLOW
- Retains separate Admin, Teacher and Student dashboards with section navigation.
- Retains Admin account filters (All / Students / Teachers) and distinct Edit, Disable/Reactivate, Reset Password and Delete button colours.
- Retains responsive mobile layouts and the student-facing removal of difficulty labels.
- Teacher dashboard can associate a newly created examination with an academic term.

PHASE 3 — ACADEMIC REPORTING
- Admin report view lists published and graded results.
- Filters by class, examination and academic term.
- Calculates positions separately within each examination, with tied students sharing the same rank.
- Exports filtered results to CSV and provides printable report-card pages.
- Only published and graded results are included in ranking/export output.

PHASE 4 — SCHOOL MANAGEMENT
- Admin can create academic sessions and terms, and change the current session/term.
- Exams can optionally be linked to an academic term. Existing exams remain valid and unassigned until edited/replaced.
- Admin can promote all active students from one class to another in a single database transaction.
- Promotion history is recorded. Existing exam submissions/results and old class enrolment rows are retained; subject enrolments are copied to the new class.
- Admin can bulk-create teacher/student accounts from CSV through the existing admin-create-user Edge Function.

IMPORTANT LIMITATIONS / OPERATIONAL NOTES
----------------------------------------
- Offline answer caching is a recovery aid for a live examination in the same browser/device. Final submission requires internet connectivity and server confirmation. Do not promise fully offline sign-in or offline exam start after a browser/device restart.
- If the browser/device is cleared or replaced before cached answers synchronise, unsynchronised local answers may be lost. Keep the exam device open and reconnect promptly.
- Bulk registration creates accounts only. It does not assign subjects; use Admin > Assignments after importing.
- CSV columns: full_name, login_id, password, role, class_name. Student class_name must exactly match an existing class (case-insensitive). Teacher class_name may be blank.
- Report-card printing uses browser print; choose Save as PDF in the print dialog if a PDF is needed.
- Academic term is optional for older exams and for teachers who do not select one.
- Browser focus/full-screen events are monitoring signals, not proof of misconduct.

VALIDATION STATUS
-----------------
- Inline JavaScript syntax checks passed for the HTML pages.
- ZIP archive integrity check is required after packaging.
- SQL was not executed against the school's live Supabase project from this development environment.
- The school administrator confirmed Migration 010 ran successfully. Migration 011 must now be backed up, reviewed, and run once.
- Complete the supplied test checklist using test accounts and a test exam before live school use.

---

## PHASE1_PHASE4_TEST_CHECKLIST.txt

TEST CHECKLIST — COMPLETE BEFORE REAL EXAMINATIONS
==================================================

PHASE 1 — SECURITY / RELIABILITY
[ ] Student cannot SELECT rows directly from public.questions.
[ ] Student starts an exam; the RPC returns question text, type and options only.
[ ] Confirm no difficulty or correct-answer field is present in the student RPC response.
[ ] Starting the same exam again does not create a second submission.
[ ] Student answers are saved to the server while online.
[ ] Disconnect internet during an active test; enter more answers and confirm the page reports local caching.
[ ] Restore internet; confirm the page reports successful synchronisation.
[ ] Refresh/resume online and confirm server-saved answers remain.
[ ] Submit twice (simulate retry); confirm there is only one submitted attempt.
[ ] Let a test attempt expire; confirm the database deadline is authoritative and late unsaved changes are not accepted.
[ ] Confirm objective marks are created by the database and remain unpublished until teacher release.
[ ] Confirm teacher/admin can still manage questions and answer keys.

PHASE 2 — DASHBOARDS
[ ] Admin navigation links reach each dashboard section.
[ ] Admin account filter shows All / Students / Teachers correctly.
[ ] Edit, Disable/Reactivate, Reset Password and Delete actions retain distinct colours and work.
[ ] Teacher dashboard works on desktop and mobile.
[ ] Student dashboard works on desktop and mobile.
[ ] Student screen does not show Easy / Medium / Difficult labels.
[ ] Teacher can still see difficulty in the question bank and exam pool.

PHASE 3 — REPORTING
[ ] Create and mark a test exam; publish the result.
[ ] Admin report view includes only published, graded results.
[ ] Filter by class.
[ ] Filter by examination.
[ ] Filter by academic term.
[ ] Confirm rankings are calculated separately for each exam and tied percentages share a rank.
[ ] Export CSV and open it in Excel/LibreOffice.
[ ] Print report cards or Save as PDF.

PHASE 4 — SCHOOL MANAGEMENT
[ ] Create an academic session and mark it current.
[ ] Create terms and switch the current term.
[ ] Teacher can select an academic term when creating an exam.
[ ] Confirm an exam linked to a term appears under that term in reports.
[ ] Create two test classes and a test student with subject enrolment.
[ ] Promote the test student; confirm profile class changes, subject enrolment is copied, promotion history is recorded, and old results remain.
[ ] Import a small CSV with one student and one teacher test account.
[ ] Confirm invalid rows are reported without preventing valid rows from being created.
[ ] Assign subjects to newly bulk-created accounts.

FINAL LIVE READINESS
[ ] Test separately with Admin, Teacher and Student accounts.
[ ] Use a new test examination, not a live school examination, for all destructive/edge-case checks.
[ ] Confirm backup exists and staff know the exam-day support procedure.

---

## PHASE2_INTEGRATION_REVIEW.txt

CBT COMPLETE INTEGRATED BUILD — PHASE 2 + PHASE 3
==================================================

This folder combines the Phase 2 login/admin foundation with the Phase 3 exam workflow.

PHASE 2 ZIP REVIEW
------------------
The uploaded Phase 2 package was inspected. Its login uses:
  <lowercase-login-id>@cbt-login.example.com
The Phase 3 portal and its admin-create-user Edge Function use the same alias,
so existing Phase 2 account naming is consistent.

The Phase 2 starter Teacher and Student dashboards were placeholders. The
Teacher and Student dashboards in this integrated package replace those
placeholders with the exam creation, exam taking, marking, and results workflows.

AUTHORITATIVE FILES IN THIS PACKAGE
-----------------------------------
- index.html
- admin_dashboard.html
- teacher_dashboard.html
- student_dashboard.html
- shared.js
- styles.css
- supabase.js
- supabase/functions/admin-create-user/index.ts
- database/002_cbt_phase3_alignment.sql

DATABASE ORDER
--------------
1. Phase 1 migration (001_cbt_multi_role_upgrade.sql) must already have run.
2. Back up the Supabase project.
3. Review and then run database/002_cbt_phase3_alignment.sql once.
4. Do NOT run 002_cbt_complete_portal.sql from the earlier, non-aligned package.
5. Do NOT run Phase 1 again.

The Phase 3 alignment migration removes legacy broad policies on questions and
submissions and adds authenticated access policies for the new portal. This is
a security-sensitive change. Test with separate Admin, Teacher, and Student
accounts before using real examinations.

SUPABASE AUTH / LOGIN
---------------------
The bootstrap Admin Auth email must be:
  admin001@cbt-login.example.com
The matching profiles row must use login_id = 'admin001' and role = 'admin'.

The Edge Function creates teacher/student Auth users with the same alias rule.
Store SUPABASE_SERVICE_ROLE_KEY only in Supabase Edge Function secrets.
Never place it in supabase.js or any browser file.

DEPLOYMENT
----------
Deploy the function named admin-create-user and set:
- SUPABASE_URL
- SUPABASE_ANON_KEY
- SUPABASE_SERVICE_ROLE_KEY

Host all top-level HTML, JS, and CSS files together in one web directory.
Open index.html over localhost or HTTPS; do not use file://.

VALIDATION STATUS
-----------------
The package contents were checked for structural consistency against the
uploaded Phase 1 SQL and Phase 2 ZIP. This does not mean the SQL has been run
against the live Supabase project or that the live Auth/RLS behavior has been
verified. Complete the included test checklist before real school use.

---

## PHASE4_RELEASE_NOTES.txt

GENII-SMART ACADEMY — PHASE 4 RELEASE NOTES

Branding
- Login and all role dashboards are branded Genii-Smart Academy.
- Uses the existing calm navy/teal visual theme. No background image is included yet; this can be added later.

Question bank
- Teachers can create Theory, MCQ, and Fill-in-the-Gap questions manually.
- Each new question has Easy, Medium, or Difficult difficulty.
- MCQ and gap answer keys are stored separately from the question table so student question reads do not expose the answer key.
- Gap questions support a main answer plus pipe-separated accepted alternatives.
- Bulk import supports structured Excel/CSV columns: Question, Type, Difficulty, Options, Correct Answer, Accepted Answers.
- PDF and DOCX text import supports numbered questions. For MCQ, put choices on separate lines (A. ..., B. ...) and include Answer: B. For gap questions, include Answer: ... and optional Accepted: answer 2 | answer 3. Scanned PDFs are not OCR-supported; old .doc files are not supported.
- Imports append to the existing bank. Preview, duplicate checks, and removal remain available.

Exams
- Objective exams combine MCQ and Fill-in-the-Gap in one sitting.
- Theory exams are created as separate sessions.
- Teachers select a question-bank pool, student question count, duration, and schedule.
- Objective exams use 30% Easy / 40% Medium / 30% Difficult, with integer rounding for the chosen total.
- Students get a randomized selection from the selected pool and a shuffled order. Their saved question_order is used when resuming.
- Student question number panel allows jumping between questions; answered/unanswered/current states are shown.
- Answers auto-save while the student works; the timer uses the saved deadline and the exam auto-submits at expiry.
- Objective questions are auto-marked by a database trigger. Teacher can review/adjust objective marks and publish the result. Theory remains manually marked 1–10 per question.

Admin
- Added read-only school-wide teacher and student progress summaries in the admin dashboard.

IMPORTANT DATABASE ORDER
1. Phase 1 upgrade must already be applied.
2. Run the updated JSONB-compatible database/002_cbt_phase3_alignment.sql from this package. It removes old public policies and installs the protected submission workflow while supporting the current JSONB question_order and randomized question pools.
3. Run database/003_genii_smart_academy_phase4.sql once.
4. Do not rerun Phase 1 or Phase 3 SQL unnecessarily. Do not delete existing submissions or questions.

NOTES
- This package has passed static JavaScript syntax checks and ZIP integrity checks only. It has NOT been connected to your live Supabase project or tested end-to-end in a browser.
- Keep the existing Supabase URL and publishable key in supabase.js. Never place the service-role key in browser files.
- External PDF.js, Mammoth, and XLSX CDN scripts still require internet access for document import.

EXAM SECURITY: Added append-only exam activity logging for tab/window focus changes, full-screen exits, right-click, clipboard and selected shortcut attempts. Teachers/admins can review events. Events are not automatic proof of misconduct. Apply database/004_exam_security_monitoring.sql after 002 and 003.

---

## PHASE4_TEST_CHECKLIST.txt

PHASE 4 TEST CHECKLIST — TEST WITH A NEW TEST ACCOUNT / TEST EXAM

Database
[ ] Confirm Phase 1 and Phase 3 SQL were already run.
[ ] Run 003_genii_smart_academy_phase4.sql once in Supabase SQL Editor.
[ ] Confirm questions have question_type, difficulty, options, and subject_id columns.
[ ] Confirm exams have exam_type, easy_count, medium_count, difficult_count, randomize_per_student.
[ ] Confirm question_answer_keys table exists and RLS is enabled.

Branding and dashboards
[ ] Login page says Genii-Smart Academy.
[ ] Admin, Teacher and Student dashboards show Genii-Smart Academy.
[ ] Admin monitoring lists teachers and students without signing in as them.

Question bank
[ ] Add one Theory question (1–10 manual marking).
[ ] Add one MCQ with four options and correct option label (e.g. B).
[ ] Add one Fill-in-the-Gap question with a main answer and alternate answer.
[ ] Import a structured Excel/CSV file and verify types, difficulty, options and answer keys.
[ ] Import a numbered DOCX/PDF using the documented Answer:/Accepted: format.
[ ] Confirm old questions remain after new imports.

Objective exam
[ ] Create an Objective exam with both MCQ and gap items in its selected pool.
[ ] Set a test count (e.g. 10 gives 3 easy, 4 medium, 3 difficult) and a short duration.
[ ] Confirm a student sees the combined objective exam.
[ ] Confirm question number panel navigation and answered status.
[ ] Refresh mid-exam; confirm the same selected questions and order resume.
[ ] Confirm answers auto-save and time expiry submits.
[ ] Confirm auto-marked score is correct, then teacher reviews/adjusts and publishes.
[ ] Confirm student sees result only after teacher publishes it.

Theory exam
[ ] Create a separate Theory exam.
[ ] Confirm it is a separate session from Objective.
[ ] Student submits; teacher marks each question 1–10 and provides feedback.
[ ] Teacher publishes result; student can view it.

IMPORTANT: Do not use the previously submitted Week 1 TEST attempt as a destructive test. Preserve existing records.

SECURITY TESTS
[ ] Run database/004_exam_security_monitoring.sql after 002 and 003.
[ ] Start an exam and verify full-screen request.
[ ] Switch tabs and verify a tab_hidden/window_blur event appears.
[ ] Exit full-screen and verify an event appears.
[ ] Try copy/paste/right-click and verify the action is blocked in the exam page and logged.
[ ] Verify the teacher can see events only for their assigned exams.
[ ] Verify admin can see school-wide events.
[ ] Verify students cannot read another student’s events or edit/delete the audit log.
[ ] Confirm that innocent focus loss is reviewed in context and does not automatically penalize the student.

---

## PRIORITY_1_TO_6_IMPLEMENTATION_NOTES.txt

GENII-SMART ACADEMY CBT — PRIORITY 1 TO 6 RELEASE NOTES

1. Technical corrections: teacher question analysis uses question_type (MCQ/fill_gap/theory), flags objective questions with missing answer keys, ranks those unresolved keys for attention, and maps theory marks to each attempt’s own question order. Grade thresholds are evaluated using two-decimal normalized percentages.
2. Student academic progress tracker: published, graded results only; own-student view; average, best score, result count, trend and history.
3. Teacher feedback: the existing mark-scripts workflow already supports per-question feedback and overall feedback; the migration adds a narrowly scoped teacher feedback RPC for future feedback-only use without changing marks.
4. Admin school-wide performance overview: registered student count, published graded result count and school average added to monitoring.
5. Examination timetable: admin can create/delete schedules; teachers see schedules for assigned subjects; students see schedules for their class.
6. Parent report history: logs WhatsApp click-to-chat link openings, not actual message delivery. Click-to-chat has no reliable confirmation that Send was pressed, or that a parent received/read a message.

DATABASE ACTION REQUIRED
Run 017_academic_progress_timetable_delivery.sql once in the correct Genii-Smart Academy Supabase project before using timetable or WhatsApp link-open history. No existing tables are dropped or existing result rows changed.

TEST CHECKLIST
- Verify a teacher's MCQ, fill-in-the-gap and theory question analysis; missing objective key must show a missing-key warning.
- Verify student progress shows only published/graded results for the signed-in student.
- Verify teacher per-question and overall comments appear to the student after publication.
- Verify admin school-wide summary counts/average.
- Create a timetable entry as admin; confirm assigned teacher and correct-class student can view it; confirm other classes cannot.
- Open a parent WhatsApp link; confirm history says link opened, never delivered.
- Re-test parent contact lookup, weekly reports, student report cards, grading colours, login, exam submission and mobile navigation.

---

## PROVISIONAL_AND_FINAL_RESULT_TEACHER_UPDATE.txt

TEACHER PROVISIONAL AND FINAL RESULT UPDATE

What changed
- When a teacher opens a submitted script for marking, the dialog now calculates and displays an objective-only provisional result automatically.
- It shows objective score, percentage, correct answers, wrong answers, unanswered questions, and the number of theory questions still awaiting marking.
- Missing objective answer keys are reported separately and excluded from the provisional score denominator, so they do not unfairly lower a student's score.
- The provisional result is clearly labelled “PROVISIONAL RESULT — NOT FINAL”.
- The existing Save marks and publish result workflow remains responsible for calculating and publishing the final result after teacher marking.

Important
- No database schema or SQL change is required.
- Do not rerun SQL 020 or any earlier SQL for this interface update.
- Student result visibility and the existing result publication controls are unchanged.
- This update is for the Genii-Smart Academy CBT app only. It does not change the Virtual Classroom project.

Teacher test
1. Publish the updated CBT site.
2. Sign in as a teacher and open Mark scripts.
3. Open a submitted exam that contains objective questions (and, if applicable, theory questions).
4. Confirm the provisional objective score and correct/wrong/unanswered counts appear before entering any marks.
5. Mark the theory questions and save/publish.
6. Confirm the final result includes the teacher's marks and is published through the existing workflow.

---

## QUESTION_BANK_MANAGEMENT_UPDATE.txt

GENII SMART ACADEMY CBT — INDIVIDUAL QUESTION BANK MANAGEMENT

WHAT IS NEW
- Teachers can view individual questions in each assigned subject bank.
- Search question text and question type.
- Edit question wording, type, difficulty, options and objective answer keys.
- Disable questions so they are excluded from future student exam attempts; re-enable them when needed.
- Delete questions that are not attached to an examination. Questions attached to an examination are protected and should be disabled instead.
- Existing question banks and exam pools are retained. The accumulated question bank remains available.
- Disabled questions are excluded server-side when a student starts a new attempt. Questions in an already-started attempt remain available when the student resumes.
- Question content and answer keys used by an attempted examination are locked to protect historical results.

DATABASE INSTALLATION — REQUIRED
1. Open Supabase SQL Editor for the existing Genii Smart Academy project.
2. Run 013_question_bank_safety_patch.sql (provided at the package root and in database/). Migration 012 was already applied for this release; migration 013 hardens answer-key history protection and supports legacy subject-linked answer keys.
3. Confirm the query completes successfully before deploying the website files.

DEPLOYMENT
Replace the existing website files with the files in CBT_Complete_Integrated, preserving the current Supabase project URL and public anon key in supabase.js. Do not reset or recreate the database.

IMPORTANT
This update is additive. It does not delete existing questions, answer keys, exams, submissions, accounts or results. Test edit/disable/delete on a newly added test question first.

---

## QUESTION_BANK_WEEKLY_USAGE_GUIDE.txt

GENII SMART ACADEMY CBT — QUESTION BANK AND WEEKLY ADDITIONS
===========================================================

HOW THE CURRENT QUESTION BANK WORKS
-----------------------------------
Questions are stored in a continuing bank for each subject. They are not tied to a particular week or term. Therefore:

- Add the JSS1 Mathematics questions for Week 1 to the Mathematics bank.
- In Week 2, choose the same JSS1 Mathematics assignment and add/import the new questions. Week 1 questions remain in the bank.
- Repeat for Weeks 3–10. Each upload adds new questions; it does not replace earlier questions.
- Bulk import checks for duplicate question text in the subject bank and skips duplicates by default. Untick that option only if you intentionally want repeated copies.
- When creating an examination, choose the subject/class, select the questions that form the pool, and set how many questions each student should receive.
- The database selects the configured number randomly from that pool for each student. Objective exams use the configured 30% Easy / 40% Medium / 30% Difficult distribution; the selected pool must contain enough questions in each difficulty. Theory exams select randomly from the theory pool.

LARGE BANK IMPROVEMENTS IN THIS UPDATE
-------------------------------------
- Question loading now pages through Supabase results in batches of 1,000, rather than silently stopping at the usual 1,000-row response limit.
- Duplicate checking during bulk import also checks the full subject bank, including older subject-name-linked questions.
- The exam question pool has Select all and Clear selection controls, plus a live selected/available count.
- Adding the selected question pool to an exam is sent in batches of 500 rows to avoid one oversized database request.

IMPORTANT CURRENT DESIGN LIMITATION
-----------------------------------
The current database does not store a Week 1–10 label on each question. Questions accumulate in the subject bank, as described above, but the teacher cannot filter the bank by week or topic. If week/topic filtering is wanted later, it should be added as a separate optional metadata feature with a safe database migration. Do not create a new subject or a separate bank for each week just to keep adding questions.

NO SQL REQUIRED FOR THIS UPDATE
-------------------------------
These changes use the existing questions, exams and exam_questions tables. Do not rerun earlier migrations for this update.

---

## README-PARENT-REPORT-SHARING-FINAL.txt

GENII-SMART ACADEMY CBT — PARENT REPORT SHARING

Sharing order
1. Click Share PDF on an individual student's weekly report.
2. The app generates a flattened, image-based PDF in memory. It uses PNG page images to preserve table borders, layout, and grade colours without JPEG artefacts.
3. Where the browser/device supports file sharing, the PDF is handed to the native share menu. Choose WhatsApp, select the parent conversation matching the saved WhatsApp number shown on the report card, and press Send.
4. If direct file sharing is unavailable or fails, the app uploads the PDF to the private Supabase Storage bucket `parent-report-pdfs`, creates a signed download URL valid for 30 days, and opens WhatsApp with that URL addressed to the saved parent number.

Important behaviour and limitations
- The PDF is generated in memory; the Share PDF action does not download it to the teacher's Downloads folder.
- A browser cannot force WhatsApp to select a recipient from the native share sheet. The teacher must select the conversation and verify it against the saved parent number.
- Flattening makes ordinary text editing difficult and preserves the visual appearance, but no PDF/image can be guaranteed impossible to alter (for example, by editing a screenshot).
- The signed download URL expires after 30 days. The parent should download and save the report before expiry.
- Direct file sharing depends on browser and device support. The private-link fallback requires the storage SQL below.

Supabase setup
Run `019_parent_report_pdf_share_storage.sql` once in the SQL Editor of the existing Genii-Smart Academy CBT Supabase project. Do not run it in the separate Virtual Classroom project. The SQL creates/configures a private PDF bucket and staff access policies; it does not replace earlier CBT migrations.

Validation
This package has been checked for ZIP integrity and JavaScript syntax. Live Supabase upload, signed-link access, WhatsApp delivery, and real-device native sharing still require testing in the deployed environment.

---

## README-PARENT-REPORTS-FINAL.txt

GENII-SMART ACADEMY CBT — COMBINED WEEKLY PARENT REPORT WORKFLOW

- Admin generates an individual weekly report for every active student in the selected class or all classes.
- Each report is rasterized into a flattened A4 landscape PDF to preserve its table, borders and grade colours.
- The same PDF is saved in the private student-report bucket and shown on the student's dashboard under My Weekly Report Cards. The student can download their own PDF after signing in.
- Admin can use Download PDF, Share PDF attachment, or Send short WhatsApp PDF link.
- Short links use the Netlify `/r/CODE` route and open a private PDF download without requiring a parent/student login. The link expires after 30 days.
- On a Windows laptop/WhatsApp Web, the browser cannot silently attach a local PDF. The file is downloaded and the admin must attach it manually in WhatsApp Web, or use the short-link option.
- The saved parent WhatsApp number in the CBT app remains the source of truth; teachers do not need to save parents in their phone contacts.

DATABASE STATUS
- SQL 020 has already been confirmed successful by the school administrator. Do not rerun SQL 020.
- SQL 019 and earlier weekly-report migrations remain in place. This frontend package requires no new SQL.
- Do not run any CBT SQL in the separate Virtual Classroom project.

TEST AFTER DEPLOYMENT
- Generate a weekly report for all active students and confirm each PDF is saved.
- Download one PDF and verify that the report is visible and not blank.
- Send a short link to a parent with a saved WhatsApp number. Open it in a private browser and confirm the download works.
- Sign in as a student and confirm only that student's official PDF is shown and downloadable.
- Test PDF attachment sharing separately on a phone and on the laptop.

LIMITATIONS
- The native share sheet cannot force-select a WhatsApp recipient; the admin must verify the chat and press Send.
- The short link is a bearer link: anyone who receives it can open that report until it expires. Share privately.
- Flattening discourages ordinary text editing and preserves appearance, but no PDF or image can be guaranteed impossible to alter.
- WhatsApp opened/clicked does not prove that a message was sent, delivered or read.


PARENT REPORT DISPLAY FALLBACK (SQL 025)
After deploying the image-page update, run 025_parent_report_image_pages_fallback.sql after SQL 020. Regenerate weekly reports so each parent report receives flattened JPEG page images. The parent page displays these images directly and retains the PDF open/download option.

---

## README-PDF-PARENT-REPORTS.txt

GENII-SMART ACADEMY CBT — WEEKLY PDF REPORTS

WHAT THE FINAL WORKFLOW DOES
- Admin generates a weekly report for every active student in the selected class, or all classes.
- The PDF is rendered as a flattened, image-based A4 landscape document. The table, grade colours, and report reference are preserved.
- The app checks the rendered report for visible content and validates the generated PDF before allowing download, upload or sharing. Empty weeks still produce a visible “No examinations attempted” row.
- Download PDF saves the report to the admin's device.
- The same generated PDF is stored in the student's private account. Students see it under My Weekly Report Cards and can download it after signing in.
- Share PDF attachment uses native device sharing when supported. On Windows/WhatsApp Web, download and manually attach the file in the parent chat.
- Send short WhatsApp PDF link opens WhatsApp with a 12-character /r/CODE link. The parent does not need a CBT login. The link expires after 30 days.

IMPORTANT
- SQL 020 has already been confirmed successful by the school administrator. Do not rerun it. This frontend package needs no additional SQL.
- The parent short link is a bearer link: anyone who receives it can access that report until it expires. Share privately.
- The PDF is flattened to make ordinary text editing difficult, but no PDF can be guaranteed impossible to alter.
- WhatsApp does not let a browser silently attach a local file to WhatsApp Web. The admin must select the downloaded PDF and press Send.
- Live Netlify/Supabase/WhatsApp and actual user-browser tests remain necessary after deployment.

---

## README_PHASE1_PHASE4.txt

GENII-SMART ACADEMY CBT — SINGLE-SCHOOL BUILD

This package contains the latest integrated portal files for the single school.
Start with PHASE1_PHASE4_INSTALLATION_GUIDE.txt.
The administrator confirmed Migration 010 completed successfully. Run only
 database/011_phase1_reliability_phase2_4_school_tools.sql for this update.
Do not rerun migrations 005–010.

After SQL succeeds, deploy the top-level HTML, JS, CSS, assets and supabase/
folder together. Preserve the existing Supabase URL and publishable key in
supabase.js. Keep service-role secrets only in Supabase Edge Function secrets.

The package is not live-connected to the school's Supabase instance. Follow
PHASE1_PHASE4_TEST_CHECKLIST.txt with test accounts before production use.


LATEST ADD-ON: Run 012_question_bank_management.sql after migration 010 to enable teacher individual question management. See QUESTION_BANK_MANAGEMENT_UPDATE.txt.

---

## README_PHASE3_ALIGNED.txt

CBT COMPLETE INTEGRATED PORTAL — PHASE 2 + PHASE 3
==================================

This package is aligned to the exact Phase 1 migration file you uploaded:
001_cbt_multi_role_upgrade.sql.

IMPORTANT: Use THIS package in place of the earlier Phase 3 ZIP. The earlier
002_cbt_complete_portal.sql created a different schema (including an "attempts"
table) and does not match Phase 1. Do NOT run that earlier SQL file.

WHAT IS INCLUDED
----------------
index.html                  Login page
admin_dashboard.html        Admin class, subject, account and assignment management
teacher_dashboard.html      Question bank, exam creation, script marking and feedback
student_dashboard.html      Timed exams, saved answers, results and feedback
supabase.js                 Your existing Supabase project URL and publishable key
shared.js / styles.css      Shared browser logic and styles
database/002_cbt_phase3_alignment.sql
                            Migration that aligns the live app to Phase 1 schema
supabase/functions/admin-create-user/index.ts
                            Admin-only account provisioning Edge Function
assets/                      Copies of your original pages, kept for reference

FEATURES
--------
- Admin creates any class and subject name.
- Admin creates Teacher and Student accounts.
- Admin assigns teachers to subjects/classes and students to subjects in their class.
- Teacher adds theory questions to assigned subjects.
- Teacher creates a timed exam for an assigned class/subject and selects questions.
- Student sees published exams assigned to their class/subject.
- Questions are shuffled once at the beginning of each attempt; the database validates
  and saves that order in submissions.question_order and reuses it when resuming.
- The database initializes the attempt timer and student identity; students cannot
  alter the saved question order or grading fields.
- Student answers are saved to submissions.answers and submissions.answers_log.
- Teacher marks each question from 1 to 10; unanswered questions can remain unmarked.
- Maximum score is number of questions multiplied by 10. Percentage is calculated.
- Teacher feedback and per-question feedback are stored; results are published to
  the student after marking.

GRADE DESCRIPTORS
-----------------
1 Very Poor
2 Poor
3 Poor
4 Fair
5 Average
6 Good
7 Very Good
8 Excellent
9 Excellent
10 Outstanding

INSTALLATION — FOLLOW IN ORDER
------------------------------
1. BACK UP YOUR SUPABASE PROJECT before changing database structure.

2. Confirm that Phase 1 (001_cbt_multi_role_upgrade.sql) already ran successfully.
   You told me it completed successfully. Do NOT run Phase 1 again.

3. In Supabase SQL Editor, run:
   database/002_cbt_phase3_alignment.sql

   This migration adds question subject mapping and saved attempt-order/timer fields,
   then replaces the broad legacy policies on questions/submissions with authenticated
   access rules. It does not delete existing questions or submissions.

   If you already ran the PREVIOUS Phase 3 file named
   002_cbt_complete_portal.sql, STOP and do not run this alignment migration until
   the database has been inspected. The two Phase 3 schemas are different.

4. Create the first Admin Auth account:
   - Supabase Dashboard > Authentication > Users > Add user.
   - Email: admin001@cbt-login.example.com
   - Set a strong password and confirm/create the user.
   - Copy the new Auth user's UUID.

5. In Supabase SQL Editor, insert the matching Admin profile. Replace the UUID,
   login ID and full name with your values:

   insert into public.profiles (id, login_id, full_name, role, is_active)
   values ('PASTE-AUTH-USER-UUID-HERE', 'admin001',
           'School Administrator', 'admin', true);

   Use the login ID admin001 on the portal. Do not include the email alias as
   the login ID.

6. Deploy the account-provisioning Edge Function:
   - Supabase CLI: supabase functions deploy admin-create-user
   - Set the function secrets (use your own project values):

     supabase secrets set SUPABASE_URL="https://YOUR_PROJECT.supabase.co"
     supabase secrets set SUPABASE_ANON_KEY="YOUR_PUBLISHABLE_OR_ANON_KEY"
     supabase secrets set SUPABASE_SERVICE_ROLE_KEY="YOUR_SERVICE_ROLE_SECRET"

   The service role secret must be stored only as an Edge Function secret.
   NEVER put it in supabase.js or any browser file.

7. Host this folder on a web server (or run with VS Code Live Server).
   Do not open index.html as a file:// URL. Supabase Auth redirects and browser
   security work more reliably over localhost/HTTPS.

8. Open index.html and sign in as admin001. Create classes and subjects first,
   then create teacher/student accounts, then make assignments.

9. Test one teacher and one student account before importing all school users.

LOGIN ID FORMAT
---------------
The portal converts a login ID such as TCH001 into:
TCH001@cbt-login.example.com for Supabase Auth. The user only types TCH001
and their password on the login page.

SECURITY NOTES
--------------
- The browser contains only the project's publishable/anon key.
- The service_role secret belongs only in Supabase Edge Function secrets.
- RLS protects the new authenticated workflow. Test policies with separate
  Admin, Teacher and Student accounts.
- The existing legacy question and submission policies are replaced by the
  alignment migration. The old pages in assets are preserved for reference;
  they are not the new login/dashboard entry points.
- This is a prepared integration package, not a live test against your Supabase
  project. The actual migration, Edge Function deployment and role tests must
  be completed in your project.

KNOWN LIMITATION FOR THIS FIRST ALIGNED BUILD
---------------------------------------------
The Teacher dashboard supports creating exams from the assigned subject question
bank and marking submissions. Bulk import of questions, exam scheduling UI beyond
start/end date fields, CSV exports, and admin impersonation/preview are not included
in this package yet.


PHASE 2 INTEGRATION REVIEW
--------------------------
See PHASE2_INTEGRATION_REVIEW.txt for the comparison with the Phase 2 ZIP you uploaded and the authoritative files in this package.

---

## README_PHASE4_GENII_SMART_ACADEMY.txt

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

---

## REPORT_CARD_GRADING_UPDATE.txt

REPORT CARD GRADING UPDATE

Applied to both the administrator-generated parent weekly report cards and the student's My Weekly Report Cards dashboard.

Grade bands:
- 75% to 100%: Excellent (green)
- 60% to 74.99%: Good (green)
- 50% to 59.99%: Average (amber)
- 0% to 49.99%: Failed (red)

The score, percentage, and grade are displayed in the corresponding grade colour. Pending or unpublished results do not receive a grade or colour. The weekly published average also displays its grade and matching colour.

No database migration is required. Existing result publication rules and parent-only WhatsApp delivery are unchanged.

---

## SESSION_TIMEOUT_POLICY.txt

GENII-SMART ACADEMY CBT — SESSION STABILITY POLICY
=================================================

SIGN-IN POLICY
--------------
Automatic inactivity sign-out is disabled for Admin, Teacher and Student
accounts. A user remains signed in until they choose Sign out, the account is
revoked/disabled, or the authentication provider rejects the session.
Supabase autoRefreshToken remains enabled. Authentication credentials remain
tab-scoped in sessionStorage; no auth token is moved to localStorage.

STUDENT EXAM CONTINUITY
-----------------------
Student answers are cached locally as soon as they change and are sent to the
server automatically shortly afterwards while online. Before manual sign-out,
the page caches the attempt and waits for pending answer saves. On the same
device, the last viewed question and locally cached answers are restored when
the student resumes an in-progress attempt. The server-side attempt remains
in_progress; sign-out does not submit it.

If the device is offline, the latest answers remain in local browser storage
and synchronise when connectivity returns. Clearing browser data or switching
to another device can remove the local-only question position or any answers
that had not yet reached the server.

EXAM DEADLINE
-------------
The configured exam deadline remains authoritative. This change does not pause
or extend the exam clock, and it does not prevent normal deadline enforcement.
The deadline is separate from sign-in inactivity.

DEPLOYMENT AND TESTING
----------------------
No SQL migration is required for these client-side changes. Test manual sign-out
during an exam, sign back in on the same device, and confirm the in-progress
attempt and saved answers resume without submission. Also test an idle session
for longer than 60 minutes. Live Supabase and real-device testing is still
required before school-wide use.

---

## STATIC_QA_REPORT.txt

GENII-SMART ACADEMY CBT — STATIC QA REPORT

Files checked: 99

PASS — node syntax: shared.js
PASS — node syntax: supabase.js
PASS — inline JS: index.html #1
PASS — inline JS: admin_dashboard.html #1
PASS — inline JS: admin_dashboard.html #2
PASS — inline JS: admin_dashboard.html #3
PASS — inline JS: teacher_dashboard.html #1
PASS — inline JS: teacher_dashboard.html #2
PASS — inline JS: teacher_dashboard.html #3
PASS — inline JS: student_dashboard.html #1
PASS — inline JS: student_dashboard.html #2
PASS — inline JS: student_dashboard.html #3
PASS — inline JS: parent-report.html #1
PASS — inline JS: change_password.html #1
PASS — admin_dashboard.html: no collapsible nav groups
PASS — admin_dashboard.html: nav links resolve: []
PASS — admin_dashboard.html: page-content collapse script last
PASS — teacher_dashboard.html: no collapsible nav groups
PASS — teacher_dashboard.html: nav links resolve: []
PASS — teacher_dashboard.html: page-content collapse script last
PASS — student_dashboard.html: no collapsible nav groups
PASS — student_dashboard.html: nav links resolve: []
PASS — student_dashboard.html: page-content collapse script last
PASS — teacher assignment sorting used
PASS — manual question selector grouped
PASS — bulk upload selector grouped
PASS — exam subject selector grouped
PASS — teacher subjects grouped display
PASS — class-prefix sorting execution test: Primary 1–2 Mathematics
Basic 3 Science
Primary 3 English
Primary 5 Mathematics
JSS1 Mathematics
JSS 2 English
SS1 Physics
SS 2 Biology
SUBJECT SORT TEST PASSED
PASS — automatic inactivity sign-out disabled for all roles
PASS — active exam is not submitted by sign-out
PASS — interaction event listeners
PASS — Supabase auto refresh preserved
PASS — tab-scoped auth storage preserved
PASS — manual sign-out awaits student answer-save hook
PASS — student answers and attempt are cached before sign-out/pagehide
PASS — student resume restores cached question index on same device
PASS — automatic answer-save updates local and server copies
PASS — migration included: 024_fix_selected_retake_start_union_order.sql
PASS — migration included: 025_parent_report_image_pages_fallback.sql
PASS — migration included: 023_selected_student_exam_retakes.sql
PASS — no stale 10-minute logout messaging

TOTAL: 51 passed / 51 checks

Additional navigation hover-contrast check:
- styles.css enforces opaque solid backgrounds and white text for normal, hover, focus, and active sidebar links across all dashboards.
- Hover state uses a solid #32658a background (not transparent rgba).
PASS — automatic logout disabled for all authenticated roles
PASS — manual logout awaits the student's save hook
PASS — pre-logout hook caches answers and active attempt
PASS — pagehide caches answers and active attempt
PASS — answer changes immediately update local cache
PASS — answer autosave updates only in-progress submissions
PASS — same-device resume restores cached current question index
PASS — sign-out path does not invoke exam submission RPC
PASS — Supabase automatic token refresh retained


STUDENT CURRENT EXAMINATION / RESULTS CORRECTION (16 DEC 2026)
- Current Examination navigation now targets #currentExams, not the hidden #examPanel.
- Results has its own #student-results-section destination.
- Expired Exams remains last in student navigation.
- Existing in_progress submissions are merged into Current Examination using their linked exam details.
- In-progress attempts are excluded from Expired Exams and Results.
- Resume is governed by the submission deadline, not the general exam ends_at listing time.
- See STUDENT_CURRENT_EXAM_RESULTS_CORRECTION_NOTES.txt for the root-cause analysis.


EXAM STUDENT DESELECTION RELEASE
- Teacher dialog defaults to all active students assigned to the exam subject; unchecked students are saved as per-exam exclusions.
- Administrator dashboard includes a matching examination access manager.
- Student dashboard filters exclusions from current and expired exam lists, including in-progress entries.
- SQL 028 adds teacher/admin authorization, roster retrieval, atomic save, direct-start trigger protection, and in-progress question-delivery protection.
- JavaScript syntax checks passed for teacher, student, and admin inline scripts.
- Live Supabase/browser end-to-end validation has not been performed.

---

## STUDENT_CURRENT_EXAM_RESULTS_CORRECTION_NOTES.txt

GENII SMART ACADEMY CBT — STUDENT CURRENT EXAMINATION / RESULTS CORRECTION

ROOT CAUSES FOUND IN THE 15 DECEMBER STUDENT DASHBOARD PACKAGE
1. The Current Examination navigation link pointed to #examPanel. That panel is hidden until an exam has already been opened, so the menu did not navigate to the available examination list.
2. Available examinations and results were rendered inside one shared dashboard section. They were not truly separate destinations.
3. The current-exam query built its list from exams currently published and currently assigned to the student. It did not independently preserve every in-progress submission in the current-exam list.
4. An in-progress exam whose general ends_at timestamp had passed was classified as expired, even if its individual submission deadline was still active. The resume handler also rejected it based on ends_at instead of using the attempt deadline.

CORRECTIONS
- Current Examination now has its own section and navigation target immediately after My Subjects.
- Results now has its own section and navigation target.
- Expired Exams remains the final student navigation item and has its own section.
- The student submissions query retrieves linked exam details. Existing in_progress attempts are merged into Current Examination independently of the currently published/assigned exam list.
- In-progress attempts are excluded from Expired Exams and Results.
- Resume uses the existing submission and saved answers. The individual submission deadline remains authoritative; this change does not extend the deadline or submit the attempt merely because the general exam listing window has passed.
- Existing exam records, submissions, answers, and results are not modified by this front-end correction.

DATABASE
No new SQL migration is required for these dashboard/navigation changes. This package retains the SQL files from the previous package; do not rerun migrations already applied to the live database.

VALIDATION
- Student navigation order and target IDs checked.
- Current Examination and Results sections verified as separate.
- In-progress inclusion, expiry classification, and submitted-only Results rendering checked statically.
- Inline JavaScript syntax checks passed for Student, Teacher, Admin, and login pages.
- ZIP integrity check passed after packaging.

LIMITATION
These are static code checks. No live Supabase student account, actual exam attempt, or production browser/device session was available for end-to-end testing. Test using an existing in-progress student attempt before publishing to all students. Do not reset or delete any current submissions.

---

## STUDENT_DASHBOARD_NAVIGATION_AND_EXAM_FEED_FIX.txt

GENII SMART ACADEMY CBT — STUDENT DASHBOARD NAVIGATION + EXAM FEED FIX

WHAT WAS CORRECTED
1. Current Examination now loads the student's eligible exam list through the new
   get_student_visible_exams() database RPC instead of relying on a direct browser
   SELECT from the exams table. The RPC returns published exams the student is
   entitled to see by subject assignment or individual retake grant, while excluding
   students removed from that specific exam.
2. The student exam feed includes expired published exams as well, so the dashboard
   can place them in Expired Exams. The browser still decides Current vs Expired
   using each exam's configured start/end timestamps.
3. Starting and resuming an exam use the exam metadata already returned by the
   secure RPC (or the student's in-progress submission), rather than another direct
   SELECT from exams.
4. Student dashboard content now follows the exact agreed navigation order:
   My Subjects; Current Examination; Results; My Report Cards; My Academic Progress;
   Examination Timetable; Expired Exams.
5. Sidebar navigation now resolves each link to its exact section, scrolls to that
   section, updates the active link, supports browser back/forward, and closes the
   mobile sidebar after selection.
6. Report-card and timetable lazy loading is invoked directly by the navigation
   handler, avoiding a race while the dashboard is still initializing.
7. If the exam feed RPC fails, the Current Examination section displays the actual
   retrieval error instead of only a generic empty message.

DATABASE UPDATE
Run 029_student_visible_exams_rpc.sql once in the CBT Supabase SQL Editor before
publishing this package. Do not rerun SQL 026, 027 or 028. SQL 029 is additive and
uses the already-deployed 023/028 structures.

STATIC VALIDATION
- ZIP archive integrity checked after packaging.
- Inline JavaScript syntax checked for all HTML pages.
- All dashboard hash-navigation targets checked against actual element IDs.
- Duplicate HTML IDs checked.
- Student nav order checked against the visible section order.

LIMITATION
No live Supabase account or browser session is available in this development check.
After running SQL 029, test with one included student and one excluded student before
publishing to Netlify. Confirm the included student sees and starts the exam, the
excluded student cannot see or start it, and each student sidebar link opens its own
section.

---

## STUDENT_EXAM_EXPIRY_DISPLAY_UPDATE.txt

STUDENT EXAM EXPIRY DISPLAY UPDATE

The student dashboard now displays the scheduled examination closing date and time on each available exam card. Dates and times are formatted for Nigeria (Africa/Lagos, WAT).

While a student is taking or resuming an examination, the exam screen separately displays:
- The overall examination closing date/time (when configured).
- The student's individual attempt deadline (when returned by the secure exam-start workflow).

If an exam has no configured ends_at value, the student sees that no closing date/time has been set. This is a display-only update: it does not change exam scheduling, server-side expiry enforcement, submission deadlines, or database schema. Automatic inactivity logout is disabled. Answer autosave, interrupted-attempt resume, answer-review, score-sheet and weekly-report features are retained.

---

## STUDENT_EXAM_FULLSCREEN_CORRECTION.txt

GENII-SMART ACADEMY CBT — STUDENT EXAM ACCESS CORRECTION

This update makes full-screen mode optional for students.
- Students can start and resume exams without requesting browser full-screen permission.
- Leaving the tab, switching apps, losing browser focus, or exiting full-screen does not record a security violation and does not end the exam.
- The exam timer still uses the server-issued submissions.deadline_at value.
- Automatic submission still occurs at the configured deadline, and manual submission remains available.
- Existing automatic answer saving, offline local answer cache, server synchronisation, question selection, and teacher/admin features are unchanged.
- No exam duration is hard-coded. The duration configured for each exam remains in effect.

DEPLOYMENT
1. Replace the files on the existing Genii-Smart Academy CBT site with the contents of this ZIP (publish the repository/site files as usual).
2. No new SQL migration is required for this browser full-screen correction.
3. Do not apply any CBT files or SQL to the separate Virtual Classroom project.

IMPORTANT DIAGNOSTIC NOTE
The browser countdown is based on the database-created submissions.deadline_at. The supplied project files show that the deadline is created by an existing database trigger, but do not include that trigger's creation SQL. This update deliberately does not guess at or overwrite that database logic. If a newly started attempt still shows TIME UP immediately after this browser correction, inspect that attempt's started_at, deadline_at, and its exam's duration_minutes in the CBT Supabase database; the server-created deadline may be incorrect. Existing attempts retain their original deadline and are not extended by this update.

---

## SUBJECT_ONLY_ASSIGNMENT_UPDATE.txt

GENII SMART ACADEMY CBT — SUBJECT-ONLY ASSIGNMENT WEBSITE UPDATE
================================================================

DATABASE STATUS
---------------
The administrator has confirmed that the subject-only Supabase migration completed successfully before this website update.

WEBSITE CHANGES
---------------
1. Admin subject assignment no longer asks for a class. Subjects are assigned directly to a teacher or student.
2. Teacher dashboard loads assigned subjects without class joins or class labels.
3. Teacher question bank and bulk-import selectors use the assigned subject name.
4. Teacher exam creation saves class_id as NULL and uses the selected subject_id.
5. Teacher examination list no longer requires an exam class.
6. Student subject list displays assigned subjects without class restrictions.
7. Student exam list relies on the subject-only exam SELECT policy and no longer displays an exam class.
8. Admin report class filtering and displayed class use the student's registered class, not the exam class.
9. Student account registration and account editing continue to preserve the student's registered class.
10. Promotion continues to update the student's registered class; it does not change subject assignments.

DEPLOYMENT
----------
1. Keep a backup of the currently deployed website folder.
2. Extract this ZIP.
3. Upload/replace the website files with the files in this package.
4. Keep the existing supabase.js configuration for the correct Supabase project.
5. Do not place a service-role key in browser files.
6. Hard-refresh the website after deployment.

IMPORTANT
---------
The website files have passed JavaScript syntax checks and the ZIP integrity check. This does not constitute a live browser test against the school's Supabase project. Complete the test checklist below using test accounts before normal use.

TEST CHECKLIST
--------------
1. Admin assigns one subject to a teacher without selecting a class.
2. Admin assigns that same subject to a student whose registered class is different from the subject's level.
3. Teacher sees the assigned subject by its subject name only.
4. Teacher adds questions to that subject's question bank.
5. Teacher creates and publishes an exam for that subject.
6. Confirm the new exam has a NULL class_id in Supabase.
7. Student sees the published exam even when the student's registered class differs.
8. Student starts, submits and views the result for the exam.
9. Confirm an unassigned student cannot see or start that exam.
10. Promote a test student and confirm their subject assignments remain unchanged.
11. Confirm Admin reports can filter by the student's registered class.

---

## TEACHER_MISSED_EXAM_REPORTING_UPDATE.txt

TEACHER DASHBOARD — MISSED EXAM REPORTING UPDATE

The Generate score sheet and Analyse performance reports now identify students who did not attempt an examination before its expiry.

Generate score sheet:
- Keeps the assigned subject roster so students with no submission are not omitted.
- After the exam end date/time, students with no submission are labelled NOT ATTEMPTED — MISSED.
- Before expiry, students with no submission are labelled Not attempted yet, not as missed.

Analyse performance:
- For an expired exam, loads the assigned subject roster and compares it with submissions.
- Displays the number of students who missed the exam and a separate table with student name, ID, class, NOT ATTEMPTED status, and a follow-up comment.
- Advises the teacher to follow up with the student and parent/guardian. It identifies a participation concern without making an unsupported judgement about the student's character or seriousness.
- Students who have not attempted an exam that is still open are not counted as missed.

No database migration is added. The existing teacher_subject_score_roster RPC and exams.ends_at field are used. Existing submissions, marks, results, and parent reports are preserved.

---

## TEACHER_OBJECTIVE_ANSWER_REVIEW_UPDATE.txt

GENII SMART ACADEMY CBT — TEACHER OBJECTIVE ANSWER REVIEW

Update:
- Teacher script review now loads each submitted question's type and options.
- It loads the matching objective answer key from question_answer_keys.
- MCQ review identifies the student's selected option and highlights the correct option.
- Fill-in-the-Gap review displays the student's response, the main answer key and configured alternatives separately. Only the main key is checked for automatic credit (case and repeated whitespace are ignored); alternatives remain for teacher verification.
- Theory answers remain available for manual marking.
- Existing marks, feedback, publication workflow, student result view and disabled automatic inactivity logout are retained.

No database migration is included or required by this frontend change. The existing question_answer_keys table and teacher read permissions must already be present. If the teacher account receives a permission error when opening a script, review the existing Supabase RLS policy for teacher access to answer keys; do not expose answer keys to students before results are published.

Validation performed:
- JavaScript syntax validation of the teacher dashboard inline scripts.
- ZIP archive integrity validation.

Deployment:
Replace the currently deployed CBT application files with this package after backing up the live version. Test with a teacher account and a submitted objective exam containing both MCQ and Fill-in-the-Gap questions. This package has not been live-tested against the school's Supabase project.

---

## TEACHER_PERFORMANCE_AND_STUDENT_REPORT_CARDS_UPDATE.txt

GENII-SMART ACADEMY CBT — TEACHER PERFORMANCE & STUDENT WEEKLY REPORT CARDS

This update adds two dashboard features using the existing CBT tables. No SQL migration is required.

TEACHER DASHBOARD
- New navigation section: Exam Performance & Reports.
- Each teacher-created examination has an Analyse performance action.
- Shows submitted attempts, average of graded scores, highest and lowest scores, and a 50% performance benchmark (not a school-configured pass mark).
- Lists each student who submitted the examination and their marking/publication status.
- Analyses objective questions using the saved question order, student answer logs and existing answer keys.
- Shows correct, incorrect and blank response counts, option-selection counts and percentages, and the names of students who answered correctly or incorrectly.
- Ranks question analysis items from lowest success rate upward and provides a general classroom-revision prompt.
- For manually marked theory questions, shows the number marked and average mark out of 10 where question-level marks exist.
- Supports printing/saving the analysis as PDF and downloading question analysis as CSV.
- Analysis is restricted to the teacher's own examinations through the existing created_by exam query and database access rules.

STUDENT DASHBOARD
- New navigation section: My Report Cards.
- Displays each student's own weekly report card, grouped Monday–Sunday by submission date.
- Includes examination, subject, date, score, percentage and publication/marking status.
- Published results only are disclosed in the report-card score columns; pending results remain labelled.
- Students can print/save each weekly report card as PDF.
- The report is generated from the same submissions and publication rules used by the administrator's weekly parent report. Parent contact details are not exposed to students.

IMPORTANT NOTES
- The current parent WhatsApp workflow is click-to-chat; an administrator/teacher still has to press Send in WhatsApp and attach the PDF manually when required. The student copy is available in My Report Cards based on the same submitted examination records; the system does not claim that a WhatsApp message was delivered.
- The existing questions table has no topic/category field. Therefore this release analyses individual questions, not aggregated syllabus topics. Reliable topic-level analytics would require adding topic tags to questions (and a small database/UI update).
- The 50% figure is shown only as a general comparison benchmark because this project version has no configurable pass-mark field.
- No database migration is included or required for this update.

---

## TEST_CHECKLIST.txt

CBT PHASE 3 — TEST CHECKLIST

Before testing
[ ] Supabase backup completed
[ ] Phase 1 migration already applied
[ ] 002_cbt_phase3_alignment.sql applied without errors
[ ] First Admin Auth user created and linked to profiles
[ ] admin-create-user Edge Function deployed
[ ] Function secrets set; service_role secret not placed in browser code
[ ] Portal hosted on localhost or HTTPS

Admin test
[ ] Sign in with Admin login ID
[ ] Create two different classes
[ ] Create two subjects
[ ] Create one Teacher account
[ ] Create one Student account with a class
[ ] Assign Teacher to subject + class
[ ] Assign Student to subject + their class

Teacher test
[ ] Sign in as Teacher
[ ] Add two theory questions
[ ] Create and publish an exam for assigned subject/class
[ ] Confirm the exam appears in the question list and student portal

Student test
[ ] Sign in as Student
[ ] Confirm only assigned published exam appears
[ ] Start exam and note question order
[ ] Save an answer, refresh/resume, confirm order and answer are preserved
[ ] Submit exam
[ ] Confirm submitted script appears for Teacher

Marking test
[ ] Teacher marks each question from 1 to 10 (or leaves unanswered blank)
[ ] Confirm total = sum of awarded marks
[ ] Confirm maximum = question count × 10
[ ] Confirm percentage = total / maximum × 100
[ ] Publish result
[ ] Student can view marks and feedback after publication
[ ] Student cannot see marks before result publication

Record any error message exactly, including the page and action that caused it.

---

## THEORY_SCRIPT_UPLOAD_GUIDE.txt

GENII SMART ACADEMY CBT — COMBINED THEORY SCRIPT UPLOAD
=======================================================

WHAT THIS UPDATE ADDS
---------------------
- Students retain the existing typed theory-answer boxes.
- Students can select several handwritten script page photos together, preview image pages, and remove unclear pages before uploading.
- Students can take a photo using a supported phone camera or computer webcam; captured photos join the preview list before upload.
- PDF, DOC and DOCX files are also accepted.
- Uploads are attached to the whole examination attempt, not individual questions.
- Teachers can open original uploaded files while marking typed answers.
- Teachers can draw directly on uploaded image pages with a mouse or touchscreen and save the marked page as a separate PNG copy.
- For PDF and Word files, teachers download/open the original in a PDF/Word editor and upload the marked PDF/Word/image copy.
- Marked copies are accessible to the student from View marked script after the teacher saves marks and publishes the result.
- Original student uploads are retained separately from marked copies.

FILE RULES
----------
- Accepted extensions: JPG, JPEG, PNG, WEBP, PDF, DOC and DOCX.
- Maximum size per file: 15 MB.
- Use clear, readable, upright page photos with good lighting.
- Review the selected page previews and click Upload selected pages/files. You can add more pages later. Manual submission is blocked while selected files remain unuploaded. If time expires, the app attempts to upload selected files before submitting; if the network fails, the student must reconnect and retry.
- Phone capture uses the browser camera file input. The computer webcam button uses browser camera permission and requires HTTPS (or localhost).

INSTALLATION — IMPORTANT
------------------------
1. Make a fresh backup of the CBT Supabase database and keep a copy of the currently deployed CBT portal folder.
2. Confirm this is the CBT Supabase project, not the separate public website/blog Supabase project.
3. Open the CBT Supabase project > SQL Editor.
4. Migration 014 has already been run for this installation. DO NOT run it again.
5. Open database/015_theory_script_storage_publication_guard.sql and run it ONCE. This tightens private-file access so students cannot read script files after submitting until the result is published.
6. Confirm the SQL Editor reports success. Keep the submission-scripts bucket private (public=false).
7. Deploy the updated contents of CBT_Complete_Integrated to the existing CBT portal hosting folder, keeping the current supabase.js URL and publishable/anon key unchanged.
8. Hard-refresh the student and teacher dashboards.

TEST BEFORE SCHOOL-WIDE USE
---------------------------
Use a test student, test teacher and a test theory examination.
1. Start a theory exam as the student.
2. Type answers in one or more answer boxes.
3. Select several JPG/PNG page photos in one selection and upload them.
4. Use the camera control to add another photo if the device supports it.
5. Upload a PDF or DOCX as an additional test.
6. Confirm all uploads appear in the student's upload list and then submit the exam.
7. Sign in as the assigned teacher and open the submitted script.
8. Confirm typed answers and uploaded files are visible.
9. Open an image and draw a mark/comment on it; save the marked copy.
10. Upload a marked PDF or Word file for a document test.
11. Enter question marks and feedback, then save and publish.
12. Sign back in as the student and open View marked script. Confirm marked copies can be downloaded.
13. Confirm a different student cannot see these files.

IMPORTANT LIMITATIONS
---------------------
- Image uploads can be annotated in the teacher browser using mouse or touchscreen.
- PDF and Word originals can be opened/downloaded, but in-browser pen annotation of those document formats is not included in this version. Mark them in a PDF/Word editor and upload the marked copy.
- This development environment cannot access the school's live Supabase database or run a real authenticated student/teacher upload test. The SQL must be run by the school administrator and the test checklist above must be completed before production use.
- Do not share or expose the Supabase service-role key. The browser uses only the existing publishable/anon key.

ROLLBACK / TROUBLESHOOTING
--------------------------
- If the updated front-end has a problem, restore the previous portal files from the backup.
- Do not drop the new table or bucket as an immediate fix; uploaded scripts may already exist. Share the exact error and inspect the database/storage state first.
- If upload fails, check that migration 014 succeeded, the student has an active internet connection, each file is 15 MB or smaller, and its type is supported.

---

## THEORY_SCRIPT_UPLOAD_TEST_CHECKLIST.txt

THEORY SCRIPT UPLOAD — ACCEPTANCE CHECKLIST

[ ] Existing login, dashboards, question banks and objective exams still work.
[ ] Existing typed theory answer fields still save and submit.
[ ] Theory upload panel appears only during theory examinations.
[ ] Multiple image files can be selected together and previewed before upload.
[ ] Student can remove an unclear selected page before upload.
[ ] A student can add further photos using the phone camera input, computer webcam button, or another file selection; camera captures appear in the preview list.
[ ] If the exam timer expires with selected files waiting, the app attempts to upload them before submitting; failed uploads display a retry message.
[ ] PDF, DOC and DOCX files upload successfully.
[ ] Each file has a 15 MB limit and unsupported types are rejected.
[ ] Submit is prevented while a script upload is in progress.
[ ] Teacher can see typed answers and every uploaded file for an assigned exam.
[ ] Teacher can annotate an image with mouse/touch and save a separate marked PNG.
[ ] Teacher can upload a marked PDF/Word file after marking externally.
[ ] Original student files remain unchanged.
[ ] Teacher can save marks and publish the result using the existing marking flow.
[ ] Student can retrieve marked copies from View marked script after publication.
[ ] A different student cannot read or download another student's scripts.
[ ] Existing objective results, theory marks, answer review and result publishing remain intact.

Live database, authenticated upload, and cross-student isolation tests must be completed in the school's Supabase project before production use.

---

## VISUAL_REFINEMENT_QA_REPORT.txt

GENII-SMART ACADEMY CBT
VISUAL REFINEMENT AND STATIC QUALITY REVIEW
Date: 2 December 2026

WHAT WAS UPDATED
- Rebuilt the Admin, Teacher and Student dashboard navigation as a consistent left-side sidebar.
- Added a branded Genii Smart Academy CBT identity block to each sidebar.
- Added active-section highlighting, improved spacing, clearer navigation states and a matching navy/teal visual theme.
- Added a mobile slide-out sidebar with a menu toggle, backdrop dismissal, Escape-key close and automatic close after selecting a section.
- Refined dashboard headers, cards, form controls, buttons, tables, question panels, notices, result dialogs and responsive spacing.
- Kept the existing motivational login page and improved the shared styling of the password page.
- Preserved existing dashboard section IDs and navigation targets.

STATIC CHECKS COMPLETED
- All 11 inline JavaScript blocks across the main pages and auxiliary HTML pages passed Node.js syntax checks.
- All 5 main HTML pages and 3 auxiliary HTML pages parsed successfully.
- No duplicate HTML IDs were found on the checked pages.
- All checked local CSS, image, script and page references resolved.
- styles.css parsed with 223 top-level rules and zero CSS parse errors.
- Feature-presence review passed for: multi-subject assignments; question-bank management; student answer saving/submission reliability; objective answer review; admin reports/CSV export; theory script uploads and camera capture; teacher script annotation/marked-copy upload and result publication.
- Database migrations 014 and 015 remain included in the package. No new SQL migration was added.
- The original Admin report-printing implementation was preserved and its containing JavaScript block passed syntax checking.

DATABASE / SECURITY STATUS
- The user previously confirmed SQL 014 and SQL 015 executed successfully.
- The user previously confirmed the submission-scripts storage bucket is private.
- This package does not change database tables, policies, bucket settings, credentials or Supabase project configuration.
- Do not rerun already-applied migrations 014 or 015.

IMPORTANT TEST LIMITATION
These are source, markup, stylesheet and archive checks. They are not a live browser test and do not prove live Supabase authentication, RLS, uploads, webcam permissions, marking, result publication or cross-student isolation. Before production use, test with separate Admin, Teacher and Student accounts in the school's own Supabase project, using the included THEORY_SCRIPT_UPLOAD_TEST_CHECKLIST.txt and existing test checklists.

---

## WEEKLY_REPORTS_PARENT_WHATSAPP_GUIDE.txt

GENII-SMART ACADEMY CBT — WEEKLY PARENT REPORT WORKFLOW

- Admin generates the selected week's reports for all active students (leave Class = All classes).
- Each student's report is generated as a flattened, image-based PDF. The table and grade colours are preserved.
- The same PDF is saved in that student's private CBT account and appears under My Weekly Report Cards > Official PDF reports published by the school.
- Students can download their own saved official PDF from their dashboard. A separate weekly report summary is also displayed there.
- For each student with a saved parent WhatsApp number, admin can choose “Send short WhatsApp PDF link”. WhatsApp opens with a short HTTPS /r/CODE link that opens the PDF without requiring a student login.
- Parent links resolve to private Storage signed URLs and expire after 30 days. Anyone who receives or forwards the short link can access that specific PDF until expiry. Students can continue to retrieve the report from their authenticated dashboard.
- “Share PDF attachment” uses the device share menu where supported. On a Windows laptop/WhatsApp Web, the PDF is downloaded and the parent chat is opened; the admin must manually attach it using paperclip > Document > select PDF > Send.
- “Download PDF” is available whether or not a parent phone number is saved.

DATABASE STATUS
- SQL 020 has already been run successfully in the Genii-Smart Academy CBT Supabase project, as confirmed by the school administrator. DO NOT run it again for this package.
- No new SQL migration is required for this frontend update. Keep existing SQL 019 and SQL 020 changes in place.
- Never run these CBT SQL files in the separate Virtual Classroom project.

DEPLOYMENT
- Keep the existing CBT Supabase URL and publishable key in supabase.js; do not replace them with another project's credentials or add a service-role key.
- Publish the complete CBT folder to the existing Netlify site. The _redirects file enables the short /r/* route.
- Users will need to sign in again after this update because auth sessions are now tab-scoped.

TEST
1. Admin generates a week with Class = All classes and confirms each report is saved.
2. Download PDF and confirm it opens with the complete report, not a blank page.
3. Send a short link to a parent with a saved WhatsApp number. Review the prefilled WhatsApp message and press Send.
4. Open the short link in an incognito browser and confirm the parent page shows the correct student and a PDF download.
5. A student signs in and sees only their own official PDF and weekly summary; click Download official PDF report.
6. Test Share PDF attachment separately. On unsupported laptop browsers, attach the downloaded PDF manually in WhatsApp Web.
7. Close the student browser tab, open the CBT URL in a new tab, and confirm login is required. Also confirm idle accounts remain signed in; manual sign-out still requires a fresh login.

The parent link is a bearer link, not a login. Do not post it publicly. The app cannot confirm whether a WhatsApp message was sent, delivered, or read.

---

## WEEKLY_REPORTS_STUDENT_ACCOUNT_AND_SHORT_LINKS_GUIDE.txt

GENII-SMART ACADEMY CBT — WEEKLY REPORTS AND SHORT PARENT LINKS

WHAT THE CBT DOES
1. Admin leaves Class as “All classes” and clicks “Generate & save reports for students”.
2. The app creates an individual flattened PDF for every active student in the selected week, including a clear no-examinations row when there were no attempts.
3. Each official PDF is saved in the private Supabase Storage bucket and listed on that student dashboard under My Weekly Report Cards > Official PDF reports published by the school. The student can download their own PDF after signing in.
4. Admin can download each PDF, share the PDF attachment where the device supports it, or send the parent a short HTTPS `/r/CODE` WhatsApp link. The short link resolves to the private PDF and expires after 30 days.
5. A separate weekly summary remains visible on the student's dashboard.

DATABASE STATUS
- The school administrator has confirmed that 020_weekly_reports_student_accounts_short_parent_links.sql ran successfully in the CBT Supabase project. DO NOT run SQL 020 again for this package.
- This update requires no new SQL migration. Keep the existing SQL 019 and SQL 020 changes in place.
- Do not run any of these CBT migrations in the separate Virtual Classroom Supabase project.

DEPLOYMENT
- Upload/publish the complete folder to the existing Genii-Smart Academy CBT Netlify site, replacing the older CBT website files.
- Hard-refresh the site after publishing. Users will need to sign in again because authentication is now tab-scoped.

PARENT SHARING
- “Send short WhatsApp PDF link” opens WhatsApp addressed to the saved parent number. Review the prefilled message and press Send. The link is available for 30 days.
- “Share PDF attachment” uses the device's file-sharing menu when supported. On a Windows laptop/WhatsApp Web, the browser cannot silently attach a local file: download the PDF, open the parent chat, choose paperclip > Document, select the PDF, and press Send.
- The flattened PDF preserves the table and grade colours and makes ordinary text editing difficult, but no PDF can be guaranteed impossible to alter.

TEST AFTER DEPLOYMENT
1. Admin: select a week, leave Class = All classes, and generate reports. Confirm each student's report card says it was saved.
2. Admin: click Download PDF for a student and confirm the downloaded file opens and shows the full report (not a blank page).
3. Admin: click Send short WhatsApp PDF link. Confirm WhatsApp opens with the short HTTPS `/r/CODE` link. Open the link in a private/incognito window and confirm the parent page shows the student's name and the PDF download.
4. Student: sign in, open My Report Cards, confirm only that student's official report appears, and click Download official PDF report.
5. Student: close the browser tab completely, open the CBT URL in a new tab, and confirm login is required.
6. Leave a signed-in account idle for more than 60 minutes and confirm it remains signed in; manual Sign out should still work.

LINK SECURITY
- Parent links use a random 12-character code and expire after 30 days. Anyone who receives or forwards the link can access that specific report until expiry. Do not post report links publicly.
- Students can continue to access their own saved reports after parent-link expiry because their authenticated dashboard creates a fresh short-lived download URL.

VALIDATION LIMIT
The package has been checked locally for JavaScript syntax, SVG report layout, PDF signature, multi-page PDF structure and ZIP integrity. Live Netlify/Supabase/WhatsApp and real-browser behaviour still require the school's post-deployment test above.

---

## WHATSAPP_CLICKABLE_HTTPS_LINK_FIX.txt

GENII-SMART ACADEMY CBT — WHATSAPP CLICKABLE HTTPS REPORT LINK FIX

Problem fixed
-------------
The previous short-link builder used window.location.origin. If the admin opened
an extracted HTML file from the laptop instead of the hosted CBT website, the
browser could produce a file:///r/... address. WhatsApp cannot open that as a
public parent report link.

Correction
----------
The WhatsApp short-link builder now uses the school's HTTPS Netlify address:
https://genii-smart-academy-cbt.netlify.app/r/CODE

The included Netlify _redirects rule maps /r/CODE to parent-report.html?c=CODE.
The parent report page resolves the code through the existing
resolve_parent_weekly_report Supabase RPC and then presents the private PDF
signed download URL. The report's existing 30-day expiry is preserved.

WhatsApp formatting
-------------------
The message contains the full HTTPS URL on its own line. WhatsApp Web recognises
this as a tappable/clickable link. Do not wrap it in Markdown [text](url) syntax.

Database
--------
No SQL change is required. SQL 020 remains applied; do not rerun it.

Deployment and test
-------------------
Publish the complete CBT folder to the existing Netlify site. Then generate a
fresh weekly report, click Send short WhatsApp PDF link, and confirm the message
contains https://genii-smart-academy-cbt.netlify.app/r/ followed by the 12-character
code. Send it to a test WhatsApp account and click the link. The parent page should
show the student/report week and the PDF download button.

Validation in this package
--------------------------
Admin dashboard inline JavaScript syntax check passed. ZIP integrity check passed.
The live Netlify site and Supabase RPC were not tested from this build environment.


## V6.24 CONSOLIDATED REPAIR

See `V6_24_CONSOLIDATED_REPAIR_NOTES.txt` for the objective marking, teacher verification, unfinished-attempt visibility, and deployment guidance. New SQL migrations 043, 044 and 045 are supplied separately.
