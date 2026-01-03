-- =====================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- Family & Community Management Platform
-- =====================================================

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE families ENABLE ROW LEVEL SECURITY;
ALTER TABLE family_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE approval_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE advertisements ENABLE ROW LEVEL SECURITY;
ALTER TABLE forms ENABLE ROW LEVEL SECURITY;
ALTER TABLE form_fields ENABLE ROW LEVEL SECURITY;
ALTER TABLE form_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE form_response_values ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- HELPER FUNCTIONS
-- =====================================================

-- Get current user's role
CREATE OR REPLACE FUNCTION get_user_role(user_uuid UUID)
RETURNS user_role AS $$
    SELECT role FROM users WHERE id = user_uuid;
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- Check if user is approved
CREATE OR REPLACE FUNCTION is_user_approved(user_uuid UUID)
RETURNS BOOLEAN AS $$
    SELECT status = 'approved' FROM users WHERE id = user_uuid;
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- Check if user is admin or higher
CREATE OR REPLACE FUNCTION is_admin_or_higher(user_uuid UUID)
RETURNS BOOLEAN AS $$
    SELECT role IN ('developer', 'head_admin', 'admin') FROM users WHERE id = user_uuid;
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- Check if user is developer
CREATE OR REPLACE FUNCTION is_developer(user_uuid UUID)
RETURNS BOOLEAN AS $$
    SELECT role = 'developer' FROM users WHERE id = user_uuid;
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- Check if user is member of a group
CREATE OR REPLACE FUNCTION is_group_member(group_uuid UUID, user_uuid UUID)
RETURNS BOOLEAN AS $$
    SELECT EXISTS (
        SELECT 1 FROM group_members
        WHERE group_id = group_uuid AND user_id = user_uuid
    );
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- =====================================================
-- USERS TABLE POLICIES
-- =====================================================

-- Users can view their own profile
CREATE POLICY "Users can view own profile"
    ON users FOR SELECT
    USING (auth.uid() = id);

-- Approved users can view other approved users
CREATE POLICY "Approved users can view other approved users"
    ON users FOR SELECT
    USING (
        is_user_approved(auth.uid()) AND
        status = 'approved'
    );

-- Admins can view all users
CREATE POLICY "Admins can view all users"
    ON users FOR SELECT
    USING (is_admin_or_higher(auth.uid()));

-- Users can update their own last_login_at
CREATE POLICY "Users can update own last login"
    ON users FOR UPDATE
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- Admins can update user status and role
CREATE POLICY "Admins can update user status and role"
    ON users FOR UPDATE
    USING (is_admin_or_higher(auth.uid()))
    WITH CHECK (is_admin_or_higher(auth.uid()));

-- System can insert users (handled by trigger)
CREATE POLICY "System can insert users"
    ON users FOR INSERT
    WITH CHECK (true);

-- =====================================================
-- FAMILIES TABLE POLICIES
-- =====================================================

-- Users can view their own family data
CREATE POLICY "Users can view own family data"
    ON families FOR SELECT
    USING (auth.uid() = user_id);

-- Family members can view their family head's data
CREATE POLICY "Family members can view family head data"
    ON families FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE id = auth.uid() AND family_head_id = families.user_id
        )
    );

-- Approved users can view all families
CREATE POLICY "Approved users can view all families"
    ON families FOR SELECT
    USING (is_user_approved(auth.uid()));

-- Users can create their own family record (one-time)
CREATE POLICY "Users can create own family record"
    ON families FOR INSERT
    WITH CHECK (
        auth.uid() = user_id AND
        is_user_approved(auth.uid()) AND
        NOT EXISTS (SELECT 1 FROM families WHERE user_id = auth.uid())
    );

-- Users can update their own family data
CREATE POLICY "Users can update own family data"
    ON families FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- =====================================================
-- FAMILY_MEMBERS TABLE POLICIES
-- =====================================================

-- Family heads can view their family members
CREATE POLICY "Family heads can view their members"
    ON family_members FOR SELECT
    USING (auth.uid() = family_head_id);

-- Users can view their own family member record
CREATE POLICY "Users can view own family member record"
    ON family_members FOR SELECT
    USING (auth.uid() = user_id);

