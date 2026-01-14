-- =====================================================
-- GROUP CONTROL SYSTEM MIGRATION
-- Adds visibility, permissions, and role management
-- =====================================================

-- =====================================================
-- ENUMS
-- =====================================================

-- Group visibility types
CREATE TYPE group_visibility AS ENUM ('public', 'limited');

-- Group permission types
CREATE TYPE group_permission_type AS ENUM ('messages', 'video', 'files', 'media');

-- Group member roles
CREATE TYPE group_member_role AS ENUM ('admin', 'member', 'restricted');

-- =====================================================
-- ALTER EXISTING TABLES
-- =====================================================

-- Add visibility column to groups table
ALTER TABLE groups
ADD COLUMN visibility group_visibility DEFAULT 'public' NOT NULL;

-- Create index for visibility filtering
CREATE INDEX idx_groups_visibility ON groups(visibility);

-- =====================================================
-- NEW TABLES
-- =====================================================

-- Group permissions table (group-wide permission settings)
CREATE TABLE group_permissions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    permission_type group_permission_type NOT NULL,
    is_enabled BOOLEAN DEFAULT TRUE NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- Each permission type can only exist once per group
    CONSTRAINT unique_group_permission UNIQUE (group_id, permission_type)
);

-- Group member roles table (member-specific roles and permissions)
CREATE TABLE group_member_roles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role group_member_role DEFAULT 'member' NOT NULL,
    can_send_messages BOOLEAN DEFAULT NULL, -- NULL means inherit from group
    can_send_video BOOLEAN DEFAULT NULL,
    can_send_files BOOLEAN DEFAULT NULL,
    can_send_images BOOLEAN DEFAULT NULL,
    assigned_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    assigned_by UUID REFERENCES users(id) ON DELETE SET NULL,

    -- Each user can only have one role per group
    CONSTRAINT unique_member_role UNIQUE (group_id, user_id)
);

-- =====================================================
-- INDEXES
-- =====================================================

CREATE INDEX idx_group_permissions_group_id ON group_permissions(group_id);
CREATE INDEX idx_group_permissions_type ON group_permissions(permission_type);

CREATE INDEX idx_group_member_roles_group_id ON group_member_roles(group_id);
CREATE INDEX idx_group_member_roles_user_id ON group_member_roles(user_id);
CREATE INDEX idx_group_member_roles_role ON group_member_roles(role);

-- =====================================================
-- TRIGGERS
-- =====================================================

-- Update updated_at timestamp for group_permissions
CREATE TRIGGER update_group_permissions_updated_at 
    BEFORE UPDATE ON group_permissions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Auto-create default permissions when a group is created
CREATE OR REPLACE FUNCTION create_default_group_permissions()
RETURNS TRIGGER AS $$
BEGIN
    -- Create all permission types as enabled by default
    INSERT INTO group_permissions (group_id, permission_type, is_enabled)
    VALUES 
        (NEW.id, 'messages', TRUE),
        (NEW.id, 'video', TRUE),
        (NEW.id, 'files', TRUE),
        (NEW.id, 'media', TRUE);
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER create_group_permissions_on_group_creation
    AFTER INSERT ON groups
    FOR EACH ROW EXECUTE FUNCTION create_default_group_permissions();

-- Auto-assign creator as admin when group is created
CREATE OR REPLACE FUNCTION assign_creator_as_admin()
RETURNS TRIGGER AS $$
BEGIN
    -- The creator is already added as a member via existing trigger
    -- Now we assign them the admin role
    INSERT INTO group_member_roles (group_id, user_id, role, assigned_by)
    VALUES (NEW.id, NEW.created_by, 'admin', NEW.created_by)
    ON CONFLICT (group_id, user_id) 
    DO UPDATE SET role = 'admin';
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER assign_admin_on_group_creation
    AFTER INSERT ON groups
    FOR EACH ROW EXECUTE FUNCTION assign_creator_as_admin();

-- Auto-assign member role when user joins group
CREATE OR REPLACE FUNCTION assign_member_role_on_join()
RETURNS TRIGGER AS $$
BEGIN
    -- Assign default member role if not already assigned
    INSERT INTO group_member_roles (group_id, user_id, role)
    VALUES (NEW.group_id, NEW.user_id, 'member')
    ON CONFLICT (group_id, user_id) DO NOTHING;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER assign_role_on_group_join
    AFTER INSERT ON group_members
    FOR EACH ROW EXECUTE FUNCTION assign_member_role_on_join();

