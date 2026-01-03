-- =====================================================
-- FAMILY & COMMUNITY MANAGEMENT PLATFORM
-- Supabase Database Schema
-- =====================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- ENUMS
-- =====================================================

-- User roles with strict hierarchy
CREATE TYPE user_role AS ENUM ('developer', 'head_admin', 'admin', 'user');

-- User approval status
CREATE TYPE approval_status AS ENUM ('pending', 'approved', 'rejected');

-- Education levels
CREATE TYPE education_level AS ENUM ('no_study', 'school', 'college', 'degree');

-- Marital status
CREATE TYPE marital_status AS ENUM ('single', 'married', 'divorced', 'widowed');

-- Blood groups
CREATE TYPE blood_group AS ENUM ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-');

-- Form field types
CREATE TYPE field_type AS ENUM ('text', 'dropdown', 'boolean', 'file');

-- File types for form uploads
CREATE TYPE file_type AS ENUM ('pdf', 'image', 'any');

-- =====================================================
-- TABLES
-- =====================================================

-- Users table (linked to Supabase Auth)
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT UNIQUE NOT NULL,
    role user_role DEFAULT 'user' NOT NULL,
    status approval_status DEFAULT 'pending' NOT NULL,
    is_family_head BOOLEAN DEFAULT NULL,
    family_head_id UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    last_login_at TIMESTAMPTZ
);

-- Families table (family head registration data)
CREATE TABLE families (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    first_name TEXT NOT NULL,
    surname TEXT NOT NULL,
    date_of_birth DATE NOT NULL,
    father_name TEXT NOT NULL,
    mother_name TEXT NOT NULL,
    mobile_number TEXT NOT NULL,
    address TEXT NOT NULL,
    blood_group blood_group NOT NULL,
    profession TEXT NOT NULL,
    education_level education_level NOT NULL,
    degree_name TEXT,
    marital_status marital_status NOT NULL,
    partner_first_name TEXT,
    partner_surname TEXT,
    partner_dob DATE,
    partner_father_name TEXT,
    partner_mother_name TEXT,
    partner_mobile TEXT,
    partner_blood_group blood_group,
    partner_profession TEXT,
    partner_education_level education_level,
    partner_degree_name TEXT,
    profile_image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- Constraints
    CONSTRAINT degree_name_required CHECK (
        (education_level = 'degree' AND degree_name IS NOT NULL) OR
        (education_level != 'degree')
    ),
    CONSTRAINT partner_details_required CHECK (
        (marital_status = 'married' AND
         partner_first_name IS NOT NULL AND
         partner_surname IS NOT NULL AND
         partner_dob IS NOT NULL) OR
        (marital_status != 'married')
    )
);

-- Family members table
CREATE TABLE family_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    family_head_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    user_id UUID UNIQUE REFERENCES users(id) ON DELETE SET NULL,
    email TEXT UNIQUE NOT NULL,
    first_name TEXT NOT NULL,
    surname TEXT NOT NULL,
    relationship TEXT NOT NULL,
    date_of_birth DATE,
    mobile_number TEXT,
    blood_group blood_group,
    profile_image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- Approval requests table
CREATE TABLE approval_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    requested_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    reviewed_at TIMESTAMPTZ,
    reviewed_by UUID REFERENCES users(id) ON DELETE SET NULL,
    status approval_status DEFAULT 'pending' NOT NULL,
    notes TEXT,

    -- Only one pending request per user
    CONSTRAINT unique_pending_request UNIQUE (user_id, status)
);

-- Groups table
CREATE TABLE groups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    description TEXT,
    is_default BOOLEAN DEFAULT FALSE NOT NULL,
    is_private BOOLEAN DEFAULT FALSE NOT NULL,
    created_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- Group members table
CREATE TABLE group_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    joined_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- User can only be in a group once
    CONSTRAINT unique_group_membership UNIQUE (group_id, user_id)
);

