# genii-smart-academy-cbt
cbt application for assignment, test and exam


## Priority 1–6 academic reporting update

This package includes the student academic progress tracker, teacher feedback display and editing, school-wide academic performance summary, examination timetable screens, and parent WhatsApp link-open history. See `PRIORITY_1_TO_6_IMPLEMENTATION_NOTES.txt` for details and the test checklist.

**Required one-time database step:** run `017_academic_progress_timetable_delivery.sql` in the Genii-Smart Academy Supabase project before using the examination timetable, teacher feedback editor, or parent WhatsApp link-open history. This migration adds two new tables and one narrowly scoped feedback RPC; it does not drop or rewrite existing data.

WhatsApp history records only that the click-to-chat link was opened. It cannot confirm that the message was sent, delivered, or read.