-- Approved users can view all family members
CREATE POLICY "Approved users can view all family members"
    ON family_members FOR SELECT
    USING (is_user_approved(auth.uid()));

-- Family heads can add family members
CREATE POLICY "Family heads can add members"
    ON family_members FOR INSERT
    WITH CHECK (
        auth.uid() = family_head_id AND
        is_user_approved(auth.uid())
    );

-- Family heads can update their family members
CREATE POLICY "Family heads can update their members"
    ON family_members FOR UPDATE
    USING (auth.uid() = family_head_id)
    WITH CHECK (auth.uid() = family_head_id);

-- Family heads can delete their family members
CREATE POLICY "Family heads can delete their members"
    ON family_members FOR DELETE
    USING (auth.uid() = family_head_id);

-- =====================================================
-- APPROVAL_REQUESTS TABLE POLICIES
-- =====================================================

-- Users can view their own approval requests
CREATE POLICY "Users can view own approval requests"
    ON approval_requests FOR SELECT
    USING (auth.uid() = user_id);

-- Admins can view all approval requests
CREATE POLICY "Admins can view all approval requests"
    ON approval_requests FOR SELECT
    USING (is_admin_or_higher(auth.uid()));

-- System can insert approval requests (trigger)
CREATE POLICY "System can insert approval requests"
    ON approval_requests FOR INSERT
    WITH CHECK (true);

-- Admins can update approval requests
CREATE POLICY "Admins can update approval requests"
    ON approval_requests FOR UPDATE
    USING (is_admin_or_higher(auth.uid()))
    WITH CHECK (is_admin_or_higher(auth.uid()));

-- =====================================================
-- GROUPS TABLE POLICIES
-- =====================================================

-- Approved users can view groups they are members of
CREATE POLICY "Users can view their groups"
    ON groups FOR SELECT
    USING (
        is_user_approved(auth.uid()) AND
        (
            is_default = TRUE OR
            is_group_member(id, auth.uid())
        )
    );

-- Admins can view all groups
CREATE POLICY "Admins can view all groups"
    ON groups FOR SELECT
    USING (is_admin_or_higher(auth.uid()));

-- Admins can create groups
CREATE POLICY "Admins can create groups"
    ON groups FOR INSERT
    WITH CHECK (
        is_admin_or_higher(auth.uid()) AND
        auth.uid() = created_by
    );

-- Admins can update groups they created
CREATE POLICY "Admins can update their groups"
    ON groups FOR UPDATE
    USING (
        is_admin_or_higher(auth.uid()) AND
        auth.uid() = created_by
    )
    WITH CHECK (
        is_admin_or_higher(auth.uid()) AND
        auth.uid() = created_by
    );

-- Admins can delete groups they created (except default)
CREATE POLICY "Admins can delete their groups"
    ON groups FOR DELETE
    USING (
        is_admin_or_higher(auth.uid()) AND
        auth.uid() = created_by AND
        is_default = FALSE
    );

-- =====================================================
-- GROUP_MEMBERS TABLE POLICIES
-- =====================================================

-- Users can view members of groups they belong to
CREATE POLICY "Users can view their group members"
    ON group_members FOR SELECT
    USING (
        is_user_approved(auth.uid()) AND
        is_group_member(group_id, auth.uid())
    );

-- Admins can view all group members
CREATE POLICY "Admins can view all group members"
    ON group_members FOR SELECT
    USING (is_admin_or_higher(auth.uid()));

-- Admins can add members to groups
CREATE POLICY "Admins can add group members"
    ON group_members FOR INSERT
    WITH CHECK (
        is_admin_or_higher(auth.uid()) AND
        EXISTS (
            SELECT 1 FROM groups
            WHERE id = group_id AND created_by = auth.uid()
        )
    );

-- System can auto-add users to default group (trigger)
CREATE POLICY "System can auto-add to default group"
    ON group_members FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM groups
            WHERE id = group_id AND is_default = TRUE
        )
    );

-- Admins can remove members from groups they created
CREATE POLICY "Admins can remove group members"
    ON group_members FOR DELETE
    USING (
        is_admin_or_higher(auth.uid()) AND
        EXISTS (
            SELECT 1 FROM groups
            WHERE id = group_id AND created_by = auth.uid()
        )
    );

