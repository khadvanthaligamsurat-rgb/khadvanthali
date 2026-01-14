-- =====================================================
-- FIX: Handle New User Trigger
-- This migration fixes the database error when creating new users
-- =====================================================

-- Drop existing trigger and function
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();

-- Recreate the function with proper error handling and SECURITY DEFINER
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    family_member_record RECORD;
BEGIN
    -- Check if email exists in family_members table
    SELECT * INTO family_member_record
    FROM public.family_members
    WHERE email = NEW.email;

    IF FOUND THEN
        -- User is a pre-approved family member
        INSERT INTO public.users (id, email, role, status, family_head_id, created_at, updated_at)
        VALUES (
            NEW.id,
            NEW.email,
            'user',
            'approved',  -- Auto-approve family members
            family_member_record.family_head_id,
            NOW(),
            NOW()
        );
        
        -- Link the user_id to the family_member record
        UPDATE public.family_members
        SET user_id = NEW.id, updated_at = NOW()
        WHERE email = NEW.email;
    ELSE
        -- Regular new user - needs approval
        INSERT INTO public.users (id, email, role, status, created_at, updated_at)
        VALUES (
            NEW.id,
            NEW.email,
            'user',
            'pending',
            NOW(),
            NOW()
        );
    END IF;
    
    RETURN NEW;
EXCEPTION
    WHEN OTHERS THEN
        -- Log error but don't fail the auth signup
        RAISE WARNING 'Error in handle_new_user for user %: %', NEW.id, SQLERRM;
        RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Recreate the trigger
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

-- Grant necessary permissions
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT ALL ON public.users TO authenticated;
GRANT ALL ON public.family_members TO authenticated;
GRANT ALL ON public.approval_requests TO authenticated;
