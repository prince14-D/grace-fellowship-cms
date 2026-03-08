-- Finance security and audit migration
-- Run this in Supabase SQL editor.

ALTER TABLE giving
ADD COLUMN IF NOT EXISTS giving_time TIME;

UPDATE giving
SET giving_time = COALESCE(giving_time, created_at::time)
WHERE giving_time IS NULL;

ALTER TABLE giving
ALTER COLUMN giving_time SET DEFAULT CURRENT_TIME;

ALTER TABLE giving
ALTER COLUMN giving_time SET NOT NULL;

ALTER TABLE giving
ADD COLUMN IF NOT EXISTS recorded_by TEXT;

UPDATE giving
SET recorded_by = COALESCE(recorded_by, 'system')
WHERE recorded_by IS NULL;

ALTER TABLE giving
ALTER COLUMN recorded_by SET NOT NULL;

ALTER TABLE giving
ADD COLUMN IF NOT EXISTS recorded_at TIMESTAMPTZ;

UPDATE giving
SET recorded_at = COALESCE(recorded_at, created_at, NOW())
WHERE recorded_at IS NULL;

ALTER TABLE giving
ALTER COLUMN recorded_at SET DEFAULT NOW();

ALTER TABLE giving
ALTER COLUMN recorded_at SET NOT NULL;

DROP POLICY IF EXISTS "Auth access giving" ON giving;
DROP POLICY IF EXISTS "giving_select_authenticated" ON giving;
DROP POLICY IF EXISTS "giving_insert_roles" ON giving;
DROP POLICY IF EXISTS "giving_update_owner_or_admin" ON giving;
DROP POLICY IF EXISTS "giving_delete_admin_only" ON giving;

CREATE POLICY "giving_select_authenticated"
ON giving FOR SELECT
USING (auth.role() = 'authenticated');

CREATE POLICY "giving_insert_roles"
ON giving FOR INSERT
WITH CHECK (
  auth.role() = 'authenticated'
  AND (auth.jwt() -> 'user_metadata' ->> 'role') IN ('finance_officer', 'admin', 'pastor')
  AND recorded_by = (auth.jwt() ->> 'email')
);

CREATE POLICY "giving_update_owner_or_admin"
ON giving FOR UPDATE
USING (
  auth.role() = 'authenticated'
  AND (
    (auth.jwt() -> 'user_metadata' ->> 'role') IN ('admin', 'pastor')
    OR (
      (auth.jwt() -> 'user_metadata' ->> 'role') = 'finance_officer'
      AND recorded_by = (auth.jwt() ->> 'email')
    )
  )
)
WITH CHECK (
  auth.role() = 'authenticated'
  AND (
    (auth.jwt() -> 'user_metadata' ->> 'role') IN ('admin', 'pastor')
    OR (
      (auth.jwt() -> 'user_metadata' ->> 'role') = 'finance_officer'
      AND recorded_by = (auth.jwt() ->> 'email')
    )
  )
);

CREATE POLICY "giving_delete_admin_only"
ON giving FOR DELETE
USING (
  auth.role() = 'authenticated'
  AND (auth.jwt() -> 'user_metadata' ->> 'role') IN ('admin', 'pastor')
);