-- Users can leave groups (except default)
CREATE POLICY "Users can leave groups"
    ON group_members FOR DELETE
    USING (
        auth.uid() = user_id AND
        NOT EXISTS (
            SELECT 1 FROM groups
            WHERE id = group_id AND is_default = TRUE
        )
    );

-- =====================================================
-- MESSAGES TABLE POLICIES
-- =====================================================

-- Group members can view messages in their groups
CREATE POLICY "Members can view group messages"
    ON messages FOR SELECT
    USING (
        is_user_approved(auth.uid()) AND
        is_group_member(group_id, auth.uid())
    );

-- Group members can send messages
CREATE POLICY "Members can send messages"
    ON messages FOR INSERT
    WITH CHECK (
        auth.uid() = user_id AND
        is_user_approved(auth.uid()) AND
        is_group_member(group_id, auth.uid())
    );

-- Users can delete their own messages
CREATE POLICY "Users can delete own messages"
    ON messages FOR DELETE
    USING (auth.uid() = user_id);

-- Admins can delete any message
CREATE POLICY "Admins can delete any message"
    ON messages FOR DELETE
    USING (is_admin_or_higher(auth.uid()));

-- =====================================================
-- ADVERTISEMENTS TABLE POLICIES
-- =====================================================

-- Approved users can view all advertisements
CREATE POLICY "Approved users can view advertisements"
    ON advertisements FOR SELECT
    USING (is_user_approved(auth.uid()));

-- Approved users can create advertisements
CREATE POLICY "Approved users can create advertisements"
    ON advertisements FOR INSERT
    WITH CHECK (
        auth.uid() = user_id AND
        is_user_approved(auth.uid())
    );

-- Users can update their own advertisements
CREATE POLICY "Users can update own advertisements"
    ON advertisements FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- Users can delete their own advertisements
CREATE POLICY "Users can delete own advertisements"
    ON advertisements FOR DELETE
    USING (auth.uid() = user_id);

-- Admins can delete any advertisement
CREATE POLICY "Admins can delete any advertisement"
    ON advertisements FOR DELETE
    USING (is_admin_or_higher(auth.uid()));

-- =====================================================
-- FORMS TABLE POLICIES
-- =====================================================

-- Approved users can view active forms
CREATE POLICY "Approved users can view active forms"
    ON forms FOR SELECT
    USING (
        is_user_approved(auth.uid()) AND
        is_active = TRUE
    );

-- Developers can view all forms
CREATE POLICY "Developers can view all forms"
    ON forms FOR SELECT
    USING (is_developer(auth.uid()));

-- Developers can create forms
CREATE POLICY "Developers can create forms"
    ON forms FOR INSERT
    WITH CHECK (
        is_developer(auth.uid()) AND
        auth.uid() = created_by
    );

-- Developers can update their forms
CREATE POLICY "Developers can update their forms"
    ON forms FOR UPDATE
    USING (
        is_developer(auth.uid()) AND
        auth.uid() = created_by
    )
    WITH CHECK (
        is_developer(auth.uid()) AND
        auth.uid() = created_by
    );

-- Developers can delete their forms
CREATE POLICY "Developers can delete their forms"
    ON forms FOR DELETE
    USING (
        is_developer(auth.uid()) AND
        auth.uid() = created_by
    );

-- =====================================================
-- FORM_FIELDS TABLE POLICIES
-- =====================================================

-- Users can view fields of active forms
CREATE POLICY "Users can view active form fields"
    ON form_fields FOR SELECT
    USING (
        is_user_approved(auth.uid()) AND
        EXISTS (
            SELECT 1 FROM forms
            WHERE id = form_id AND is_active = TRUE
        )
    );

-- Developers can view all form fields
CREATE POLICY "Developers can view all form fields"
    ON form_fields FOR SELECT
    USING (is_developer(auth.uid()));

-- Developers can create form fields
CREATE POLICY "Developers can create form fields"
    ON form_fields FOR INSERT
    WITH CHECK (
        is_developer(auth.uid()) AND
        EXISTS (
            SELECT 1 FROM forms
            WHERE id = form_id AND created_by = auth.uid()
        )
    );

