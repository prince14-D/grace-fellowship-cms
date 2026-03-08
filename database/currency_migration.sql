-- Add dedicated currency column to giving table and migrate old note-tagged values
-- Run this once in Supabase SQL editor.

ALTER TABLE giving
ADD COLUMN IF NOT EXISTS currency TEXT;

UPDATE giving
SET currency = CASE
  WHEN note ~ '\\[CURRENCY:LRD\\]' THEN 'LRD'
  WHEN note ~ '\\[CURRENCY:USD\\]' THEN 'USD'
  ELSE 'USD'
END
WHERE currency IS NULL;

UPDATE giving
SET note = trim(regexp_replace(note, '\\s*\\[CURRENCY:(USD|LRD|NGN)\\]', '', 'g'))
WHERE note IS NOT NULL;

ALTER TABLE giving
ALTER COLUMN currency SET DEFAULT 'USD';

ALTER TABLE giving
ALTER COLUMN currency SET NOT NULL;

ALTER TABLE giving
DROP CONSTRAINT IF EXISTS giving_currency_check;

ALTER TABLE giving
ADD CONSTRAINT giving_currency_check CHECK (currency IN ('USD', 'LRD'));
