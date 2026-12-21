# Genii Smart Academy CBT — V6.21 Pre-Exam Recheck

This package is based on V6.20 and contains the submitted-script deletion
verification patch consistently in both the root deployment files and the
`cbt_v610_fix` copy.

## Deployment
Publish the files at the ZIP root (the files beside this README) to the existing
Genii Smart Academy CBT Netlify site. Do not publish the `cbt_v610_fix` folder
as a nested website directory. That folder is retained as a matching source copy.

## Database
No SQL migration was added or changed in V6.21. Existing SQL files are included
for reference. This package expects the previously applied database migrations,
including SQL 024 for selected-retake exam start and SQL 042 for individual
submitted-script deletion.

## Verification scope
See `PRE_EXAM_RECHECK_REPORT.txt`. Static package and syntax checks passed.
A live browser/device test against the school's Supabase project is still
required before a real examination.
