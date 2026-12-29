# Genii Smart Academy CBT — V6.40 reliability test package

This V6.40 test package is based on the latest available V6.39 CBT project archive. It retains the manual Save Answers control, background autosave, safer local-cache recovery, and aligns the objective-marking source migration with the latest agreed marking rules. See `V6_38_ANSWER_RECOVERY_AND_SAVE_NOTES.md` for the verified historical repair figures.

## Student answer saving

- **Save answers now** is visible during an active exam and remains clickable except while its request is in progress.
- A manual save reports success only after Supabase confirms the updated submission row.
- Background autosave runs after answer changes, and the app keeps a local recovery cache for unconfirmed changes.
- On resume, pending locally changed question IDs are restored without allowing an old-format cache to erase a non-empty answer already stored on the server.
- Final submission requires internet and server confirmation. A browser cache is a recovery aid, not a substitute for a successful server save.

## Objective marking rules

- MCQ: automatic 1 for a correct leading A–D option letter and 0 for a wrong or blank response when the official key is valid. Appended difficulty metadata is ignored. If both answer and key are non-letter values, normalized exact text comparison is used.
- Fill-in-the-Gap: automatic 1 only for an exact match to the main official answer key, ignoring case and repeated whitespace.
- Different Fill-in-the-Gap answers, blanks, missing/placeholder keys, and configured accepted alternatives remain NULL and awaiting teacher verification.
- Theory is manually marked.
- Teacher decisions, graded/published scripts, and publication status are protected; no automatic publication is performed.

## Database safety

The live CBT database's objective-marking function was already updated during the repair conversation. **Do not rerun SQL 053 or the legacy combined 005/006 upgrade against that live database.** SQL 053 is included as aligned source for a database that still requires the function update, but only apply it after confirming migration state and taking a backup. Do not run historical mass-regrade SQL to repeat completed recovery work.

## GitHub and deployment

- This ZIP contains 99 files (fewer than the 100-file GitHub web-upload limit).
- Extract the ZIP and upload the extracted project contents while preserving relative paths. Do not upload the ZIP as a substitute for the website files.
- Keep the existing CBT Supabase URL and publishable/anon key in `supabase.js`; never put a service-role key in browser code.
- Test on a dedicated test student and test exam before publishing to Netlify. This package has not been deployed.

## Verification boundary

Local HTML parsing, JavaScript syntax checks, and ZIP integrity/file-count checks are performed before delivery. Authenticated browser testing and live Supabase writes must still be verified using the controlled checklist. A successful local check does not prove that production RLS, network behaviour, or the live database has been tested.
