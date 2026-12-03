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
