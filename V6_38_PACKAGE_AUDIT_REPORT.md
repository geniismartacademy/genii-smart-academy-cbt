# Genii Smart Academy CBT — V6.40 package audit report

## Base and changes

- Base package: V6.39 `TEST_UNDER_100_FILES` (99 files).
- Retained the existing active-exam Save answers button, confirmed-save messaging, background autosave, retry logic, offline local cache, and resume restoration behaviour.
- Replaced the stale SQL 053 source migration with the current agreed protected objective-marking logic: MCQ leading-letter comparison with difficulty metadata ignored; non-letter exact normalized fallback; placeholder-key MCQ pending; fill-gap exact main-key match only; all other fill-gap responses pending; teacher decisions and graded/published submissions protected.
- Updated the historical repair notes to reflect the 616-script / 15,300-mark verification completed on 29 December 2026.
- Kept the archive at 99 files, below the user's 100-file limit.

## Static checks

- ZIP integrity and CRC validation: required after packaging.
- JavaScript syntax checks: required for inline scripts and standalone JavaScript.
- HTML parsing: required for every HTML page.
- SQL source: reviewed for policy alignment; not executed against a database in this packaging environment.

## Live validation still required

- A controlled student test must confirm manual Save answers reaches Supabase and the UI reports success only after server confirmation.
- Test autosave, offline/reconnect, resume, and deadline behaviour on the actual hosting domain.
- Confirm the live Supabase function version independently. Do not run SQL 053 on the live academy project because it already received the later update during the repair conversation.
- No deployment to Netlify or GitHub was performed here.
