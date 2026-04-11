-- Add gender and marital_status to family_members table
ALTER TABLE public.family_members 
ADD COLUMN IF NOT EXISTS gender TEXT,
ADD COLUMN IF NOT EXISTS marital_status public.marital_status;

-- Update existing rows (if any) with defaults
UPDATE public.family_members SET gender = 'Male' WHERE gender IS NULL;
UPDATE public.family_members SET marital_status = 'unmarried' WHERE marital_status IS NULL;

-- Make columns NOT NULL after updates
ALTER TABLE public.family_members ALTER COLUMN gender SET NOT NULL;
ALTER TABLE public.family_members ALTER COLUMN marital_status SET NOT NULL;

-- Add check constraint for gender
ALTER TABLE public.family_members 
DROP CONSTRAINT IF EXISTS family_member_gender_valid,
ADD CONSTRAINT family_member_gender_valid CHECK (gender IN ('Male', 'Female', 'Other'));
