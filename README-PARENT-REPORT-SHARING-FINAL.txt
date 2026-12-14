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
