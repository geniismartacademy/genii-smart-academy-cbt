# Genii Smart Academy CBT — V6.26 pre-release notes

## Scope
This release addresses the student answer autosave/resume path and MCQ answer-key parsing. It does not alter exam eligibility, RLS policies, historical submissions, existing marks, theory marking, or fill-in-the-gap marking rules.

## Student autosave changes
- Supabase answer updates now request the updated submission ID and treat a zero-row update as a save failure. The app no longer displays a successful autosave message without database confirmation.
- Local answer-cache entries are marked dirty only while there are unconfirmed edits. Old cache entries without the dirty flag are not merged over server answers, preventing stale cached blanks from overwriting newer server data.
- Successfully saved snapshots are copied into the locally cached attempt record, so offline resume uses the latest confirmed snapshot.
- A dirty cache is retried when an attempt is resumed or connectivity returns.
- Manual submission before the deadline waits for all pending saves and refuses to submit if they cannot be confirmed.
- At/after the deadline, the browser does not issue a new answer update. It waits for an already-running save to settle and submits the last server-confirmed snapshot. Any unconfirmed local edits are retained locally and clearly reported rather than represented as saved.

## MCQ marking SQL
Apply `047_fix_mcq_key_metadata_suffix.sql` in Supabase SQL Editor. It accepts MCQ keys whose first pipe-delimited segment is an option letter, including `A | Difficulty: Medium`. Fill-in-the-gap auto-marking remains exact against the main `correct_answer`; `accepted_answers` remain teacher-verification alternatives.

## Data safety
- No historical submissions or marks are rewritten by this migration.
- Do not rerun the previous objective mass-repair SQL as part of this release.
- No RLS policies or submission triggers are changed.

## Testing status
Static source checks only. This package has not been tested against the live Supabase project or in a real browser/device. Test on a laptop with a controlled test student and test exam before deployment.