-- Developers can update form fields
CREATE POLICY "Developers can update form fields"
    ON form_fields FOR UPDATE
    USING (
        is_developer(auth.uid()) AND
        EXISTS (
            SELECT 1 FROM forms
            WHERE id = form_id AND created_by = auth.uid()
        )
    )
    WITH CHECK (
        is_developer(auth.uid()) AND
        EXISTS (
            SELECT 1 FROM forms
            WHERE id = form_id AND created_by = auth.uid()
        )
    );

-- Developers can delete form fields
CREATE POLICY "Developers can delete form fields"
    ON form_fields FOR DELETE
    USING (
        is_developer(auth.uid()) AND
        EXISTS (
            SELECT 1 FROM forms
            WHERE id = form_id AND created_by = auth.uid()
        )
    );

-- =====================================================
-- FORM_RESPONSES TABLE POLICIES
-- =====================================================

-- Users can view their own form responses
CREATE POLICY "Users can view own form responses"
    ON form_responses FOR SELECT
    USING (auth.uid() = user_id);

-- Developers can view all form responses
CREATE POLICY "Developers can view all form responses"
    ON form_responses FOR SELECT
    USING (is_developer(auth.uid()));

-- Approved users can submit form responses (once per form)
CREATE POLICY "Users can submit form responses"
    ON form_responses FOR INSERT
    WITH CHECK (
        auth.uid() = user_id AND
        is_user_approved(auth.uid()) AND
        EXISTS (
            SELECT 1 FROM forms
            WHERE id = form_id AND is_active = TRUE
        ) AND
        NOT EXISTS (
            SELECT 1 FROM form_responses
            WHERE form_id = form_responses.form_id AND user_id = auth.uid()
        )
    );

-- Developers can delete form responses
CREATE POLICY "Developers can delete form responses"
    ON form_responses FOR DELETE
    USING (is_developer(auth.uid()));

-- =====================================================
-- FORM_RESPONSE_VALUES TABLE POLICIES
-- =====================================================

-- Users can view their own response values
CREATE POLICY "Users can view own response values"
    ON form_response_values FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM form_responses
            WHERE id = response_id AND user_id = auth.uid()
        )
    );

-- Developers can view all response values
CREATE POLICY "Developers can view all response values"
    ON form_response_values FOR SELECT
    USING (is_developer(auth.uid()));

-- Users can insert response values for their responses
CREATE POLICY "Users can insert response values"
    ON form_response_values FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM form_responses
            WHERE id = response_id AND user_id = auth.uid()
        )
    );

-- Developers can delete response values
CREATE POLICY "Developers can delete response values"
    ON form_response_values FOR DELETE
    USING (is_developer(auth.uid()));

-- =====================================================
-- STORAGE POLICIES
-- =====================================================

-- Note: Storage policies must be configured in Supabase Dashboard

-- profile-images bucket:
-- - SELECT: Authenticated users
-- - INSERT: Owner only
-- - UPDATE: Owner only
-- - DELETE: Owner only

-- chat-images bucket:
-- - SELECT: Group members
-- - INSERT: Group members
-- - DELETE: Message owner or admin

-- advertisements bucket:
-- - SELECT: Approved users
-- - INSERT: Approved users
-- - DELETE: Owner or admin

-- form-uploads bucket:
-- - SELECT: Form submitter or developer
-- - INSERT: Form submitter
-- - DELETE: Developer only

-- =====================================================
-- REALTIME CONFIGURATION
-- =====================================================

-- Enable realtime for messages
ALTER PUBLICATION supabase_realtime ADD TABLE messages;

-- Enable realtime for advertisements
ALTER PUBLICATION supabase_realtime ADD TABLE advertisements;

-- Enable realtime for approval_requests
ALTER PUBLICATION supabase_realtime ADD TABLE approval_requests;

-- Enable realtime for form_responses (for developer dashboard)
ALTER PUBLICATION supabase_realtime ADD TABLE form_responses;

-- =====================================================
-- NOTES
-- =====================================================

-- All policies enforce:
-- 1. User must be authenticated (auth.uid())
-- 2. Approved users for most operations
-- 3. Role hierarchy (Developer > Head Admin > Admin > User)
-- 4. Ownership for personal data
-- 5. Group membership for chat
-- 6. Family head relationship for family data
-- 7. One-time form submission
-- 8. Developer-only form builder access
