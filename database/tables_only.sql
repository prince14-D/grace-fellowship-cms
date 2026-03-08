-- ============================================================
-- GRACE FELLOWSHIP CMS - TABLES ONLY (No User Creation)
-- ============================================================
-- This creates ONLY the database tables.
-- Use setup-admin.html to create users via Auth API.
-- ============================================================

-- Drop existing tables
DROP TABLE IF EXISTS volunteers CASCADE;
DROP TABLE IF EXISTS attendance CASCADE;
DROP TABLE IF EXISTS prayer_requests CASCADE;
DROP TABLE IF EXISTS announcements CASCADE;
DROP TABLE IF EXISTS groups CASCADE;
DROP TABLE IF EXISTS giving CASCADE;
DROP TABLE IF EXISTS events CASCADE;
DROP TABLE IF EXISTS members CASCADE;

-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Create members table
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

-- Create events table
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

-- Create giving table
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

-- Create attendance table
CREATE TABLE attendance (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  event_id UUID REFERENCES events(id) ON DELETE CASCADE,
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  checked_in_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(event_id, member_id)
);

-- Create announcements table
CREATE TABLE announcements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  visible_to TEXT DEFAULT 'All Members',
  expires_at DATE,
  created_by TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create prayer_requests table
CREATE TABLE prayer_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_name TEXT NOT NULL,
  request TEXT NOT NULL,
  category TEXT CHECK (category IN ('Health','Family','Finance','Salvation','Other')),
  visibility TEXT DEFAULT 'Prayer Team Only',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create groups table
CREATE TABLE groups (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  leader_id UUID REFERENCES members(id) ON DELETE SET NULL,
  meeting_day TEXT,
  meeting_time TIME,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create volunteers table
CREATE TABLE volunteers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  role TEXT NOT NULL,
  department TEXT,
  assigned_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE members ENABLE ROW LEVEL SECURITY;
ALTER TABLE giving ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE prayer_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE volunteers ENABLE ROW LEVEL SECURITY;

-- Create RLS Policies (Allow authenticated users full access)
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

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Database tables created successfully!';
  RAISE NOTICE '';
  RAISE NOTICE 'Next step: Go to setup-admin.html to create your admin user';
  RAISE NOTICE 'URL: http://localhost:5173/setup-admin.html';
END $$;
