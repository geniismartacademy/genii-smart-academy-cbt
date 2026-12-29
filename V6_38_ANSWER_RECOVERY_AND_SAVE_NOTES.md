# V6.40 — answer recovery, marking consistency and save reliability

## Scope of the current live repair (29 December 2026)

The database repair conversation confirmed the following for eligible submitted scripts dated 14–24 December 2026 (Africa/Lagos date):

- 616 eligible submitted scripts were backed up and processed by `public.cbt_apply_objective_marks`.
- 15,300 existing `submission_marks` rows for those 616 submissions were backed up; a row-by-row comparison reported 15,300 backed up and zero missing.
- The post-repair live marking distribution was:
  - Fill-gap awaiting teacher verification (NULL): 1,235
  - Fill-gap exact main-key match (1 mark): 47
  - MCQ missing/placeholder key awaiting teacher verification (NULL): 28
  - MCQ correct (1 mark): 4,070
  - MCQ incorrect or blank with valid key (0 marks): 9,920
- Total objective marking rows: 15,300.
- Results were not published by the repair.

This confirms the marking function ran on all 616 eligible scripts and the returned distribution matched the agreed policy. It does not independently prove that every answer value ever discovered in every source/cache was restored: only recoverable values present in the audited recovery sources can be established. Earlier targeted recovery notes record 5,125 restored answer values across 14–24 December; blanks without a reliable source were not invented. The current SQL backup is a marking/submission backup, not a separate answer-recovery source archive.

## Agreed marking rules for future submissions

- **MCQ with a valid official key:** compare only the leading A–D option letter, ignoring appended difficulty metadata (for example `ADifficulty: medium`). Award 1 for a match and 0 for a wrong or blank response. If both the student answer and official key are non-letter values, compare normalized exact text. Do not use `accepted_answers` to award MCQ credit.
- **MCQ with a missing or placeholder official key:** leave `awarded_mark` NULL and flag for teacher verification.
- **Fill-in-the-Gap:** award 1 only when the student's response matches the main `correct_answer` after case-insensitive comparison and trimming/collapsing whitespace. Any mismatch, blank, missing/placeholder key, or `accepted_answers` alternative remains NULL with `Awaiting teacher verification` for teacher review.
- **Theory:** teacher-marked only.
- Preserve existing teacher marks and feedback. Never auto-publish. Before final publication, every theory question must have a mark and all objective verification/key issues must be resolved.

## Student answer saving in this package

The active exam screen includes a persistent **Save answers now** button. The button captures the current field, stores a local draft, sends the current answer snapshot to Supabase, and reports success only after Supabase returns the updated submission ID. Background autosave remains active after answer changes (1.8-second debounce), retries unconfirmed saves while the attempt is active, and retries on reconnection/page visibility events. Pending local edits are tracked by question ID so stale local cache entries do not erase confirmed server answers. Final submission still requires server confirmation.

## Package and live-system limitations

- This ZIP is a source/test package, not a deployment. It cannot prove that the current Netlify site is serving these exact files or that a real student browser has completed a live save round-trip.
- The live database function was already updated during the repair conversation. **Do not run SQL 053 or the legacy combined 005/006 upgrade on that live database.** SQL 053 is included as source for a separately verified database that still needs the current function.
- The package does not contain student personal data or the live database backup.
- No production deployment was performed.
