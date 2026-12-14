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
