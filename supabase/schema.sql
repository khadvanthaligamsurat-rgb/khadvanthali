-- =====================================================
-- FAMILY & COMMUNITY MANAGEMENT PLATFORM
-- Final Consolidated Database Schema (Simplified Permissions - RLS DISABLED)
-- =====================================================

-- =====================================================
-- 0. CLEANUP (Idempotent Reset)
-- =====================================================

DROP TABLE IF EXISTS public.form_response_values CASCADE;
DROP TABLE IF EXISTS public.form_responses CASCADE;
DROP TABLE IF EXISTS public.form_fields CASCADE;
DROP TABLE IF EXISTS public.forms CASCADE;
DROP TABLE IF EXISTS public.advertisements CASCADE;
DROP TABLE IF EXISTS public.message_read_receipts CASCADE;
DROP TABLE IF EXISTS public.message_reactions CASCADE;
DROP TABLE IF EXISTS public.messages CASCADE;
DROP TABLE IF EXISTS public.group_permissions CASCADE;
DROP TABLE IF EXISTS public.group_members CASCADE;
DROP TABLE IF EXISTS public.groups CASCADE;
DROP TABLE IF EXISTS public.approval_requests CASCADE;
DROP TABLE IF EXISTS public.family_members CASCADE;
DROP TABLE IF EXISTS public.families CASCADE;
DROP TABLE IF EXISTS public.users CASCADE;

DROP TYPE IF EXISTS public.user_role CASCADE;
DROP TYPE IF EXISTS public.approval_status CASCADE;
DROP TYPE IF EXISTS public.education_level CASCADE;
DROP TYPE IF EXISTS public.marital_status CASCADE;
DROP TYPE IF EXISTS public.blood_group CASCADE;
DROP TYPE IF EXISTS public.field_type CASCADE;
DROP TYPE IF EXISTS public.file_type CASCADE;
DROP TYPE IF EXISTS public.group_visibility CASCADE;
DROP TYPE IF EXISTS public.group_permission_type CASCADE;
DROP TYPE IF EXISTS public.group_member_role CASCADE;

-- Cleanup external objects (Safely)
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Robust suppression for storage policies to avoid permission and "already exists" errors
DO $$
BEGIN
    EXECUTE 'DROP POLICY IF EXISTS "Public Read Objects" ON storage.objects';
    EXECUTE 'DROP POLICY IF EXISTS "Auth Upload Objects" ON storage.objects';
    EXECUTE 'DROP POLICY IF EXISTS "Owner Manage Objects" ON storage.objects';
    EXECUTE 'DROP POLICY IF EXISTS "Storage access" ON storage.objects';
    EXECUTE 'DROP POLICY IF EXISTS "Storage upload" ON storage.objects';
    EXECUTE 'DROP POLICY IF EXISTS "Storage manage" ON storage.objects';
    EXECUTE 'DROP POLICY IF EXISTS "Allow All" ON storage.objects';
EXCEPTION
    WHEN others THEN NULL;
END $$;

-- =====================================================
-- 1. EXTENSIONS
-- =====================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =====================================================
-- 2. ENUMS
-- =====================================================

CREATE TYPE user_role AS ENUM ('developer', 'head_admin', 'admin', 'user');
CREATE TYPE approval_status AS ENUM ('pending', 'approved', 'rejected');
CREATE TYPE education_level AS ENUM ('no_study', 'school', 'college', 'degree');
CREATE TYPE marital_status AS ENUM ('unmarried', 'married');
CREATE TYPE blood_group AS ENUM ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-');
CREATE TYPE field_type AS ENUM ('text', 'dropdown', 'boolean', 'file');
CREATE TYPE file_type AS ENUM ('pdf', 'image', 'any');
CREATE TYPE group_visibility AS ENUM ('public', 'limited');
CREATE TYPE group_permission_type AS ENUM ('messages', 'video', 'files', 'media');
CREATE TYPE group_member_role AS ENUM ('admin', 'member', 'restricted');

