-- Genii-Smart Academy: make password changes optional and restore role access.
-- Run after the combined 005/006 upgrade if the old forced-change behaviour was deployed.
-- Only clears the legacy password flag and restores the role lookup function.
BEGIN;

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS must_change_password boolean NOT NULL DEFAULT false;

UPDATE public.profiles
SET must_change_password = false
WHERE role IN ('admin','teacher','student')
  AND must_change_password = true;

CREATE OR REPLACE FUNCTION public.current_user_role()
RETURNS text
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path=public
AS $$
  SELECT p.role
  FROM public.profiles p
  WHERE p.id = auth.uid()
    AND p.is_active = true
  LIMIT 1;
$$;

GRANT EXECUTE ON FUNCTION public.current_user_role() TO authenticated;
NOTIFY pgrst, 'reload schema';
COMMIT;
