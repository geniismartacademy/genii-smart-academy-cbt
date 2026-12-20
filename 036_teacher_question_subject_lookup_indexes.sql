-- Genii-Smart Academy CBT: improve exact subject question lookups.
-- Additive indexes only. No question or exam records are changed or deleted.
BEGIN;
CREATE INDEX IF NOT EXISTS questions_subject_id_lookup_idx
  ON public.questions(subject_id);
CREATE INDEX IF NOT EXISTS questions_legacy_subject_lookup_idx
  ON public.questions(subject)
  WHERE subject_id IS NULL;
NOTIFY pgrst, 'reload schema';
COMMIT;