-- =====================================================
-- HELPER FUNCTIONS
-- =====================================================

-- Function to check if user can access a group
CREATE OR REPLACE FUNCTION can_user_access_group(
    p_user_id UUID,
    p_group_id UUID
)
RETURNS BOOLEAN AS $$
DECLARE
    v_visibility group_visibility;
    v_is_member BOOLEAN;
BEGIN
    -- Get group visibility
    SELECT visibility INTO v_visibility
    FROM groups
    WHERE id = p_group_id;
    
    -- If group doesn't exist, return false
    IF NOT FOUND THEN
        RETURN FALSE;
    END IF;
    
    -- If public, anyone can access
    IF v_visibility = 'public' THEN
        RETURN TRUE;
    END IF;
    
    -- If limited, check membership
    SELECT EXISTS(
        SELECT 1 FROM group_members
        WHERE group_id = p_group_id AND user_id = p_user_id
    ) INTO v_is_member;
    
    RETURN v_is_member;
END;
$$ LANGUAGE plpgsql;

-- Function to check if user is group admin
CREATE OR REPLACE FUNCTION is_user_group_admin(
    p_user_id UUID,
    p_group_id UUID
)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS(
        SELECT 1 FROM group_member_roles
        WHERE group_id = p_group_id 
        AND user_id = p_user_id 
        AND role = 'admin'
    );
END;
$$ LANGUAGE plpgsql;

-- Function to check if user can send specific content type
CREATE OR REPLACE FUNCTION can_user_send_content(
    p_user_id UUID,
    p_group_id UUID,
    p_content_type group_permission_type
)
RETURNS BOOLEAN AS $$
DECLARE
    v_group_permission BOOLEAN;
    v_user_permission BOOLEAN;
    v_user_role group_member_role;
BEGIN
    -- Get user role
    SELECT role INTO v_user_role
    FROM group_member_roles
    WHERE group_id = p_group_id AND user_id = p_user_id;
    
    -- If restricted, cannot send anything
    IF v_user_role = 'restricted' THEN
        RETURN FALSE;
    END IF;
    
    -- Get group-wide permission
    SELECT is_enabled INTO v_group_permission
    FROM group_permissions
    WHERE group_id = p_group_id AND permission_type = p_content_type;
    
    -- If group permission is disabled, check user-specific override
    IF v_group_permission = FALSE THEN
        -- Check user-specific permission based on content type
        SELECT CASE p_content_type
            WHEN 'messages' THEN can_send_messages
            WHEN 'video' THEN can_send_video
            WHEN 'files' THEN can_send_files
            WHEN 'media' THEN COALESCE(can_send_images, can_send_video, can_send_files)
        END INTO v_user_permission
        FROM group_member_roles
        WHERE group_id = p_group_id AND user_id = p_user_id;
        
        -- If user has explicit permission, allow
        RETURN COALESCE(v_user_permission, FALSE);
    END IF;
    
    -- Group permission is enabled, allow
    RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- DATA MIGRATION
-- =====================================================

-- Migrate existing groups to public visibility
-- (Already set by default in ALTER TABLE)

-- Assign admin role to existing group creators
INSERT INTO group_member_roles (group_id, user_id, role, assigned_by)
SELECT id, created_by, 'admin', created_by
FROM groups
ON CONFLICT (group_id, user_id) DO UPDATE SET role = 'admin';

-- Assign member role to existing group members
INSERT INTO group_member_roles (group_id, user_id, role)
SELECT gm.group_id, gm.user_id, 'member'
FROM group_members gm
ON CONFLICT (group_id, user_id) DO NOTHING;

-- =====================================================
-- COMMENTS
-- =====================================================

COMMENT ON TYPE group_visibility IS 'Group visibility: public (all users) or limited (selected members only)';
COMMENT ON TYPE group_permission_type IS 'Content types that can be controlled: messages, video, files, or media (all)';
COMMENT ON TYPE group_member_role IS 'Member roles: admin (full control), member (normal), restricted (read-only)';

COMMENT ON TABLE group_permissions IS 'Group-wide permission settings for content types';
COMMENT ON TABLE group_member_roles IS 'Member-specific roles and permission overrides';

COMMENT ON FUNCTION can_user_access_group IS 'Check if user can view and enter a group based on visibility';
COMMENT ON FUNCTION is_user_group_admin IS 'Check if user has admin role in a group';
COMMENT ON FUNCTION can_user_send_content IS 'Check if user can send specific content type in a group';
