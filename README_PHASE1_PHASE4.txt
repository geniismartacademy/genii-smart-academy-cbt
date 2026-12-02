GENII-SMART ACADEMY CBT — SINGLE-SCHOOL BUILD

This package contains the latest integrated portal files for the single school.
Start with PHASE1_PHASE4_INSTALLATION_GUIDE.txt.
The administrator confirmed Migration 010 completed successfully. Run only
 database/011_phase1_reliability_phase2_4_school_tools.sql for this update.
Do not rerun migrations 005–010.

After SQL succeeds, deploy the top-level HTML, JS, CSS, assets and supabase/
folder together. Preserve the existing Supabase URL and publishable key in
supabase.js. Keep service-role secrets only in Supabase Edge Function secrets.

The package is not live-connected to the school's Supabase instance. Follow
PHASE1_PHASE4_TEST_CHECKLIST.txt with test accounts before production use.


LATEST ADD-ON: Run 012_question_bank_management.sql after migration 010 to enable teacher individual question management. See QUESTION_BANK_MANAGEMENT_UPDATE.txt.