-- =====================================================
-- 3. TABLES
-- =====================================================

-- 1. Users table
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT UNIQUE NOT NULL,
    role user_role DEFAULT 'user' NOT NULL,
    status approval_status DEFAULT 'pending' NOT NULL,
    full_name TEXT,
    profile_image_url TEXT,
    is_family_head BOOLEAN DEFAULT NULL,
    family_head_id UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    last_login_at TIMESTAMPTZ
);

-- 2. Families table
CREATE TABLE families (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    mobile_number TEXT NOT NULL,
    date_of_birth DATE NOT NULL,
    gender TEXT NOT NULL,
    blood_group blood_group,
    address TEXT NOT NULL,
    city TEXT NOT NULL,
    state TEXT NOT NULL,
    pincode TEXT NOT NULL,
    native_village TEXT NOT NULL,
    profession TEXT NOT NULL,
    education_level education_level NOT NULL,
    degree_name TEXT,
    marital_status marital_status NOT NULL,
    partner_name TEXT,
    marriage_date DATE,
    profile_image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    CONSTRAINT degree_name_required CHECK (
        (education_level = 'degree' AND degree_name IS NOT NULL) OR (education_level != 'degree')
    ),
    CONSTRAINT partner_name_required CHECK (
        (marital_status = 'married' AND partner_name IS NOT NULL) OR (marital_status != 'married')
    ),
    CONSTRAINT gender_valid CHECK (gender IN ('Male', 'Female', 'Other'))
);

-- 3. Family members table
CREATE TABLE family_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    family_head_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    user_id UUID UNIQUE REFERENCES users(id) ON DELETE SET NULL,
    email TEXT UNIQUE NOT NULL,
    first_name TEXT NOT NULL,
    surname TEXT NOT NULL,
    relationship TEXT NOT NULL,
    gender TEXT NOT NULL,
    marital_status marital_status NOT NULL,
    date_of_birth DATE,
    mobile_number TEXT,
    blood_group blood_group,
    profile_image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    CONSTRAINT family_member_gender_valid CHECK (gender IN ('Male', 'Female', 'Other'))
);

-- 4. Approval requests table
CREATE TABLE approval_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    status approval_status DEFAULT 'pending' NOT NULL,
    reviewer_id UUID REFERENCES users(id) ON DELETE SET NULL,
    review_notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    reviewed_at TIMESTAMPTZ
);

-- 5. Groups table
CREATE TABLE groups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    description TEXT,
    image_url TEXT,
    is_default BOOLEAN DEFAULT FALSE NOT NULL,
    is_private BOOLEAN DEFAULT FALSE NOT NULL,
    visibility group_visibility DEFAULT 'public' NOT NULL,
    created_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- 6. Group members table
CREATE TABLE group_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role group_member_role DEFAULT 'member' NOT NULL,
    joined_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    assigned_by UUID REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT unique_group_membership UNIQUE (group_id, user_id)
);

-- 7. Group permissions table
CREATE TABLE group_permissions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    permission_type group_permission_type NOT NULL,
    is_enabled BOOLEAN DEFAULT TRUE NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_group_permission UNIQUE (group_id, permission_type)
);

-- 8. Messages table
CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    content TEXT,
    image_url TEXT,
    file_url TEXT,
    type TEXT DEFAULT 'text' CHECK (type IN ('text', 'image', 'video', 'audio', 'file')),
    reply_to_message_id UUID REFERENCES messages(id) ON DELETE SET NULL,
    is_forwarded BOOLEAN DEFAULT FALSE,
    metadata JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- 9. Message reactions & receipts
CREATE TABLE message_reactions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    reaction TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    UNIQUE(message_id, user_id, reaction)
);

CREATE TABLE message_read_receipts (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    read_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    UNIQUE(message_id, user_id)
);

-- 10. Advertisements table
CREATE TABLE advertisements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    image_url TEXT NOT NULL,
    caption TEXT,
    width INTEGER,
    height INTEGER,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- 11. Forms system
