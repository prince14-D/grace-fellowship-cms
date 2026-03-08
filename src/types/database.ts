export interface Member {
  id: string;
  first_name: string;
  last_name: string;
  phone: string;
  email: string;
  date_of_birth?: string;
  gender?: 'Male' | 'Female';
  marital_status?: 'Single' | 'Married' | 'Widowed';
  address?: string;
  department?: string;
  status: 'active' | 'new' | 'inactive';
  joined_at: string;
  created_at: string;
}

export interface ChurchEvent {
  id: string;
  title: string;
  description?: string;
  event_date: string;
  event_time: string;
  location: string;
  category: 'Worship' | 'Youth' | 'Outreach' | 'Admin' | 'Special' | 'Training';
  expected_attendance?: number;
  created_at: string;
}

export interface Giving {
  id: string;
  member_id: string;
  type: 'Tithe' | 'Offering' | 'Donation' | 'Special Seed';
  amount: number;
  currency: 'USD' | 'LRD';
  payment_method: 'Cash' | 'Bank Transfer' | 'POS' | 'Online';
  note?: string;
  giving_date: string;
  giving_time: string;
  recorded_by: string;
  recorded_at: string;
  created_at: string;
}

export interface Attendance {
  id: string;
  event_id: string;
  member_id: string;
  checked_in_at: string;
}

export interface Announcement {
  id: string;
  title: string;
  body: string;
  visible_to: 'All Members' | 'Leaders Only' | 'Youth';
  expires_at?: string;
  created_by: string;
  created_at: string;
}

export interface PrayerRequest {
  id: string;
  member_name: string;
  request: string;
  category: 'Health' | 'Family' | 'Finance' | 'Salvation' | 'Other';
  visibility: 'Prayer Team Only' | 'All Members' | 'Anonymous';
  created_at: string;
}

export interface Group {
  id: string;
  name: string;
  description?: string;
  leader_id?: string;
  meeting_day?: string;
  meeting_time?: string;
  created_at: string;
}

export interface Volunteer {
  id: string;
  member_id: string;
  role: string;
  department: string;
  assigned_at: string;
}

export interface Database {
  public: {
    Tables: {
      members: { Row: Member; Insert: Omit<Member, 'id' | 'created_at'>; Update: Partial<Member>; };
      events: { Row: ChurchEvent; Insert: Omit<ChurchEvent, 'id' | 'created_at'>; Update: Partial<ChurchEvent>; };
      giving: {
        Row: Giving;
        Insert: {
          member_id: string;
          type: 'Tithe' | 'Offering' | 'Donation' | 'Special Seed';
          amount: number;
          currency?: 'USD' | 'LRD';
          payment_method?: 'Cash' | 'Bank Transfer' | 'POS' | 'Online';
          note?: string;
          giving_date?: string;
          giving_time?: string;
          recorded_by: string;
        };
        Update: Partial<Giving>;
      };
      attendance: { Row: Attendance; Insert: Omit<Attendance, 'id'>; Update: Partial<Attendance>; };
      announcements: { Row: Announcement; Insert: Omit<Announcement, 'id' | 'created_at'>; Update: Partial<Announcement>; };
      prayer_requests: { Row: PrayerRequest; Insert: Omit<PrayerRequest, 'id' | 'created_at'>; Update: Partial<PrayerRequest>; };
      groups: { Row: Group; Insert: Omit<Group, 'id' | 'created_at'>; Update: Partial<Group>; };
      volunteers: { Row: Volunteer; Insert: Omit<Volunteer, 'id'>; Update: Partial<Volunteer>; };
    };
  };
}
