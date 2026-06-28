-- Migration: SOS and Gam Guardian System
-- Description: Adds tables for emergency contacts, user locations, and help requests.

-- 1. Create Emergency Contacts Table
CREATE TABLE emergency_contacts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    contact_name TEXT NOT NULL,
    contact_phone TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- RLS for emergency_contacts
ALTER TABLE emergency_contacts ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their own emergency contacts" ON emergency_contacts FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own emergency contacts" ON emergency_contacts FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can delete their own emergency contacts" ON emergency_contacts FOR DELETE USING (auth.uid() = user_id);

-- 2. Create User Locations Table (for tracking last known city/coordinates)
CREATE TABLE user_locations (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    lat DOUBLE PRECISION,
    lng DOUBLE PRECISION,
    city TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- RLS for user_locations
ALTER TABLE user_locations ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view all user locations" ON user_locations FOR SELECT USING (true); -- needed for ambassador lookup
CREATE POLICY "Users can update their own location" ON user_locations FOR ALL USING (auth.uid() = user_id);

-- 3. Create Help Requests Table
CREATE TABLE help_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    requester_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    type TEXT NOT NULL CHECK (type IN ('sos', 'urgent', 'general')),
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'resolved')),
    location_lat DOUBLE PRECISION,
    location_lng DOUBLE PRECISION,
    city TEXT,
    description TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- RLS for help_requests
ALTER TABLE help_requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can view active help requests" ON help_requests FOR SELECT USING (true);
CREATE POLICY "Users can insert their own help requests" ON help_requests FOR INSERT WITH CHECK (auth.uid() = requester_id);
CREATE POLICY "Users can resolve their own help requests" ON help_requests FOR UPDATE USING (auth.uid() = requester_id);
