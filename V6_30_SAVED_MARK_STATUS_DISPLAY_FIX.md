GENII SMART ACADEMY CBT — V6.30 PRE-RELEASE FIX

Confirmed cause from the uploaded V6.29 package:
The teacher review page used saved objective marks for the provisional total, but the per-question MCQ "Automatic check" label independently recalculated correctness from the current answer key and options. These two paths could disagree, producing a saved mark of 1/1 while the check label said INCORRECT.

Correction:
- When an MCQ has a saved submission_marks.awarded_mark, the per-question status now follows that saved mark.
- The label identifies this as "Saved mark check" when a saved mark exists.
- The answer-key check is used only when no saved mark exists.
- Correct-option highlighting and student-selection highlighting remain separate visual indicators.
- No database or student records were modified.
- No result publication logic was changed.

Validation:
- Built from the exact V6.29 ZIP uploaded in this conversation.
- ZIP integrity checked.
- Inline JavaScript syntax checked.
- Not browser-tested, not connected to Supabase, and not deployed.
