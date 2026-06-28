-- =========================================================================
-- ADD is_force_update COLUMN TO app_builds TABLE
-- Run this in your Supabase SQL Editor.
-- =========================================================================

ALTER TABLE public.app_builds
ADD COLUMN IF NOT EXISTS is_force_update BOOLEAN NOT NULL DEFAULT false;
