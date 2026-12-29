# Genii Smart Academy CBT — V6.27 Consolidated Pre-release Package

## Package composition
- Consolidates the V6.26 autosave/MCQ package with the later dashboard recheck package.
- Retains the V6.26 student dashboard implementation because it contains the confirmed-save/dirty-cache autosave and resume safeguards. The later dashboard package's student file was an older autosave variant and would have regressed those safeguards if copied over it.
- Retains the later dashboard repair notes and all common admin, teacher, CSS, shared JS, Supabase client, parent-report, SQL and template files.
- Includes SQL 047 for MCQ answer-key metadata suffix parsing.
- Includes SQL 048 as a reference/install script for the objective marking function successfully installed in Supabase during this work. Do not rerun historical repair scripts as part of deployment.

## Static checks performed on this package
- ZIP integrity: passed.
- HTML inline JavaScript syntax: 11 script blocks checked with Node.js; passed.
- Standalone JavaScript syntax: `shared.js` and `supabase.js`; passed.
- HTML IDs inspected across five pages: 264 IDs; no duplicates detected.
- Local script references checked: no missing local script files detected.
- Student dashboard source contains the welcome message using the student's profile display name.
- Responsive CSS includes mobile breakpoints.

## Marking work completed in Supabase (database work, not front-end runtime)
- Historical MCQ audit: 19,350 records checked; zero detected correct-answer/wrong-mark or wrong-award discrepancies in that audit.
- MCQ automatic repair: 228 marks across 40 scripts corrected.
- Nine individually verified teacher-marked MCQ records corrected with approval.
- Historical Fill-in-Gap repair: four verified correct answers corrected across submissions 350 and 414; totals adjusted to 3/40 and 29/40.
- Updated `cbt_apply_objective_marks` function installed successfully. It normalises case, whitespace and punctuation, recognises phonetic forms such as `/s/` and `S`, checks accepted answer arrays, and protects existing teacher-marked rows.
- The completed historical repair must not be rerun. Results must not be auto-published.

## Important limitations
- These are static source/package checks, not a live browser test, mobile-device test, or authenticated Supabase end-to-end exam test.
- The database function is deployed separately in Supabase; adding SQL 048 to this ZIP does not deploy it automatically.
- Before production deployment, test on a laptop with a dedicated test student and test exam. Check mobile layout on a real phone after publishing to a test/staging deployment.
- No live database data, RLS policy, Edge Function, or student submission was changed by assembling this ZIP.
