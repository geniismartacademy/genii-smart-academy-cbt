GENII-SMART ACADEMY CBT — EXAM SECURITY UPDATE

WHAT THIS UPDATE ADDS
- Requires browser full-screen mode before a student can start or resume an examination.
- Records tab-hidden, window-blur, full-screen exit, right-click, copy/cut, restricted shortcuts and objective-exam paste attempts.
- Groups the tab-hidden + window-blur signals from one focus change so they are not double-counted.
- Warns the student after each recorded violation and automatically submits after 3 counted violations.
- Shuffles selected question order (already performed by the secure database start function) and shuffles MCQ option display order per attempt while retaining each option's original answer label for accurate marking.
- Teacher and Admin security dashboards can review recorded incidents; teacher view includes counted violation totals and timestamps.
- Strengthens the 10-minute inactivity logout with a 9-minute warning, pointer movement detection, return-from-background checks and per-user cross-tab activity timestamps.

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
