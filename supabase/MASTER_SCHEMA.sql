-- =========================================================================
-- GAM — FAMILY & COMMUNITY MANAGEMENT PLATFORM
-- MASTER SCHEMA  (consolidated, idempotent, production-ready)
-- Run once on a fresh Supabase project.
-- WARNING: The cleanup block at the top drops all existing tables/types.
-- =========================================================================

-- =========================================================================
-- 0. CLEANUP (idempotent reset — drops everything and rebuilds fresh)
-- WARNING: This destroys all existing data. Run on dev/fresh projects only.
-- =========================================================================

-- Drop triggers on auth.users FIRST (before any table drops)
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Drop functions that have triggers (so DROP TABLE CASCADE is clean)
DROP FUNCTION IF EXISTS public.handle_new_user()                   CASCADE;
DROP FUNCTION IF EXISTS public.sync_family_head_details()          CASCADE;
DROP FUNCTION IF EXISTS public.create_default_group_permissions()  CASCADE;
DROP FUNCTION IF EXISTS public.assign_creator_as_admin()           CASCADE;
DROP FUNCTION IF EXISTS public.create_approval_request()           CASCADE;
DROP FUNCTION IF EXISTS public.sync_approval_request_status()      CASCADE;
DROP FUNCTION IF EXISTS public.update_updated_at_column()          CASCADE;
DROP FUNCTION IF EXISTS public.can_user_send_content(UUID, UUID, TEXT) CASCADE;
DROP FUNCTION IF EXISTS public.send_group_message_rpc(UUID, UUID, TEXT, TEXT, TEXT, TEXT, UUID, BOOLEAN, JSONB) CASCADE;
DROP FUNCTION IF EXISTS public.send_system_message_rpc(UUID, TEXT) CASCADE;
DROP FUNCTION IF EXISTS public.create_advertisement_rpc(UUID, JSONB, TEXT) CASCADE;
DROP FUNCTION IF EXISTS public.get_advertisements_with_metadata(INTEGER, TIMESTAMPTZ, UUID) CASCADE;

-- Drop all custom tables (CASCADE removes their triggers/indexes/constraints too)
DROP TABLE IF EXISTS public.celebrations            CASCADE;
DROP TABLE IF EXISTS public.results                 CASCADE;
DROP TABLE IF EXISTS public.village_requests        CASCADE;
DROP TABLE IF EXISTS public.surname_requests        CASCADE;
DROP TABLE IF EXISTS public.villages                CASCADE;
DROP TABLE IF EXISTS public.surnames                CASCADE;
DROP TABLE IF EXISTS public.form_response_values    CASCADE;
DROP TABLE IF EXISTS public.form_responses          CASCADE;
DROP TABLE IF EXISTS public.form_fields             CASCADE;
DROP TABLE IF EXISTS public.forms                   CASCADE;
DROP TABLE IF EXISTS public.advertisement_likes     CASCADE;
DROP TABLE IF EXISTS public.advertisement_comments  CASCADE;
DROP TABLE IF EXISTS public.advertisements          CASCADE;
DROP TABLE IF EXISTS public.message_read_receipts   CASCADE;
DROP TABLE IF EXISTS public.message_reactions       CASCADE;
DROP TABLE IF EXISTS public.messages                CASCADE;
DROP TABLE IF EXISTS public.group_permissions       CASCADE;
DROP TABLE IF EXISTS public.group_members           CASCADE;
DROP TABLE IF EXISTS public.groups                  CASCADE;
DROP TABLE IF EXISTS public.approval_requests       CASCADE;
DROP TABLE IF EXISTS public.family_members          CASCADE;
DROP TABLE IF EXISTS public.families                CASCADE;
DROP TABLE IF EXISTS public.users                   CASCADE;

-- Drop custom enum types (after tables so no dependency conflict)
DROP TYPE IF EXISTS public.user_role             CASCADE;
DROP TYPE IF EXISTS public.approval_status       CASCADE;
DROP TYPE IF EXISTS public.marital_status        CASCADE;
DROP TYPE IF EXISTS public.blood_group           CASCADE;
DROP TYPE IF EXISTS public.education_level       CASCADE;
DROP TYPE IF EXISTS public.field_type            CASCADE;
DROP TYPE IF EXISTS public.file_type             CASCADE;
DROP TYPE IF EXISTS public.group_visibility      CASCADE;
DROP TYPE IF EXISTS public.group_permission_type CASCADE;
DROP TYPE IF EXISTS public.group_member_role     CASCADE;

