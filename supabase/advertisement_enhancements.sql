-- =====================================================
-- ADVERTISEMENT COMMENTS & LIKES SCHEMA
-- =====================================================

-- Table for advertisement comments
CREATE TABLE IF NOT EXISTS public.advertisement_comments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    advertisement_id UUID NOT NULL REFERENCES public.advertisements(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    parent_id UUID REFERENCES public.advertisement_comments(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- Table for advertisement likes
CREATE TABLE IF NOT EXISTS public.advertisement_likes (
    advertisement_id UUID NOT NULL REFERENCES public.advertisements(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    PRIMARY KEY (advertisement_id, user_id)
);

-- Index for faster lookups
CREATE INDEX IF NOT EXISTS idx_adv_comments_ad_id ON public.advertisement_comments(advertisement_id);
CREATE INDEX IF NOT EXISTS idx_adv_comments_parent_id ON public.advertisement_comments(parent_id);
CREATE INDEX IF NOT EXISTS idx_adv_likes_ad_id ON public.advertisement_likes(advertisement_id);

-- Trigger for updated_at (Shared with main schema but ensuring it exists)
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

DROP TRIGGER IF EXISTS update_advertisement_comments_updated_at ON public.advertisement_comments;
CREATE TRIGGER update_advertisement_comments_updated_at
    BEFORE UPDATE ON public.advertisement_comments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Disable RLS
ALTER TABLE public.advertisement_comments DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.advertisement_likes DISABLE ROW LEVEL SECURITY;

-- Grant permissions
GRANT ALL ON TABLE public.advertisement_comments TO postgres, service_role, authenticated, anon;
GRANT ALL ON TABLE public.advertisement_likes TO postgres, service_role, authenticated, anon;

-- RPC to get advertisement details with interaction metadata
CREATE OR REPLACE FUNCTION get_advertisements_with_metadata(p_limit INTEGER, p_before TIMESTAMPTZ DEFAULT NULL, p_current_user_id UUID DEFAULT NULL)
RETURNS TABLE (
    id UUID,
    user_id UUID,
    image_url TEXT,
    caption TEXT,
    width INTEGER,
    height INTEGER,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ,
    comment_count BIGINT,
    like_count BIGINT,
    is_liked BOOLEAN,
    poster_name TEXT,
    poster_email TEXT,
    poster_profile_image TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        a.id, a.user_id, a.image_url, a.caption, a.width, a.height, a.created_at, a.updated_at,
        (SELECT COUNT(*) FROM public.advertisement_comments c WHERE c.advertisement_id = a.id) as comment_count,
        (SELECT COUNT(*) FROM public.advertisement_likes l WHERE l.advertisement_id = a.id) as like_count,
        CASE 
            WHEN p_current_user_id IS NULL THEN false
            ELSE EXISTS(SELECT 1 FROM public.advertisement_likes l WHERE l.advertisement_id = a.id AND l.user_id = p_current_user_id)
        END as is_liked,
        u.full_name, u.email, u.profile_image_url
    FROM public.advertisements a
    JOIN public.users u ON a.user_id = u.id
    WHERE (p_before IS NULL OR a.created_at < p_before)
    ORDER BY a.created_at DESC
    LIMIT p_limit;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- FIX: RPC for creating advertisements (replaces direct insert with correct return fields)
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
