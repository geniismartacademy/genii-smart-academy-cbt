-- Genii Smart Academy CBT: read-only audit of question categories across ALL subjects.
-- Run in Supabase SQL Editor. This script does not modify or delete any data.

-- 1) Show every stored question_type value and count, grouped by subject.
SELECT
  s.id AS subject_id,
  s.subject_name,
  COALESCE(NULLIF(BTRIM(q.question_type), ''), '(blank / NULL)') AS stored_question_type,
  COUNT(q.id) AS total_questions
FROM public.subjects AS s
LEFT JOIN public.questions AS q ON q.subject_id = s.id
GROUP BY s.id, s.subject_name, COALESCE(NULLIF(BTRIM(q.question_type), ''), '(blank / NULL)')
ORDER BY s.subject_name, stored_question_type;

-- 2) Find questions whose subject label disagrees with their subject_id.
SELECT q.id, q.subject_id, s.subject_name AS linked_subject_name, q.subject AS stored_subject_name, q.question_type
FROM public.questions AS q
LEFT JOIN public.subjects AS s ON s.id = q.subject_id
WHERE q.subject_id IS NOT NULL
  AND NULLIF(BTRIM(q.subject), '') IS NOT NULL
  AND LOWER(BTRIM(q.subject)) <> LOWER(BTRIM(s.subject_name))
ORDER BY s.subject_name, q.id;

-- 3) Find questions without subject_id (legacy rows); these are not automatically
-- assigned to any subject by this audit.
SELECT id, subject, question_type
FROM public.questions
WHERE subject_id IS NULL
ORDER BY subject, id;
