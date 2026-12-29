GENII SMART ACADEMY CBT — V6.36.1 DIAGNOSTIC TEST PACKAGE

Purpose
This is a diagnostic build of the supplied V6.36 package. It allows browser inspection while an exam is active ONLY when the dashboard is opened from file://, localhost, or 127.0.0.1. On hosted domains, the existing exam-security restrictions remain active.

Important
- This is not a confirmed fix for the disappearing exam screen.
- No Supabase SQL or database records were changed.
- No exam, submission, student answer, teacher mark, published result, or retake data was changed.
- Use this package to reproduce the issue and capture Console errors on the local test copy.
- Do not deploy this diagnostic build as a production release without review. Hosted-domain security restrictions remain in place, but this package is intended for local diagnosis.

Test
1. Extract the ZIP into a new folder (do not overwrite your current folder).
2. Open student_dashboard.html in Edge.
3. Open Developer Tools BEFORE resuming submission 829 (Ctrl+Shift+I).
4. Select Console, then resume the existing attempt.
5. If the page disappears, copy any red errors and note the last Console messages.
6. Do not create a new attempt or alter submission 829.
