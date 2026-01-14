-- COMPLETE DATABASE MIGRATION SCRIPT
-- This script will update your database to match the new schema
-- Run this ONCE in Supabase SQL Editor

-- =====================================================
-- STEP 1: Update marital_status enum
-- =====================================================

-- Create new enum type
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'marital_status_new') THEN
        CREATE TYPE marital_status_new AS ENUM ('unmarried', 'married');
    END IF;
END $$;

-- Add temporary column
ALTER TABLE families 
ADD COLUMN IF NOT EXISTS marital_status_temp marital_status_new;

-- Migrate data
UPDATE families 
SET marital_status_temp = 
  CASE 
    WHEN marital_status::text = 'married' THEN 'married'::marital_status_new
    ELSE 'unmarried'::marital_status_new
  END
WHERE marital_status_temp IS NULL;

-- Drop old column and rename
ALTER TABLE families DROP COLUMN IF EXISTS marital_status;
ALTER TABLE families RENAME COLUMN marital_status_temp TO marital_status;
ALTER TABLE families ALTER COLUMN marital_status SET NOT NULL;

-- Drop old enum and rename new one
DROP TYPE IF EXISTS marital_status CASCADE;
ALTER TYPE marital_status_new RENAME TO marital_status;

-- =====================================================
-- STEP 2: Remove redundant email column
-- =====================================================

ALTER TABLE families DROP COLUMN IF EXISTS email;

-- =====================================================
-- STEP 3: Add new columns to families table
-- =====================================================

-- Add new columns if they don't exist
ALTER TABLE families
ADD COLUMN IF NOT EXISTS full_name TEXT,
ADD COLUMN IF NOT EXISTS gender TEXT,
ADD COLUMN IF NOT EXISTS city TEXT,
ADD COLUMN IF NOT EXISTS state TEXT,
ADD COLUMN IF NOT EXISTS pincode TEXT,
ADD COLUMN IF NOT EXISTS native_village TEXT,
ADD COLUMN IF NOT EXISTS partner_name TEXT,
ADD COLUMN IF NOT EXISTS marriage_date DATE;

-- Make blood_group nullable
ALTER TABLE families ALTER COLUMN blood_group DROP NOT NULL;

-- =====================================================
-- STEP 4: Migrate existing data (if any)
-- =====================================================

-- Combine first_name and surname into full_name
UPDATE families
SET full_name = CONCAT(first_name, ' ', surname)
WHERE full_name IS NULL AND first_name IS NOT NULL;

-- Set default for rows without first_name
UPDATE families
SET full_name = 'Unknown'
WHERE full_name IS NULL;

-- Migrate partner data
UPDATE families
SET partner_name = CONCAT(partner_first_name, ' ', partner_surname)
WHERE partner_name IS NULL AND partner_first_name IS NOT NULL;

-- Copy partner_dob to marriage_date
UPDATE families
SET marriage_date = partner_dob
WHERE marriage_date IS NULL AND partner_dob IS NOT NULL;

-- =====================================================
-- STEP 5: Drop old columns (ALWAYS drop them)
-- =====================================================

-- Drop old columns unconditionally
ALTER TABLE families
DROP COLUMN IF EXISTS first_name,
DROP COLUMN IF EXISTS surname,
DROP COLUMN IF EXISTS father_name,
DROP COLUMN IF EXISTS mother_name,
DROP COLUMN IF EXISTS partner_first_name,
DROP COLUMN IF EXISTS partner_surname,
DROP COLUMN IF EXISTS partner_dob,
DROP COLUMN IF EXISTS partner_father_name,
DROP COLUMN IF EXISTS partner_mother_name,
DROP COLUMN IF EXISTS partner_mobile,
DROP COLUMN IF EXISTS partner_blood_group,
DROP COLUMN IF EXISTS partner_profession,
DROP COLUMN IF EXISTS partner_education_level,
DROP COLUMN IF EXISTS partner_degree_name;

-- =====================================================
-- STEP 6: Add NOT NULL constraints
-- =====================================================

-- Set default values for any remaining NULL rows
UPDATE families SET full_name = 'Unknown' WHERE full_name IS NULL;
UPDATE families SET gender = 'Male' WHERE gender IS NULL;
UPDATE families SET city = 'Unknown' WHERE city IS NULL;
UPDATE families SET state = 'Unknown' WHERE state IS NULL;
UPDATE families SET pincode = '000000' WHERE pincode IS NULL;
UPDATE families SET native_village = 'Unknown' WHERE native_village IS NULL;

-- Add NOT NULL constraints
ALTER TABLE families
ALTER COLUMN full_name SET NOT NULL,
ALTER COLUMN gender SET NOT NULL,
ALTER COLUMN city SET NOT NULL,
ALTER COLUMN state SET NOT NULL,
ALTER COLUMN pincode SET NOT NULL,
ALTER COLUMN native_village SET NOT NULL;

-- =====================================================
-- STEP 7: Add/Update constraints
-- =====================================================

-- Drop old constraints
ALTER TABLE families DROP CONSTRAINT IF EXISTS partner_details_required;
ALTER TABLE families DROP CONSTRAINT IF EXISTS gender_valid;
ALTER TABLE families DROP CONSTRAINT IF EXISTS partner_name_required;

-- Add new constraints
ALTER TABLE families
ADD CONSTRAINT gender_valid CHECK (gender IN ('Male', 'Female', 'Other')),
ADD CONSTRAINT partner_name_required CHECK (
    (marital_status = 'married' AND partner_name IS NOT NULL) OR
    (marital_status != 'married')
);

-- =====================================================
-- STEP 8: Update handle_new_user trigger
-- =====================================================

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
    family_member_record RECORD;
BEGIN
    -- Check if email exists in family_members table
    SELECT * INTO family_member_record
    FROM public.family_members
    WHERE email = NEW.email;

    IF FOUND THEN
        -- User is a pre-approved family member
        INSERT INTO public.users (id, email, role, status, family_head_id)
        VALUES (
            NEW.id,
            NEW.email,
            'user',
            'approved',  -- Auto-approve family members
            family_member_record.family_head_id
        );
        
        -- Link the user_id to the family_member record
        UPDATE public.family_members
        SET user_id = NEW.id
        WHERE email = NEW.email;
    ELSE
        -- Regular new user - needs approval
        INSERT INTO public.users (id, email, role, status)
        VALUES (
            NEW.id,
            NEW.email,
            'user',
            'pending'
        );
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- =====================================================
-- STEP 9: Verify the migration
-- =====================================================

SELECT 
    'families table columns:' as info,
    column_name, 
    data_type, 
    is_nullable
FROM information_schema.columns
WHERE table_name = 'families'
ORDER BY ordinal_position;
