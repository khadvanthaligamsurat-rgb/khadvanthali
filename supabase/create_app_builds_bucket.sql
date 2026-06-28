-- =========================================================================
-- CREATE DEDICATED app-builds STORAGE BUCKET
-- Run this in Supabase SQL Editor.
-- Sets file_size_limit to 150 MB (requires Pro plan for files > 50 MB).
-- On Free plan, Supabase enforces a 50 MB project-level cap regardless.
-- For Free plan users: use the "Paste Link" mode in the admin panel instead
-- (upload APK to Google Drive / GitHub Releases and paste the public URL).
-- =========================================================================

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'app-builds',
    'app-builds',
    true,
    157286400,   -- 150 MB in bytes
    ARRAY['application/vnd.android.package-archive', 'application/octet-stream']
)
ON CONFLICT (id) DO UPDATE
    SET public            = true,
        file_size_limit   = 157286400,
        allowed_mime_types = ARRAY['application/vnd.android.package-archive', 'application/octet-stream'];
