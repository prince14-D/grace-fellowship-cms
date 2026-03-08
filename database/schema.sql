-- Grace Fellowship CMS — Supabase Schema
-- Run this in your Supabase SQL editor
-- Safe to run multiple times

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  phone TEXT,
  email TEXT UNIQUE,
  date_of_birth DATE,
  gender TEXT CHECK (gender IN ('Male', 'Female')),
  marital_status TEXT CHECK (marital_status IN ('Single', 'Married', 'Widowed')),
  address TEXT,
  department TEXT,
  status TEXT DEFAULT 'new' CHECK (status IN ('active', 'new', 'inactive')),
  joined_at DATE DEFAULT CURRENT_DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS events (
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

CREATE TABLE IF NOT EXISTS giving (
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

CREATE TABLE IF NOT EXISTS attendance (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  event_id UUID REFERENCES events(id) ON DELETE CASCADE,
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  checked_in_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(event_id, member_id)
);

CREATE TABLE IF NOT EXISTS announcements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  visible_to TEXT DEFAULT 'All Members',
  expires_at DATE,
  created_by TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS prayer_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_name TEXT NOT NULL,
  request TEXT NOT NULL,
  category TEXT CHECK (category IN ('Health','Family','Finance','Salvation','Other')),
  visibility TEXT DEFAULT 'Prayer Team Only',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS groups (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  leader_id UUID REFERENCES members(id) ON DELETE SET NULL,
  meeting_day TEXT,
  meeting_time TIME,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS volunteers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  member_id UUID REFERENCES members(id) ON DELETE CASCADE,
  role TEXT NOT NULL,
  department TEXT,
  assigned_at TIMESTAMPTZ DEFAULT NOW()
);

-- Row Level Security
ALTER TABLE members ENABLE ROW LEVEL SECURITY;
ALTER TABLE giving ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE prayer_requests ENABLE ROW LEVEL SECURITY;

-- Create policies only if they don't exist
DO $$ 
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'members' AND policyname = 'Auth access members') THEN
    CREATE POLICY "Auth access members" ON members FOR ALL USING (auth.role() = 'authenticated');
  END IF;
  
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'giving' AND policyname = 'Auth access giving') THEN
    CREATE POLICY "Auth access giving" ON giving FOR ALL USING (auth.role() = 'authenticated');
  END IF;
  
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'events' AND policyname = 'Auth access events') THEN
    CREATE POLICY "Auth access events" ON events FOR ALL USING (auth.role() = 'authenticated');
  END IF;
  
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'announcements' AND policyname = 'Auth access announcements') THEN
    CREATE POLICY "Auth access announcements" ON announcements FOR ALL USING (auth.role() = 'authenticated');
  END IF;
  
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'prayer_requests' AND policyname = 'Auth access prayer') THEN
    CREATE POLICY "Auth access prayer" ON prayer_requests FOR ALL USING (auth.role() = 'authenticated');
  END IF;
END $$;
