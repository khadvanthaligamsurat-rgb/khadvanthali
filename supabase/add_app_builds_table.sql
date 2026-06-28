-- =========================================================================
-- CREATE APP_BUILDS TABLE & POLICIES
-- Execute this script in your Supabase SQL Editor.
-- =========================================================================

CREATE TABLE IF NOT EXISTS public.app_builds (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    version_name TEXT NOT NULL,
    version_code INT NOT NULL,
    download_url TEXT NOT NULL,
    notes TEXT,
    is_force_update BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Add is_force_update to existing tables that were created before this column existed
ALTER TABLE public.app_builds
    ADD COLUMN IF NOT EXISTS is_force_update BOOLEAN NOT NULL DEFAULT false;

-- Enable RLS on app_builds
ALTER TABLE public.app_builds ENABLE ROW LEVEL SECURITY;

-- 1. Anyone (public or authenticated) can view/read published app builds
DROP POLICY IF EXISTS "Allow public read access to app_builds" ON public.app_builds;
CREATE POLICY "Allow public read access to app_builds" 
ON public.app_builds FOR SELECT USING (true);

-- 2. Only administrators (role: developer, head_admin, admin) can manage builds
DROP POLICY IF EXISTS "Allow admin write access to app_builds" ON public.app_builds;
CREATE POLICY "Allow admin write access to app_builds" 
ON public.app_builds FOR ALL USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id = auth.uid()
        AND (
            users.role = 'admin'::public.user_role 
            OR users.role = 'head_admin'::public.user_role 
            OR users.role = 'developer'::public.user_role
        )
    )
);