CREATE TABLE forms (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    description TEXT,
    created_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    is_active BOOLEAN DEFAULT TRUE NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE form_fields (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    form_id UUID NOT NULL REFERENCES forms(id) ON DELETE CASCADE,
    field_label TEXT NOT NULL,
    field_type field_type NOT NULL,
    is_required BOOLEAN DEFAULT FALSE NOT NULL,
    dropdown_options TEXT[],
    allowed_file_type file_type,
    field_order INTEGER NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT dropdown_options_required CHECK (
        (field_type = 'dropdown' AND dropdown_options IS NOT NULL AND array_length(dropdown_options, 1) > 0) OR (field_type != 'dropdown')
    ),
    CONSTRAINT file_type_required CHECK (
        (field_type = 'file' AND allowed_file_type IS NOT NULL) OR (field_type != 'file')
    )
);

CREATE TABLE form_responses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    form_id UUID NOT NULL REFERENCES forms(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    submitted_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_form_submission UNIQUE (form_id, user_id)
);

CREATE TABLE form_response_values (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    response_id UUID NOT NULL REFERENCES form_responses(id) ON DELETE CASCADE,
    field_id UUID NOT NULL REFERENCES form_fields(id) ON DELETE CASCADE,
    text_value TEXT,
    boolean_value BOOLEAN,
    file_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_field_response UNIQUE (response_id, field_id)
);

-- =====================================================
-- 4. INDEXES
-- =====================================================

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_families_user_id ON families(user_id);
CREATE INDEX idx_family_members_email ON family_members(email);
CREATE INDEX idx_approval_requests_user_id ON approval_requests(user_id);
CREATE INDEX idx_groups_is_default ON groups(is_default);
CREATE INDEX idx_messages_group_id ON messages(group_id);
CREATE INDEX idx_messages_created_at ON messages(created_at DESC);
CREATE INDEX idx_advertisements_created_at ON advertisements(created_at DESC);
CREATE UNIQUE INDEX only_one_default ON groups (is_default) WHERE is_default = TRUE;

-- =====================================================
-- 5. FUNCTIONS & TRIGGERS
-- =====================================================

-- 1. Timestamp utility
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. New User Handler (Synced Profile)
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
    family_member_record RECORD;
    v_email TEXT;
BEGIN
    v_email := LOWER(COALESCE(NEW.email, ''));
    
    IF v_email = '' THEN
        RETURN NEW;
    END IF;

    SELECT * INTO family_member_record FROM public.family_members WHERE LOWER(email) = v_email;

    IF FOUND THEN
        INSERT INTO public.users (id, email, role, status, family_head_id, full_name, profile_image_url)
        VALUES (
            NEW.id, v_email, 'user', 'approved', 
            family_member_record.family_head_id, 
            family_member_record.first_name || ' ' || family_member_record.surname,
            family_member_record.profile_image_url
        ) ON CONFLICT (id) DO NOTHING;
        UPDATE public.family_members SET user_id = NEW.id WHERE LOWER(email) = v_email;
    ELSE
        INSERT INTO public.users (id, email, role, status)
        VALUES (NEW.id, v_email, 'user', 'pending') ON CONFLICT (id) DO NOTHING;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 3. Detail Syncing
CREATE OR REPLACE FUNCTION sync_family_head_details()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE users SET full_name = NEW.full_name, profile_image_url = NEW.profile_image_url
    WHERE id = NEW.user_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER sync_family_head_details_trigger AFTER INSERT OR UPDATE ON families
    FOR EACH ROW EXECUTE FUNCTION sync_family_head_details();

-- 4. Group Triggers
CREATE OR REPLACE FUNCTION create_default_group_permissions()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO group_permissions (group_id, permission_type, is_enabled)
    VALUES (NEW.id, 'messages', TRUE), (NEW.id, 'video', TRUE), (NEW.id, 'files', TRUE), (NEW.id, 'media', TRUE);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER create_group_permissions_on_group_creation AFTER INSERT ON groups
    FOR EACH ROW EXECUTE FUNCTION create_default_group_permissions();

CREATE OR REPLACE FUNCTION assign_creator_as_admin()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO group_members (group_id, user_id, role, assigned_by)
    VALUES (NEW.id, NEW.created_by, 'admin', NEW.created_by)
    ON CONFLICT (group_id, user_id) DO UPDATE SET role = 'admin';
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER assign_admin_on_group_creation AFTER INSERT ON groups
    FOR EACH ROW EXECUTE FUNCTION assign_creator_as_admin();

-- 5. Approval Logic
CREATE OR REPLACE FUNCTION public.create_approval_request()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'pending' THEN
        INSERT INTO public.approval_requests (user_id, status)
        VALUES (NEW.id, 'pending') ON CONFLICT (user_id) DO NOTHING;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER create_approval_on_user_creation AFTER INSERT ON users
    FOR EACH ROW EXECUTE FUNCTION public.create_approval_request();

CREATE OR REPLACE FUNCTION public.sync_approval_request_status()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status != OLD.status THEN
        UPDATE public.approval_requests
        SET status = NEW.status, reviewed_at = NOW()
        WHERE user_id = NEW.id AND status = 'pending';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_user_status_change AFTER UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION public.sync_approval_request_status();

-- 6. Permissions RPC
CREATE OR REPLACE FUNCTION can_user_send_content(p_user_id UUID, p_group_id UUID, p_content_type TEXT)
RETURNS BOOLEAN AS $$
DECLARE
    v_group_permission BOOLEAN;
    v_user_role group_member_role;
    v_global_role user_role;
    v_type group_permission_type;
BEGIN
    -- 1. Try to cast the content type safely
    BEGIN
        v_type := p_content_type::group_permission_type;
    EXCEPTION WHEN OTHERS THEN
        RETURN FALSE;
    END;

    -- 2. Check Global Admin access first (highest tier)
    SELECT role INTO v_global_role FROM users WHERE id = p_user_id;
    IF v_global_role IN ('developer', 'head_admin', 'admin') THEN 
        RETURN TRUE; 
    END IF;

    -- 3. Check Group Member access
    SELECT role INTO v_user_role FROM group_members WHERE group_id = p_group_id AND user_id = p_user_id;

    -- 4. Guardians (Group Admins) have full access
    IF v_user_role = 'admin' THEN 
        RETURN TRUE; 
    END IF;

    -- 5. Restricted members have NO access
    IF v_user_role = 'restricted' THEN 
        RETURN FALSE; 
    END IF;

    -- 6. Standard Members and Non-Members bypass to Group Global settings
    -- This handles the "Is messaging enabled for this group?" part
    SELECT is_enabled INTO v_group_permission 
    FROM group_permissions 
    WHERE group_id = p_group_id AND permission_type = v_type;
    
    -- If the group has disabled this feature, block it (unless they were admin/global admin above)
    RETURN COALESCE(v_group_permission, TRUE); -- Default to TRUE if no permission row found
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- 6. PERMISSIONS (RLS DISABLED)
-- =====================================================

-- 1. Disable RLS for all core tables in public schema
ALTER TABLE public.users DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.families DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.family_members DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.groups DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_members DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_permissions DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_reactions DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_read_receipts DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.advertisements DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.forms DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.form_fields DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.form_responses DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.form_response_values DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.approval_requests DISABLE ROW LEVEL SECURITY;

-- 2. Grant access to all authenticated users (and anon for registration)
GRANT ALL ON ALL TABLES IN SCHEMA public TO postgres, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA public TO authenticated, anon;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO postgres, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO authenticated, anon;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO postgres, service_role;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO authenticated, anon;

-- =====================================================
-- 7. STORAGE & REALTIME
-- =====================================================

INSERT INTO storage.buckets (id, name, public)
VALUES ('profile-images', 'profile-images', true), ('chat-images', 'chat-images', true), ('advertisements', 'advertisements', true), ('form-uploads', 'form-uploads', true)
ON CONFLICT (id) DO NOTHING;

-- Safely create a single permissive policy for storage
DO $$
BEGIN
    EXECUTE 'CREATE POLICY "Allow All" ON storage.objects FOR ALL USING (true) WITH CHECK (true)';
EXCEPTION
    WHEN others THEN 
        -- If creating policy fails (already exists or permission), check if we can update it
        NULL;
END $$;

-- Enable RLS on storage just to be safe (Supabase standard), the Allow All policy handles access
DO $$
BEGIN
    EXECUTE 'ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY';
EXCEPTION
    WHEN others THEN NULL;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND tablename = 'messages') THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE messages;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND tablename = 'message_reactions') THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE message_reactions;
    END IF;
