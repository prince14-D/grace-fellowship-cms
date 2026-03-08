-- ============================================================
-- GRACE FELLOWSHIP CMS - COMPLETE FRESH START
-- ============================================================
-- This will DROP ALL existing tables and recreate everything
-- Run this ONCE in Supabase SQL Editor
-- 
-- ⚠️ WARNING: This will DELETE ALL DATA in these tables!
-- ============================================================

-- STEP 1: Drop all existing tables (clean slate)
DROP TABLE IF EXISTS volunteers CASCADE;
DROP TABLE IF EXISTS attendance CASCADE;
DROP TABLE IF EXISTS prayer_requests CASCADE;
DROP TABLE IF EXISTS announcements CASCADE;
DROP TABLE IF EXISTS groups CASCADE;
DROP TABLE IF EXISTS giving CASCADE;
DROP TABLE IF EXISTS events CASCADE;
DROP TABLE IF EXISTS members CASCADE;

-- STEP 2: Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- STEP 3: Create all tables fresh
CREATE TABLE members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  phone TEXT,
  email TEXT UNIQUE NOT NULL,
  date_of_birth DATE,
  gender TEXT CHECK (gender IN ('Male', 'Female')),
  marital_status TEXT CHECK (marital_status IN ('Single', 'Married', 'Widowed')),
  address TEXT,
  department TEXT,
  status TEXT DEFAULT 'new' CHECK (status IN ('active', 'new', 'inactive')),
  joined_at DATE DEFAULT CURRENT_DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE events (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title TEXT NOT NULL,
  description TEXT,
  event_date DATE NOT NULL,
  event_time TIME NOT NULL,
  location TEXT,
  category TEXT CHECK (category IN ('Worship','Youth','Outreach','Admin','Special','Training')),
  expected_attendance INT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE giving (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_id UUID REFERENCES members(id) ON DELETE SET NULL,
  type TEXT NOT NULL CHECK (type IN ('Tithe','Offering','Donation','Special Seed')),
  amount NUMERIC(12, 2) NOT NULL,
  currency TEXT NOT NULL DEFAULT 'USD' CHECK (currency IN ('USD','LRD')),
  payment_method TEXT CHECK (payment_method IN ('Cash','Bank Transfer','POS','Online')),
  note TEXT,
  giving_date DATE DEFAULT CURRENT_DATE,
  giving_time TIME DEFAULT CURRENT_TIME,
  recorded_by TEXT NOT NULL,
  recorded_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE attendance (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  event_id UUID REFERENCES events(id) ON DELETE CASCADE,
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  checked_in_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(event_id, member_id)
);

CREATE TABLE announcements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  visible_to TEXT DEFAULT 'All Members',
  expires_at DATE,
  created_by TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE prayer_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_name TEXT NOT NULL,
  request TEXT NOT NULL,
  category TEXT CHECK (category IN ('Health','Family','Finance','Salvation','Other')),
  visibility TEXT DEFAULT 'Prayer Team Only',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE groups (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  leader_id UUID REFERENCES members(id) ON DELETE SET NULL,
  meeting_day TEXT,
  meeting_time TIME,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE volunteers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  role TEXT NOT NULL,
  department TEXT,
  assigned_at TIMESTAMPTZ DEFAULT NOW()
);

-- STEP 4: Enable Row Level Security
ALTER TABLE members ENABLE ROW LEVEL SECURITY;
ALTER TABLE giving ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE prayer_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE volunteers ENABLE ROW LEVEL SECURITY;

-- STEP 5: Create RLS Policies (Allow authenticated users)
CREATE POLICY "Allow authenticated access" ON members FOR ALL 
  TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated access" ON giving FOR ALL 
  TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated access" ON events FOR ALL 
  TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated access" ON announcements FOR ALL 
  TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated access" ON prayer_requests FOR ALL 
  TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated access" ON attendance FOR ALL 
  TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated access" ON groups FOR ALL 
  TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated access" ON volunteers FOR ALL 
  TO authenticated USING (true) WITH CHECK (true);

-- STEP 6: Create Admin User
-- ⚠️ EDIT THESE VALUES BEFORE RUNNING:
DO $$
DECLARE
  target_email TEXT := 'admin@gracefellowship.org';
  target_password TEXT := 'Admin123!';
  v_first_name TEXT := 'Pastor';
  v_last_name TEXT := 'Admin';
  v_phone TEXT := '+231880369397';
  v_user_id UUID;
  v_existing_user UUID;
BEGIN
  -- Check if password is strong enough
  IF length(target_password) < 8 THEN
    RAISE EXCEPTION 'Password must be at least 8 characters.';
  END IF;

  -- Check if user already exists
  SELECT id INTO v_existing_user
  FROM auth.users
  WHERE lower(email) = lower(target_email)
  LIMIT 1;

  IF v_existing_user IS NOT NULL THEN
    -- Update existing user
    v_user_id := v_existing_user;
    
    UPDATE auth.users
    SET
      encrypted_password = crypt(target_password, gen_salt('bf')),
      raw_user_meta_data = COALESCE(raw_user_meta_data, '{}'::jsonb)
        || jsonb_build_object(
          'role', 'admin',
          'first_name', v_first_name,
          'last_name', v_last_name,
          'phone', v_phone
        ),
      updated_at = now(),
      email_confirmed_at = now()
    WHERE id = v_user_id;
    
    RAISE NOTICE '✅ Updated existing user: %', target_email;
  ELSE
    -- Create new user
    v_user_id := gen_random_uuid();

    INSERT INTO auth.users (
      id,
      instance_id,
      aud,
      role,
      email,
      encrypted_password,
      email_confirmed_at,
      confirmation_sent_at,
      raw_app_meta_data,
      raw_user_meta_data,
      created_at,
      updated_at
    )
    VALUES (
      v_user_id,
      '00000000-0000-0000-0000-000000000000',
      'authenticated',
      'authenticated',
      target_email,
      crypt(target_password, gen_salt('bf')),
      now(),
      now(),
      jsonb_build_object('provider', 'email', 'providers', array['email']),
      jsonb_build_object('role', 'admin', 'first_name', v_first_name, 'last_name', v_last_name, 'phone', v_phone),
      now(),
      now()
    );
    
    RAISE NOTICE '✅ Created new user: %', target_email;
  END IF;

  -- Sync to members table
  INSERT INTO public.members (
    first_name,
    last_name,
    phone,
    email,
    status,
    joined_at
  )
  VALUES (
    v_first_name,
    v_last_name,
    v_phone,
    target_email,
    'active',
    CURRENT_DATE
  )
  ON CONFLICT (email)
  DO UPDATE SET
    first_name = EXCLUDED.first_name,
    last_name = EXCLUDED.last_name,
    phone = EXCLUDED.phone,
    status = 'active';

  RAISE NOTICE '✅ Admin user is ready!';
  RAISE NOTICE 'Email: %', target_email;
  RAISE NOTICE 'Password: %', target_password;
  RAISE NOTICE '';
  RAISE NOTICE '🎉 Database setup complete! You can now login at login.html';
END $$;
