-- GENII SMART ACADEMY CBT
-- SQL 035: ensure the optional theory shuffle column exists.
-- Safe/additive: does not delete or rewrite exams, submissions, marks, or questions.
-- Run once in the EXISTING CBT Supabase project after taking a backup.
BEGIN;
ALTER TABLE public.exams
  ADD COLUMN IF NOT EXISTS randomize_theory_questions boolean NOT NULL DEFAULT false;
COMMIT;
