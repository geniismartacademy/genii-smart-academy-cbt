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