-- Messages table
CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    content TEXT,
    image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- Message must have either content or image
    CONSTRAINT message_content_required CHECK (
        content IS NOT NULL OR image_url IS NOT NULL
    )
);

-- Advertisements table
CREATE TABLE advertisements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    image_url TEXT NOT NULL,
    caption TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- Forms table (dynamic form builder)
CREATE TABLE forms (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    description TEXT,
    created_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    is_active BOOLEAN DEFAULT TRUE NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- Form fields table
CREATE TABLE form_fields (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    form_id UUID NOT NULL REFERENCES forms(id) ON DELETE CASCADE,
    field_label TEXT NOT NULL,
    field_type field_type NOT NULL,
    is_required BOOLEAN DEFAULT FALSE NOT NULL,
    dropdown_options TEXT[], -- JSON array for dropdown options
    allowed_file_type file_type, -- Only for file type fields
    field_order INTEGER NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- Ensure dropdown has options
    CONSTRAINT dropdown_options_required CHECK (
        (field_type = 'dropdown' AND dropdown_options IS NOT NULL AND array_length(dropdown_options, 1) > 0) OR
        (field_type != 'dropdown')
    ),

    -- Ensure file type is set for file fields
    CONSTRAINT file_type_required CHECK (
        (field_type = 'file' AND allowed_file_type IS NOT NULL) OR
        (field_type != 'file')
    )
);

-- Form responses table
CREATE TABLE form_responses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    form_id UUID NOT NULL REFERENCES forms(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    submitted_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- User can only submit a form once
    CONSTRAINT unique_form_submission UNIQUE (form_id, user_id)
);

-- Form response values table
CREATE TABLE form_response_values (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    response_id UUID NOT NULL REFERENCES form_responses(id) ON DELETE CASCADE,
    field_id UUID NOT NULL REFERENCES form_fields(id) ON DELETE CASCADE,
    text_value TEXT,
    boolean_value BOOLEAN,
    file_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- Only one value per field per response
    CONSTRAINT unique_field_response UNIQUE (response_id, field_id)
);

-- =====================================================
-- INDEXES
-- =====================================================

-- Users indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_users_family_head_id ON users(family_head_id);

-- Families indexes
CREATE INDEX idx_families_user_id ON families(user_id);
CREATE INDEX idx_families_email ON families(email);

-- Family members indexes
CREATE INDEX idx_family_members_family_head_id ON family_members(family_head_id);
CREATE INDEX idx_family_members_user_id ON family_members(user_id);
CREATE INDEX idx_family_members_email ON family_members(email);

-- Approval requests indexes
CREATE INDEX idx_approval_requests_user_id ON approval_requests(user_id);
CREATE INDEX idx_approval_requests_status ON approval_requests(status);
CREATE INDEX idx_approval_requests_reviewed_by ON approval_requests(reviewed_by);

-- Groups indexes
CREATE INDEX idx_groups_created_by ON groups(created_by);
CREATE INDEX idx_groups_is_default ON groups(is_default);
-- Only one default group allowed (Partial Index)
CREATE UNIQUE INDEX only_one_default ON groups (is_default) WHERE is_default = TRUE;

-- Group members indexes
CREATE INDEX idx_group_members_group_id ON group_members(group_id);
CREATE INDEX idx_group_members_user_id ON group_members(user_id);

-- Messages indexes
CREATE INDEX idx_messages_group_id ON messages(group_id);
CREATE INDEX idx_messages_user_id ON messages(user_id);
CREATE INDEX idx_messages_created_at ON messages(created_at DESC);

-- Advertisements indexes
CREATE INDEX idx_advertisements_user_id ON advertisements(user_id);
CREATE INDEX idx_advertisements_created_at ON advertisements(created_at DESC);

-- Forms indexes
CREATE INDEX idx_forms_created_by ON forms(created_by);
CREATE INDEX idx_forms_is_active ON forms(is_active);

-- Form fields indexes
CREATE INDEX idx_form_fields_form_id ON form_fields(form_id);
CREATE INDEX idx_form_fields_order ON form_fields(form_id, field_order);

-- Form responses indexes
CREATE INDEX idx_form_responses_form_id ON form_responses(form_id);
CREATE INDEX idx_form_responses_user_id ON form_responses(user_id);

-- Form response values indexes
CREATE INDEX idx_form_response_values_response_id ON form_response_values(response_id);
CREATE INDEX idx_form_response_values_field_id ON form_response_values(field_id);

-- =====================================================
-- TRIGGERS
-- =====================================================

-- Update updated_at timestamp automatically
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_families_updated_at BEFORE UPDATE ON families
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_family_members_updated_at BEFORE UPDATE ON family_members
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_groups_updated_at BEFORE UPDATE ON groups
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_advertisements_updated_at BEFORE UPDATE ON advertisements
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_forms_updated_at BEFORE UPDATE ON forms
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Auto-create user record on auth signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.users (id, email, role, status)
    VALUES (
        NEW.id,
        NEW.email,
        'user',
        'pending'
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Auto-create approval request when user is created
CREATE OR REPLACE FUNCTION create_approval_request()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'pending' THEN
        INSERT INTO approval_requests (user_id, status)
        VALUES (NEW.id, 'pending')
        ON CONFLICT (user_id, status) DO NOTHING;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER create_approval_on_user_creation
    AFTER INSERT ON users
    FOR EACH ROW EXECUTE FUNCTION create_approval_request();

-- Auto-add approved users to default group
CREATE OR REPLACE FUNCTION add_to_default_group()
RETURNS TRIGGER AS $$
DECLARE
    default_group_id UUID;
BEGIN
    IF NEW.status = 'approved' AND OLD.status = 'pending' THEN
        SELECT id INTO default_group_id FROM groups WHERE is_default = TRUE LIMIT 1;

        IF default_group_id IS NOT NULL THEN
            INSERT INTO group_members (group_id, user_id)
            VALUES (default_group_id, NEW.id)
            ON CONFLICT (group_id, user_id) DO NOTHING;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER add_approved_user_to_default_group
    AFTER UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION add_to_default_group();

-- Update approval request when user status changes
CREATE OR REPLACE FUNCTION update_approval_request_status()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status != OLD.status THEN
        UPDATE approval_requests
        SET
            status = NEW.status,
            reviewed_at = NOW()
        WHERE user_id = NEW.id AND status = 'pending';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER sync_approval_request_status
    AFTER UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_approval_request_status();

-- =====================================================
-- STORAGE BUCKETS
-- =====================================================

-- Note: Storage buckets must be created via Supabase Dashboard or API
-- Bucket names:
-- - profile-images
-- - chat-images
-- - advertisements
-- - form-uploads

-- =====================================================
-- INITIAL DATA
-- =====================================================

-- Create default General group (must be run after first admin user is created)
-- INSERT INTO groups (name, description, is_default, is_private, created_by)
-- VALUES ('General', 'Default community group for all members', TRUE, FALSE, '<FIRST_ADMIN_USER_ID>');

-- =====================================================
-- COMMENTS
-- =====================================================

COMMENT ON TABLE users IS 'Core user accounts linked to Supabase Auth';
COMMENT ON TABLE families IS 'Family head registration data with detailed profile';
COMMENT ON TABLE family_members IS 'Family members linked to family head';
COMMENT ON TABLE approval_requests IS 'User approval workflow tracking';
COMMENT ON TABLE groups IS 'Chat groups with default and private options';
COMMENT ON TABLE group_members IS 'Group membership associations';
COMMENT ON TABLE messages IS 'Group chat messages with text and images';
COMMENT ON TABLE advertisements IS 'Community announcements and advertisements';
COMMENT ON TABLE forms IS 'Dynamic form definitions created by developers';
COMMENT ON TABLE form_fields IS 'Field configurations for dynamic forms';
COMMENT ON TABLE form_responses IS 'User submissions for forms';
COMMENT ON TABLE form_response_values IS 'Individual field values for form responses';
