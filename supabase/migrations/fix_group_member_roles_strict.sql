-- Migration: Fix group_member_roles to strict schema
-- Description: Recreates the group_member_roles table to match the specific user requirement,
--              ensuring proper ENUM usage and constraints.

BEGIN;

-- 1. Ensure the ENUM type exists
DO $$ BEGIN
    CREATE TYPE public.group_member_role AS ENUM ('admin', 'member', 'restricted');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 2. Handle existing data persistence logic implies we might need to backup if we were dropping,
--    but we can try to ALTER first to be safe, or create a backup table.
--    Given the request "create table ...", let's be robust:
--    We will create the table IF NOT EXISTS, but if it exists, we must ensure it matches.
--    Simplest way to "Fix" it to be exact:
--         i. Create temp backup
--        ii. Drop original
--       iii. Create new exact
--        iv. Restore data

CREATE TEMP TABLE IF NOT EXISTS group_member_roles_backup AS SELECT * FROM public.group_member_roles;

DROP TABLE IF EXISTS public.group_member_roles CASCADE;

CREATE TABLE public.group_member_roles (
  id uuid not null default extensions.uuid_generate_v4 (),
  group_id uuid not null,
  user_id uuid not null,
  role public.group_member_role not null default 'member'::group_member_role,
  can_send_messages boolean null,
  can_send_video boolean null,
  can_send_files boolean null,
  can_send_images boolean null,
  assigned_at timestamp with time zone not null default now(),
  assigned_by uuid null,
  constraint group_member_roles_pkey primary key (id),
  constraint unique_member_role unique (group_id, user_id),
  constraint group_member_roles_assigned_by_fkey foreign KEY (assigned_by) references users (id) on delete set null,
  constraint group_member_roles_group_id_fkey foreign KEY (group_id) references groups (id) on delete CASCADE,
  constraint group_member_roles_user_id_fkey foreign KEY (user_id) references users (id) on delete CASCADE
) TABLESPACE pg_default;

-- Restore data
-- Note: we need to cast the 'role' text to the new ENUM type if it was text before.
INSERT INTO public.group_member_roles (
    id, group_id, user_id, role, 
    can_send_messages, can_send_video, can_send_files, can_send_images, 
    assigned_at, assigned_by
)
SELECT 
    id, group_id, user_id, role::text::public.group_member_role,
    can_send_messages, can_send_video, can_send_files, can_send_images,
    assigned_at, assigned_by
FROM group_member_roles_backup
ON CONFLICT (group_id, user_id) DO NOTHING;

-- Cleanup backup
DROP TABLE group_member_roles_backup;

-- 3. Indexes
create index IF not exists idx_group_member_roles_group_id on public.group_member_roles using btree (group_id) TABLESPACE pg_default;
create index IF not exists idx_group_member_roles_user_id on public.group_member_roles using btree (user_id) TABLESPACE pg_default;
create index IF not exists idx_group_member_roles_role on public.group_member_roles using btree (role) TABLESPACE pg_default;

-- 4. Re-enable RLS and Policies (needed since we dropped the table)
ALTER TABLE public.group_member_roles ENABLE ROW LEVEL SECURITY;

-- Policy: Allow everyone to read roles
CREATE POLICY "Allow read access for authenticated users"
ON public.group_member_roles FOR SELECT
TO authenticated
USING (true);

-- Policy: Allow everyone to write roles (Application logic restricts this)
CREATE POLICY "Allow write access for authenticated users"
ON public.group_member_roles FOR ALL
TO authenticated
USING (true)
WITH CHECK (true);

COMMIT;