END $$;

ALTER TABLE messages REPLICA IDENTITY FULL;
ALTER TABLE message_reactions REPLICA IDENTITY FULL;

-- =====================================================
-- 8. PUSH NOTIFICATION RPCS
-- =====================================================

-- RPC for sending messages (replaces direct insert)
CREATE OR REPLACE FUNCTION public.send_group_message_rpc(
    p_group_id UUID,
    p_user_id UUID,
    p_content TEXT DEFAULT NULL,
    p_image_url TEXT DEFAULT NULL,
    p_file_url TEXT DEFAULT NULL,
    p_type TEXT DEFAULT 'text',
    p_reply_to_message_id UUID DEFAULT NULL,
    p_is_forwarded BOOLEAN DEFAULT FALSE,
    p_metadata JSONB DEFAULT '{}'::jsonb
)
RETURNS JSONB AS $$
DECLARE
    v_message_id UUID;
    v_result JSONB;
BEGIN
    INSERT INTO public.messages (
        group_id, user_id, content, image_url, file_url, 
        type, reply_to_message_id, is_forwarded, metadata
    )
    VALUES (
        p_group_id, p_user_id, p_content, p_image_url, p_file_url, 
        p_type, p_reply_to_message_id, p_is_forwarded, p_metadata
    )
    RETURNING id INTO v_message_id;

    SELECT jsonb_build_object(
        'id', m.id,
        'group_id', m.group_id,
        'user_id', m.user_id,
        'content', m.content,
        'image_url', m.image_url,
        'file_url', m.file_url,
        'type', m.type,
        'reply_to_message_id', m.reply_to_message_id,
        'is_forwarded', m.is_forwarded,
        'metadata', m.metadata,
        'created_at', m.created_at,
        'sender', jsonb_build_object(
            'id', u.id,
            'email', u.email,
            'full_name', u.full_name,
            'profile_image_url', u.profile_image_url
        )
    ) INTO v_result
    FROM public.messages m
    JOIN public.users u ON m.user_id = u.id
    WHERE m.id = v_message_id;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- RPC for creating advertisements (replaces direct insert)
CREATE OR REPLACE FUNCTION public.create_advertisement_rpc(
    p_user_id UUID,
    p_image_url TEXT,
    p_caption TEXT DEFAULT NULL,
    p_width INTEGER DEFAULT NULL,
    p_height INTEGER DEFAULT NULL
)
RETURNS JSONB AS $$
DECLARE
    v_ad_id UUID;
    v_result JSONB;
BEGIN
    INSERT INTO public.advertisements (
        user_id, image_url, caption, width, height
    )
    VALUES (
        p_user_id, p_image_url, p_caption, p_width, p_height
    )
    RETURNING id INTO v_ad_id;

    SELECT jsonb_build_object(
        'id', a.id,
        'user_id', a.user_id,
        'image_url', a.image_url,
        'caption', a.caption,
        'width', a.width,
        'height', a.height,
        'created_at', a.created_at,
        'updated_at', a.updated_at,
        'poster', jsonb_build_object(
            'id', u.id,
            'email', u.email,
            'full_name', u.full_name,
            'profile_image_url', u.profile_image_url
        )
    ) INTO v_result
    FROM public.advertisements a
    JOIN public.users u ON a.user_id = u.id
    WHERE a.id = v_ad_id;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
