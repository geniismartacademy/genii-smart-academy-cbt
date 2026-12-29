GENII SMART ACADEMY CBT — V6.27 CONSOLIDATED PRE-RELEASE

This ZIP combines the latest compatible CBT source files from the V6.26 autosave/MCQ package and the subsequent dashboard recheck package. The newer confirmed-save autosave implementation is retained; the older student_dashboard.html from the later dashboard package is intentionally not copied because it would remove the dirty-cache safeguards.

ZIP contents are consolidated into one archive with fewer than 100 entries for easier handling. Extract the ZIP before uploading the project files to GitHub/Netlify; do not upload the ZIP as a substitute for the website source files.

Read V6_27_CONSOLIDATED_RECHECK_REPORT.md before deployment.

Database SQL files are included for reference. The objective marking function was already installed successfully in Supabase during this work. Do not rerun completed historical repair SQL or mass-repair scripts.

Static checks passed. Live authenticated browser, real phone, and live Supabase end-to-end tests have not been performed. Test with a dedicated test account and test exam before production deployment.
