-- ─────────────────────────────────────────────────────────────────────────────
-- Migration: advertisements → media_items JSONB
-- Run this ONCE on an existing database that still has image_url/width/height.
-- Safe to run on a fresh DB too (column-existence guards protect each step).
-- ─────────────────────────────────────────────────────────────────────────────

-- 1. Add media_items column (if not already present)
ALTER TABLE public.advertisements
    ADD COLUMN IF NOT EXISTS media_items JSONB NOT NULL DEFAULT '[]'::jsonb;

-- 2. Migrate existing image_url rows → single-item media_items array
UPDATE public.advertisements
SET media_items = jsonb_build_array(
    jsonb_build_object(
        'url',    image_url,
        'type',   'image',
        'width',  width,
        'height', height
    )
)
WHERE
    -- Only rows that still have an image_url and haven't been migrated yet
    image_url IS NOT NULL
    AND image_url <> ''
    AND (media_items IS NULL OR media_items = '[]'::jsonb);

-- 3. Drop the old columns (image_url, width, height)
--    Each guarded by a DO block so re-running is safe.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name   = 'advertisements'
          AND column_name  = 'image_url'
    ) THEN
        ALTER TABLE public.advertisements DROP COLUMN image_url;
    END IF;
END $$;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name   = 'advertisements'
          AND column_name  = 'width'
    ) THEN
        ALTER TABLE public.advertisements DROP COLUMN width;
    END IF;
END $$;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name   = 'advertisements'
          AND column_name  = 'height'
    ) THEN
        ALTER TABLE public.advertisements DROP COLUMN height;
    END IF;
END $$;

-- 4. Add GIN index on media_items for fast JSONB queries (idempotent name)
CREATE INDEX IF NOT EXISTS idx_advertisements_media_items
    ON public.advertisements USING GIN (media_items);

-- Done ✓
-- Verify with:
--   SELECT id, media_items FROM public.advertisements LIMIT 5;
