-- Add full_name and profile_image_url to users table
ALTER TABLE users 
ADD COLUMN IF NOT EXISTS full_name TEXT,
ADD COLUMN IF NOT EXISTS profile_image_url TEXT;

-- Function to sync user details from families table
CREATE OR REPLACE FUNCTION sync_family_head_details()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE users
    SET 
        full_name = NEW.full_name,
        profile_image_url = NEW.profile_image_url
    WHERE id = NEW.user_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger for families table
DROP TRIGGER IF EXISTS sync_family_head_details_trigger ON families;
CREATE TRIGGER sync_family_head_details_trigger
    AFTER INSERT OR UPDATE ON families
    FOR EACH ROW
    EXECUTE FUNCTION sync_family_head_details();

-- Function to sync user details from family_members table
CREATE OR REPLACE FUNCTION sync_family_member_details()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.user_id IS NOT NULL THEN
        UPDATE users
        SET 
            full_name = NEW.first_name || ' ' || NEW.surname,
            profile_image_url = NEW.profile_image_url
        WHERE id = NEW.user_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger for family_members table
DROP TRIGGER IF EXISTS sync_family_member_details_trigger ON family_members;
CREATE TRIGGER sync_family_member_details_trigger
    AFTER INSERT OR UPDATE ON family_members
    FOR EACH ROW
    EXECUTE FUNCTION sync_family_member_details();

-- Backfill data from families
UPDATE users u
SET 
    full_name = f.full_name,
    profile_image_url = f.profile_image_url
FROM families f
WHERE u.id = f.user_id;

-- Backfill data from family_members
UPDATE users u
SET 
    full_name = fm.first_name || ' ' || fm.surname,
    profile_image_url = fm.profile_image_url
FROM family_members fm
WHERE u.id = fm.user_id;

-- Update handle_new_user function to populate if possible (though mostly done by triggers later usually)
-- But we can try to improve it slightly if we wanted, but existing triggers might cover it
-- as soon as family/member record is created/linked.
