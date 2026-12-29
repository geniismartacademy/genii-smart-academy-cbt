# V6.40 teacher script and marking safeguards

- MCQ: correct leading option letter = 1; wrong or blank response with a valid key = 0. Ignore appended difficulty metadata. When both answer and key are non-letter values, use normalized exact text comparison. Missing/placeholder key remains NULL for teacher verification.
- Fill-in-the-Gap: exact main official key after case-insensitive and whitespace normalization = 1. Mismatches, blanks, missing/placeholder keys, and accepted alternatives remain NULL and await teacher verification.
- Theory: manual marks only.
- Teacher marks and feedback are authoritative. The automatic function must not overwrite rows with `marked_by` or `teacher_feedback`.
- Final publication is a separate explicit action and is blocked until all required theory marks and objective verification/key issues are complete.
- The live historical repair processed 616 eligible submitted scripts dated 14–24 December 2026; post-repair objective distribution: 1,235 fill-gap pending, 47 fill-gap correct, 28 MCQ pending due to missing/placeholder keys, 4,070 MCQ correct, and 9,920 MCQ incorrect. No results were published by the repair.
