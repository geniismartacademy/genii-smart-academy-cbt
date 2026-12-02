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