-- Drop storage policy (wrapped to survive if storage isn't set up yet)
DO $$
BEGIN
    EXECUTE 'DROP POLICY IF EXISTS "Allow All" ON storage.objects';
EXCEPTION WHEN others THEN NULL;
END $$;

-- =========================================================================
-- 1. EXTENSIONS
-- =========================================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =========================================================================
-- 2. ENUMS
-- =========================================================================

CREATE TYPE public.user_role             AS ENUM ('developer', 'head_admin', 'admin', 'user');
CREATE TYPE public.approval_status       AS ENUM ('pending', 'approved', 'rejected');
CREATE TYPE public.marital_status        AS ENUM ('unmarried', 'married');
CREATE TYPE public.blood_group           AS ENUM ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-');
CREATE TYPE public.education_level       AS ENUM ('no_study', 'school', 'college', 'degree');
CREATE TYPE public.field_type            AS ENUM ('text', 'dropdown', 'boolean', 'file');
CREATE TYPE public.file_type             AS ENUM ('pdf', 'image', 'any');
CREATE TYPE public.group_visibility      AS ENUM ('public', 'limited');
CREATE TYPE public.group_permission_type AS ENUM ('messages', 'video', 'files', 'media');
CREATE TYPE public.group_member_role     AS ENUM ('admin', 'member', 'restricted');

-- =========================================================================
-- 3. CORE TABLES
-- =========================================================================

-- ── 3.1 Users ─────────────────────────────────────────────────────────────
CREATE TABLE public.users (
    id                UUID        PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email             TEXT        UNIQUE NOT NULL,
    role              user_role   NOT NULL DEFAULT 'user',
    status            approval_status NOT NULL DEFAULT 'pending',
    full_name         TEXT,
    profile_image_url TEXT,
    is_family_head    BOOLEAN     DEFAULT NULL,
    family_head_id    UUID        REFERENCES public.users(id) ON DELETE SET NULL,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_login_at     TIMESTAMPTZ
);

-- ── 3.2 Surnames (lookup table, seeded) ───────────────────────────────────
CREATE TABLE public.surnames (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    name_en    TEXT        NOT NULL,
    name_gu    TEXT,
    is_active  BOOLEAN     NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO public.surnames (name_en, name_gu) VALUES
    ('Patel','પટેલ'), ('Shah','શાહ'), ('Desai','દેસાઈ'), ('Mehta','મહેતા'),
    ('Joshi','જોષી'), ('Modi','મોદી'), ('Trivedi','ત્રિવેદી'), ('Pandya','પંડ્યા'),
    ('Bhatt','ભટ્ટ'), ('Parikh','પારેખ'), ('Chaudhary','ચૌધરી'), ('Solanki','સોલંકી'),
    ('Rana','રાણા'), ('Thakar','ઠાકર'), ('Kapadia','કાપડિયા'), ('Vyas','વ્યાસ'),
    ('Rathod','રાઠોડ'), ('Chauhan','ચૌહાણ'), ('Suthar','સુથાર'), ('Vasava','વસાવા');

-- ── 3.3 Villages (lookup table, seeded) ───────────────────────────────────
CREATE TABLE public.villages (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    name_en    TEXT        NOT NULL,
    name_gu    TEXT,
    district   TEXT,
    state      TEXT        NOT NULL DEFAULT 'Gujarat',
    is_active  BOOLEAN     NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO public.villages (name_en, name_gu, district) VALUES
    ('Ahmedabad','અમદાવાદ','Ahmedabad'), ('Surat','સુરત','Surat'),
    ('Vadodara','વડોદરા','Vadodara'),    ('Rajkot','રાજકોટ','Rajkot'),
    ('Bhavnagar','ભાવનગર','Bhavnagar'), ('Jamnagar','જામનગર','Jamnagar'),
    ('Junagadh','જૂનાગઢ','Junagadh'),   ('Gandhinagar','ગાંધીનગર','Gandhinagar'),
    ('Anand','આણંદ','Anand'),            ('Mehsana','મહેસાણા','Mehsana');

-- ── 3.4 Families (one per approved user who is family head) ───────────────
CREATE TABLE public.families (
    id              UUID          PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID          UNIQUE NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,

    -- Name fields
    full_name       TEXT          NOT NULL,
    first_name      TEXT,
    father_name     TEXT,
    surname_id      UUID          REFERENCES public.surnames(id) ON DELETE SET NULL,
    surname_text    TEXT,         -- cached display (en)
    family_position TEXT,         -- e.g. "Head", "Son"

    -- Contact
    mobile_number   TEXT          NOT NULL,
    date_of_birth   DATE          NOT NULL,
    gender          TEXT          NOT NULL,
    blood_group     blood_group,
    marital_status  marital_status NOT NULL,

    -- Address (address + native_village are legacy columns, nullable; new form uses address_line1 + village_text)
    address         TEXT,
    address_line1   TEXT,
    city            TEXT          NOT NULL,
    state           TEXT          NOT NULL,
    pincode         TEXT          NOT NULL,
    country         TEXT          NOT NULL DEFAULT 'India',
    native_village  TEXT,
    village_id      UUID          REFERENCES public.villages(id) ON DELETE SET NULL,
    village_text    TEXT,         -- cached display (en)

    -- Media
    profile_image_url TEXT,

    created_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),

    CONSTRAINT families_gender_valid CHECK (gender IN ('Male', 'Female', 'Other'))
);

-- ── 3.5 Family Members (dependants registered by family head) ─────────────
CREATE TABLE public.family_members (
    id              UUID          PRIMARY KEY DEFAULT uuid_generate_v4(),
    family_head_id  UUID          NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    user_id         UUID          UNIQUE REFERENCES public.users(id) ON DELETE SET NULL,

    -- Identity
    email           TEXT          UNIQUE NOT NULL,
    first_name      TEXT          NOT NULL,
    father_name     TEXT,
    surname         TEXT          NOT NULL,
    surname_id      UUID          REFERENCES public.surnames(id) ON DELETE SET NULL,
    surname_text    TEXT,
    relationship    TEXT          NOT NULL,
    family_position TEXT,
    couple_id       UUID,         -- links two spouses together

    -- Demographics
    gender          TEXT          NOT NULL,
    marital_status  marital_status NOT NULL,
    date_of_birth   DATE,
    mobile_number   TEXT,
    blood_group     blood_group,

    -- Address
    address_line1   TEXT,
    city            TEXT,
    state           TEXT,
    country         TEXT          NOT NULL DEFAULT 'India',
    postal_code     TEXT,
    village_id      UUID          REFERENCES public.villages(id) ON DELETE SET NULL,
    village_text    TEXT,

    -- Media
    profile_image_url TEXT,

    created_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),

    CONSTRAINT family_member_gender_valid CHECK (gender IN ('Male', 'Female', 'Other'))
);

-- ── 3.6 Surname & Village Requests ────────────────────────────────────────
CREATE TABLE public.surname_requests (
    id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    requested_by_user_id TEXT,
    request_type         TEXT NOT NULL CHECK (request_type IN ('add_new', 'change_existing')),
    existing_surname_id  UUID REFERENCES public.surnames(id) ON DELETE SET NULL,
    proposed_name_en     TEXT NOT NULL,
    proposed_name_gu     TEXT,
    status               TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    admin_note           TEXT,
    reviewed_by          TEXT,
    reviewed_at          TIMESTAMPTZ,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.village_requests (
    id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    requested_by_user_id TEXT,
    proposed_name_en     TEXT NOT NULL,
    proposed_name_gu     TEXT,
    district             TEXT,
    status               TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    admin_note           TEXT,
    reviewed_by          TEXT,
    reviewed_at          TIMESTAMPTZ,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── 3.7 Approval Requests ─────────────────────────────────────────────────
CREATE TABLE public.approval_requests (
    id          UUID          PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id     UUID          UNIQUE NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    status      approval_status NOT NULL DEFAULT 'pending',
    reviewer_id UUID          REFERENCES public.users(id) ON DELETE SET NULL,
    review_notes TEXT,
    created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    reviewed_at TIMESTAMPTZ
);

-- ── 3.8 Groups ────────────────────────────────────────────────────────────
CREATE TABLE public.groups (
    id          UUID            PRIMARY KEY DEFAULT uuid_generate_v4(),
    name        TEXT            NOT NULL,
    description TEXT,
    image_url   TEXT,
    is_default  BOOLEAN         NOT NULL DEFAULT FALSE,
    is_private  BOOLEAN         NOT NULL DEFAULT FALSE,
    visibility  group_visibility NOT NULL DEFAULT 'public',
    created_by  UUID            NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

-- Only one group may be marked default
CREATE UNIQUE INDEX only_one_default ON public.groups (is_default) WHERE is_default = TRUE;

-- ── 3.9 Group Members ─────────────────────────────────────────────────────
CREATE TABLE public.group_members (
    id          UUID             PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id    UUID             NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    user_id     UUID             NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    role        group_member_role NOT NULL DEFAULT 'member',
    joined_at   TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
    assigned_by UUID             REFERENCES public.users(id) ON DELETE SET NULL,
    CONSTRAINT unique_group_membership UNIQUE (group_id, user_id)
);

-- ── 3.10 Group Permissions ────────────────────────────────────────────────
CREATE TABLE public.group_permissions (
    id              UUID                PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id        UUID                NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    permission_type group_permission_type NOT NULL,
    is_enabled      BOOLEAN             NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
    CONSTRAINT unique_group_permission UNIQUE (group_id, permission_type)
);

-- ── 3.11 Messages ─────────────────────────────────────────────────────────
-- user_id is NULL for system-generated messages
CREATE TABLE public.messages (
    id                  UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id            UUID        NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    user_id             UUID        REFERENCES public.users(id) ON DELETE CASCADE, -- nullable for system msgs
    content             TEXT,
    image_url           TEXT,
    file_url            TEXT,
    type                TEXT        NOT NULL DEFAULT 'text'
                        CHECK (type IN ('text', 'image', 'video', 'audio', 'file', 'system')),
    reply_to_message_id UUID        REFERENCES public.messages(id) ON DELETE SET NULL,
    is_forwarded        BOOLEAN     NOT NULL DEFAULT FALSE,
    metadata            JSONB       NOT NULL DEFAULT '{}'::jsonb,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.message_reactions (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    message_id UUID        NOT NULL REFERENCES public.messages(id) ON DELETE CASCADE,
    user_id    UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    reaction   TEXT        NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (message_id, user_id, reaction)
);

CREATE TABLE public.message_read_receipts (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    message_id UUID        NOT NULL REFERENCES public.messages(id) ON DELETE CASCADE,
    user_id    UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    read_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (message_id, user_id)
);

-- ── 3.12 Advertisements ───────────────────────────────────────────────────
CREATE TABLE public.advertisements (
    id          UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id     UUID        NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    media_items JSONB       NOT NULL DEFAULT '[]'::jsonb,
    caption     TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.advertisement_comments (
    id               UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    advertisement_id UUID        NOT NULL REFERENCES public.advertisements(id) ON DELETE CASCADE,
    user_id          UUID        NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    parent_id        UUID        REFERENCES public.advertisement_comments(id) ON DELETE CASCADE,
    content          TEXT        NOT NULL,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.advertisement_likes (
    advertisement_id UUID        NOT NULL REFERENCES public.advertisements(id) ON DELETE CASCADE,
    user_id          UUID        NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (advertisement_id, user_id)
);

-- ── 3.13 Forms (custom community forms) ──────────────────────────────────
CREATE TABLE public.forms (
    id          UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    title       TEXT        NOT NULL,
    description TEXT,
    created_by  UUID        NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    is_active   BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.form_fields (
    id                 UUID       PRIMARY KEY DEFAULT uuid_generate_v4(),
    form_id            UUID       NOT NULL REFERENCES public.forms(id) ON DELETE CASCADE,
    field_label        TEXT       NOT NULL,
    field_type         field_type NOT NULL,
    is_required        BOOLEAN    NOT NULL DEFAULT FALSE,
    dropdown_options   TEXT[],
    allowed_file_type  file_type,
    field_order        INTEGER    NOT NULL,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT dropdown_options_required CHECK (
        (field_type = 'dropdown' AND dropdown_options IS NOT NULL AND array_length(dropdown_options, 1) > 0)
        OR field_type != 'dropdown'
    ),
    CONSTRAINT file_type_required CHECK (
        (field_type = 'file' AND allowed_file_type IS NOT NULL) OR field_type != 'file'
    )
);

CREATE TABLE public.form_responses (
    id           UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    form_id      UUID        NOT NULL REFERENCES public.forms(id) ON DELETE CASCADE,
    user_id      UUID        NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT unique_form_submission UNIQUE (form_id, user_id)
);

CREATE TABLE public.form_response_values (
    id            UUID    PRIMARY KEY DEFAULT uuid_generate_v4(),
    response_id   UUID    NOT NULL REFERENCES public.form_responses(id) ON DELETE CASCADE,
    field_id      UUID    NOT NULL REFERENCES public.form_fields(id) ON DELETE CASCADE,
    text_value    TEXT,
    boolean_value BOOLEAN,
    file_url      TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT unique_field_response UNIQUE (response_id, field_id)
);

-- ── 3.14 Results (academic results with AI extraction) ────────────────────
CREATE TABLE public.results (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    student_name    TEXT        NOT NULL,
    student_user_id UUID        REFERENCES public.users(id) ON DELETE SET NULL,
    standard        TEXT        NOT NULL,
    year            INTEGER     NOT NULL,
    school_name     TEXT,
    subjects        JSONB       NOT NULL DEFAULT '[]'::jsonb,
    percentage      DECIMAL(5,2),
    grade           TEXT,
    rank            INTEGER,
    image_url       TEXT,
    extracted_data  JSONB,
    is_public       BOOLEAN     NOT NULL DEFAULT true,
    is_verified     BOOLEAN     NOT NULL DEFAULT false,
    uploaded_by_id  UUID        NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── 3.15 Celebrations (admin-managed home banners) ────────────────────────
CREATE TABLE public.celebrations (
    id             UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    title          TEXT        NOT NULL,
    description    TEXT,
    image_urls     JSONB       NOT NULL DEFAULT '[]'::jsonb,
    is_active      BOOLEAN     NOT NULL DEFAULT true,
    uploaded_by_id UUID        NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =========================================================================
-- 4. INDEXES
-- =========================================================================

CREATE INDEX idx_users_email                  ON public.users(email);
CREATE INDEX idx_users_status                 ON public.users(status);
CREATE INDEX idx_families_user_id             ON public.families(user_id);
CREATE INDEX idx_families_village_id          ON public.families(village_id);
CREATE INDEX idx_families_surname_id          ON public.families(surname_id);
CREATE INDEX idx_fm_email                     ON public.family_members(email);
CREATE INDEX idx_fm_family_head_id            ON public.family_members(family_head_id);
CREATE INDEX idx_fm_couple_id                 ON public.family_members(couple_id);
CREATE INDEX idx_fm_village_id                ON public.family_members(village_id);
CREATE INDEX idx_fm_surname_id                ON public.family_members(surname_id);
CREATE INDEX idx_fm_blood_group               ON public.family_members(blood_group);
CREATE INDEX idx_fm_family_position           ON public.family_members(family_position);
CREATE INDEX idx_fm_first_name                ON public.family_members(first_name);
CREATE INDEX idx_surnames_active              ON public.surnames(is_active);
CREATE INDEX idx_villages_active              ON public.villages(is_active);
CREATE INDEX idx_surname_req_status           ON public.surname_requests(status);
CREATE INDEX idx_village_req_status           ON public.village_requests(status);
CREATE INDEX idx_approval_requests_user_id    ON public.approval_requests(user_id);
CREATE INDEX idx_groups_is_default            ON public.groups(is_default);
CREATE INDEX idx_messages_group_id            ON public.messages(group_id);
CREATE INDEX idx_messages_created_at          ON public.messages(created_at DESC);
CREATE INDEX idx_advertisements_created_at    ON public.advertisements(created_at DESC);
CREATE INDEX idx_adv_comments_ad_id           ON public.advertisement_comments(advertisement_id);
CREATE INDEX idx_adv_comments_parent_id       ON public.advertisement_comments(parent_id);
CREATE INDEX idx_adv_likes_ad_id              ON public.advertisement_likes(advertisement_id);
CREATE INDEX results_year_idx                 ON public.results(year);
CREATE INDEX results_standard_idx             ON public.results(standard);
CREATE INDEX results_percentage_idx           ON public.results(percentage DESC NULLS LAST);
CREATE INDEX results_uploader_idx             ON public.results(uploaded_by_id);
CREATE INDEX results_public_idx               ON public.results(is_public) WHERE is_public = true;
CREATE INDEX celebrations_active_idx          ON public.celebrations(is_active, created_at DESC) WHERE is_active = true;

-- =========================================================================
-- 5. FUNCTIONS & TRIGGERS
-- =========================================================================

-- ── 5.1 Generic updated_at stamp ─────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER users_updated_at
    BEFORE UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER families_updated_at
    BEFORE UPDATE ON public.families
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER family_members_updated_at
    BEFORE UPDATE ON public.family_members
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER groups_updated_at
    BEFORE UPDATE ON public.groups
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER group_permissions_updated_at
    BEFORE UPDATE ON public.group_permissions
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER advertisements_updated_at
    BEFORE UPDATE ON public.advertisements
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER advertisement_comments_updated_at
    BEFORE UPDATE ON public.advertisement_comments
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER results_updated_at
    BEFORE UPDATE ON public.results
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER celebrations_updated_at
    BEFORE UPDATE ON public.celebrations
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- ── 5.2 Auth → Users sync (runs on every new Google/email sign-in) ────────
-- If the email already exists in family_members the user is auto-approved
-- as a family member; otherwise they start as pending for admin approval.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
    v_member RECORD;
    v_email  TEXT;
BEGIN
    v_email := LOWER(COALESCE(NEW.email, ''));
    IF v_email = '' THEN RETURN NEW; END IF;

    SELECT * INTO v_member FROM public.family_members WHERE LOWER(email) = v_email;

    IF FOUND THEN
        -- Pre-registered family member: approve immediately
        INSERT INTO public.users (id, email, role, status, family_head_id, full_name, profile_image_url)
        VALUES (NEW.id, v_email, 'user', 'approved',
                v_member.family_head_id,
                v_member.first_name || ' ' || v_member.surname,
                v_member.profile_image_url)
        ON CONFLICT (id) DO NOTHING;

        UPDATE public.family_members SET user_id = NEW.id WHERE LOWER(email) = v_email;
    ELSE
        -- New user: needs admin approval
        INSERT INTO public.users (id, email, role, status)
        VALUES (NEW.id, v_email, 'user', 'pending')
        ON CONFLICT (id) DO NOTHING;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ── 5.3 Sync family head profile → users row ─────────────────────────────
CREATE OR REPLACE FUNCTION public.sync_family_head_details()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE public.users
    SET full_name         = NEW.full_name,
        profile_image_url = NEW.profile_image_url,
        updated_at        = NOW()
    WHERE id = NEW.user_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER sync_family_head_details_trigger
    AFTER INSERT OR UPDATE ON public.families
    FOR EACH ROW EXECUTE FUNCTION public.sync_family_head_details();

-- ── 5.4 Default group permissions when a group is created ─────────────────
CREATE OR REPLACE FUNCTION public.create_default_group_permissions()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.group_permissions (group_id, permission_type, is_enabled) VALUES
        (NEW.id, 'messages', TRUE),
        (NEW.id, 'video',    TRUE),
        (NEW.id, 'files',    TRUE),
        (NEW.id, 'media',    TRUE);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER create_group_permissions_on_group_creation
    AFTER INSERT ON public.groups
    FOR EACH ROW EXECUTE FUNCTION public.create_default_group_permissions();

-- ── 5.5 Group creator becomes admin automatically ─────────────────────────
CREATE OR REPLACE FUNCTION public.assign_creator_as_admin()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.group_members (group_id, user_id, role, assigned_by)
    VALUES (NEW.id, NEW.created_by, 'admin', NEW.created_by)
    ON CONFLICT (group_id, user_id) DO UPDATE SET role = 'admin';
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER assign_admin_on_group_creation
    AFTER INSERT ON public.groups
    FOR EACH ROW EXECUTE FUNCTION public.assign_creator_as_admin();

-- ── 5.6 Approval request created when user status = pending ───────────────
CREATE OR REPLACE FUNCTION public.create_approval_request()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'pending' THEN
        INSERT INTO public.approval_requests (user_id, status)
        VALUES (NEW.id, 'pending')
        ON CONFLICT (user_id) DO NOTHING;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER create_approval_on_user_creation
    AFTER INSERT ON public.users
    FOR EACH ROW EXECUTE FUNCTION public.create_approval_request();

-- ── 5.7 Sync approval_requests when users.status changes ──────────────────
CREATE OR REPLACE FUNCTION public.sync_approval_request_status()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status != OLD.status THEN
        UPDATE public.approval_requests
        SET status      = NEW.status,
            reviewed_at = NOW()
        WHERE user_id = NEW.id AND status = 'pending';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_user_status_change
    AFTER UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION public.sync_approval_request_status();

-- =========================================================================
-- 6. RPCs
-- =========================================================================

-- ── 6.1 Permission check (used internally by send_group_message_rpc) ──────
CREATE OR REPLACE FUNCTION public.can_user_send_content(
    p_user_id    UUID,
    p_group_id   UUID,
    p_content_type TEXT
)
RETURNS BOOLEAN AS $$
DECLARE
    v_perm_type   group_permission_type;
    v_member_role group_member_role;
    v_global_role user_role;
    v_enabled     BOOLEAN;
BEGIN
    BEGIN
        v_perm_type := p_content_type::group_permission_type;
    EXCEPTION WHEN OTHERS THEN
        RETURN FALSE;
    END;

    -- Global admins always allowed
    SELECT role INTO v_global_role FROM public.users WHERE id = p_user_id;
    IF v_global_role IN ('developer', 'head_admin', 'admin') THEN RETURN TRUE; END IF;

    -- Group-level role check
    SELECT role INTO v_member_role
    FROM public.group_members
    WHERE group_id = p_group_id AND user_id = p_user_id;

    IF v_member_role = 'admin'      THEN RETURN TRUE;  END IF;
    IF v_member_role = 'restricted' THEN RETURN FALSE; END IF;

    -- Fall through to group-wide permission toggle
    SELECT is_enabled INTO v_enabled
    FROM public.group_permissions
    WHERE group_id = p_group_id AND permission_type = v_perm_type;

    RETURN COALESCE(v_enabled, TRUE); -- default allow if row missing
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ── 6.2 Send message (with server-side permission enforcement) ─────────────
CREATE OR REPLACE FUNCTION public.send_group_message_rpc(
    p_group_id           UUID,
    p_user_id            UUID,
    p_content            TEXT    DEFAULT NULL,
    p_image_url          TEXT    DEFAULT NULL,
    p_file_url           TEXT    DEFAULT NULL,
    p_type               TEXT    DEFAULT 'text',
    p_reply_to_message_id UUID   DEFAULT NULL,
    p_is_forwarded       BOOLEAN DEFAULT FALSE,
    p_metadata           JSONB   DEFAULT '{}'::jsonb
)
RETURNS JSONB AS $$
DECLARE
    v_message_id   UUID;
    v_result       JSONB;
    v_content_type TEXT;
    v_allowed      BOOLEAN;
BEGIN
    IF p_type != 'system' THEN
        v_content_type := CASE p_type
            WHEN 'text'  THEN 'messages'
            WHEN 'image' THEN 'media'
            WHEN 'video' THEN 'video'
            WHEN 'audio' THEN 'files'
            WHEN 'file'  THEN 'files'
            ELSE 'messages'
        END;

        v_allowed := public.can_user_send_content(p_user_id, p_group_id, v_content_type);
        IF NOT v_allowed THEN
            RAISE EXCEPTION 'permission_denied: user does not have permission to send %', p_type;
        END IF;
    END IF;

    INSERT INTO public.messages (
        group_id, user_id, content, image_url, file_url,
        type, reply_to_message_id, is_forwarded, metadata
    ) VALUES (
        p_group_id, p_user_id, p_content, p_image_url, p_file_url,
        p_type, p_reply_to_message_id, p_is_forwarded, p_metadata
    )
    RETURNING id INTO v_message_id;

    SELECT jsonb_build_object(
        'id',                  m.id,
        'group_id',            m.group_id,
        'user_id',             m.user_id,
        'content',             m.content,
        'image_url',           m.image_url,
        'file_url',            m.file_url,
        'type',                m.type,
        'reply_to_message_id', m.reply_to_message_id,
        'is_forwarded',        m.is_forwarded,
        'metadata',            m.metadata,
        'created_at',          m.created_at,
        'sender', jsonb_build_object(
            'id',               u.id,
            'email',            u.email,
            'full_name',        u.full_name,
            'profile_image_url', u.profile_image_url
        )
    ) INTO v_result
    FROM public.messages m
    LEFT JOIN public.users u ON m.user_id = u.id
    WHERE m.id = v_message_id;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ── 6.3 Send system message (no sender, no permission gate) ───────────────
CREATE OR REPLACE FUNCTION public.send_system_message_rpc(
    p_group_id UUID,
    p_content  TEXT
)
RETURNS void AS $$
BEGIN
    INSERT INTO public.messages (group_id, user_id, content, type)
    VALUES (p_group_id, NULL, p_content, 'system');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ── 6.4 Create advertisement ──────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.create_advertisement_rpc(
    p_user_id     UUID,
    p_media_items JSONB,
    p_caption     TEXT DEFAULT NULL
)
RETURNS JSONB AS $$
DECLARE
    v_ad_id  UUID;
    v_result JSONB;
BEGIN
    INSERT INTO public.advertisements (user_id, media_items, caption)
    VALUES (p_user_id, p_media_items, p_caption)
    RETURNING id INTO v_ad_id;

    SELECT jsonb_build_object(
        'id',          a.id,
        'user_id',     a.user_id,
        'media_items', a.media_items,
        'caption',     a.caption,
        'created_at',  a.created_at,
        'updated_at',  a.updated_at,
        'poster', jsonb_build_object(
            'id',                u.id,
            'email',             u.email,
            'full_name',         u.full_name,
            'profile_image_url', u.profile_image_url
        )
    ) INTO v_result
    FROM public.advertisements a
    JOIN public.users u ON a.user_id = u.id
    WHERE a.id = v_ad_id;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ── 6.5 Get advertisements with like/comment metadata ─────────────────────
CREATE OR REPLACE FUNCTION public.get_advertisements_with_metadata(
    p_limit           INTEGER,
    p_before          TIMESTAMPTZ DEFAULT NULL,
    p_current_user_id UUID        DEFAULT NULL
)
RETURNS TABLE (
    id                   UUID,
    user_id              UUID,
    media_items          JSONB,
    caption              TEXT,
    created_at           TIMESTAMPTZ,
    updated_at           TIMESTAMPTZ,
    comment_count        BIGINT,
    like_count           BIGINT,
    is_liked             BOOLEAN,
    poster_name          TEXT,
    poster_email         TEXT,
    poster_profile_image TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        a.id, a.user_id, a.media_items, a.caption,
        a.created_at, a.updated_at,
        (SELECT COUNT(*) FROM public.advertisement_comments c WHERE c.advertisement_id = a.id),
        (SELECT COUNT(*) FROM public.advertisement_likes   l WHERE l.advertisement_id = a.id),
        CASE
            WHEN p_current_user_id IS NULL THEN false
            ELSE EXISTS (
                SELECT 1 FROM public.advertisement_likes l
                WHERE l.advertisement_id = a.id AND l.user_id = p_current_user_id
            )
        END,
        u.full_name, u.email, u.profile_image_url
    FROM public.advertisements a
    JOIN public.users u ON a.user_id = u.id
    WHERE (p_before IS NULL OR a.created_at < p_before)
    ORDER BY a.created_at DESC
    LIMIT p_limit;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =========================================================================
-- 7. DISABLE RLS (project convention: anon key with full access)
-- =========================================================================

ALTER TABLE public.users                   DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.families                DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.family_members          DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.surnames                DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.villages                DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.surname_requests        DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.village_requests        DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.approval_requests       DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.groups                  DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_members           DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_permissions       DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages                DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_reactions       DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_read_receipts   DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.advertisements          DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.advertisement_comments  DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.advertisement_likes     DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.forms                   DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.form_fields             DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.form_responses          DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.form_response_values    DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.results                 DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.celebrations            DISABLE ROW LEVEL SECURITY;

-- =========================================================================
-- 8. GRANTS
-- =========================================================================

GRANT ALL ON ALL TABLES    IN SCHEMA public TO postgres, service_role, authenticated, anon;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO postgres, service_role, authenticated, anon;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO postgres, service_role, authenticated, anon;

-- =========================================================================
-- 9. STORAGE BUCKETS
-- =========================================================================

INSERT INTO storage.buckets (id, name, public) VALUES
    ('profile-images',  'profile-images',  true),
    ('chat-images',     'chat-images',      true),
    ('chat-files',      'chat-files',       true),
    ('advertisements',  'advertisements',   true),
    ('celebrations',    'celebrations',     true),
    ('results',         'results',          true),
    ('form-uploads',    'form-uploads',     false)
ON CONFLICT (id) DO UPDATE SET public = EXCLUDED.public;

DO $$
BEGIN
    EXECUTE 'ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY';
EXCEPTION WHEN others THEN NULL;
END $$;

DO $$
BEGIN
    EXECUTE 'DROP POLICY IF EXISTS "Allow All" ON storage.objects';
    EXECUTE 'CREATE POLICY "Allow All" ON storage.objects FOR ALL USING (true) WITH CHECK (true)';
EXCEPTION WHEN others THEN NULL;
END $$;

-- =========================================================================
-- 10. REALTIME
-- =========================================================================

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND tablename = 'messages'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.messages;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND tablename = 'message_reactions'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.message_reactions;
    END IF;
END $$;

ALTER TABLE public.messages         REPLICA IDENTITY FULL;
ALTER TABLE public.message_reactions REPLICA IDENTITY FULL;

-- =========================================================================
-- DONE
-- 23 tables · 15 triggers · 12 functions · 5 RPCs · 7 storage buckets
-- Run MASTER_SCHEMA.sql ONLY — it is the single source of truth.
-- =========================================================================
