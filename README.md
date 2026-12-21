# genii-smart-academy-cbt
cbt application for assignment, test and exam


## Priority 1–6 academic reporting update

This package includes the student academic progress tracker, teacher feedback display and editing, school-wide academic performance summary, examination timetable screens, and parent WhatsApp link-open history. See `PRIORITY_1_TO_6_IMPLEMENTATION_NOTES.txt` for details and the test checklist.

**Required one-time database step:** run `017_academic_progress_timetable_delivery.sql` in the Genii-Smart Academy Supabase project before using the examination timetable, teacher feedback editor, or parent WhatsApp link-open history. This migration adds two new tables and one narrowly scoped feedback RPC; it does not drop or rewrite existing data.

WhatsApp history records only that the click-to-chat link was opened. It cannot confirm that the message was sent, delivered, or read.


## Weekly PDF reports and short parent links

SQL 020 (`020_weekly_reports_student_accounts_short_parent_links.sql`) has already been run successfully in the existing Genii-Smart Academy CBT Supabase project; do not rerun it for this frontend update. Admin can generate and save a flattened PDF for every active student in the selected week. Students see their official PDFs in their dashboard. Parents receive a short Netlify route (`/r/CODE`) by WhatsApp; the route opens the PDF without requiring a student login. The private parent download link expires after 30 days; students can continue accessing their saved reports from their authenticated dashboard. The WhatsApp URL is an absolute HTTPS Netlify link (not a file:/// URL); see WHATSAPP_CLICKABLE_HTTPS_LINK_FIX.txt. See `WEEKLY_REPORTS_STUDENT_ACCOUNT_AND_SHORT_LINKS_GUIDE.txt`.

The `/r/*` short route is handled by the included Netlify `_redirects` file. Publish the complete folder to the existing CBT Netlify site.


Latest update: weekly parent reports now list published exams that expired during the selected week without a student submission as **NOT ATTEMPTED**, with an explanatory teacher/school comment. See `NOT_ATTEMPTED_EXAMS_PARENT_REPORT_UPDATE.txt`.

## Bulk WhatsApp parent report sender
The Admin weekly parent reports section now includes a sequential bulk WhatsApp sender. Generate and save reports first, then start the queue. It opens each parent's individual WhatsApp chat with the child's own 30-day HTTPS report link. The administrator presses Send in WhatsApp and confirms in the dashboard to continue. The queue can be paused/resumed on the same browser. Ordinary WhatsApp cannot confirm delivery to the website, so the sent count is administrator-confirmed, not a WhatsApp delivery receipt. No new SQL is required. See `BULK_WHATSAPP_PARENT_REPORT_SENDER_UPDATE.txt`.


## Dashboard navigation and record filters update

- Admin, Teacher and Student dashboards now open with dashboard content sections hidden. Selecting a navigation item displays its corresponding section.
- Teacher **Mark scripts** includes **Awaiting Scripts** and **Marked Scripts** filters plus text search.
- Student Current Examination and Results include client-side examination-record search. This is display-only and does not change which examinations the student is permitted to access.
- Responsive layout refinements support phone, tablet and desktop widths.
- Offline mode remains on hold; no offline capability or synchronization behaviour has been added.
