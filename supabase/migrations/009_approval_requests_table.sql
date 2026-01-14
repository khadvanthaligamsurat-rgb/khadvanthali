-- =====================================================
-- Update approval_requests table
-- This migration updates the existing table to match the new schema
-- =====================================================

-- Rename columns to match the new model
ALTER TABLE public.approval_requests 
  RENAME COLUMN requested_at TO created_at;

ALTER TABLE public.approval_requests 
  RENAME COLUMN reviewed_by TO reviewer_id;

ALTER TABLE public.approval_requests 
  RENAME COLUMN notes TO review_notes;

-- Drop the old unique constraint
ALTER TABLE public.approval_requests 
  DROP CONSTRAINT IF EXISTS unique_pending_request;

-- Add new unique constraint on user_id only
ALTER TABLE public.approval_requests 
  ADD CONSTRAINT unique_user_approval UNIQUE (user_id);

-- Create indexes for better query performance (if they don't exist)
CREATE INDEX IF NOT EXISTS idx_approval_requests_created_at ON public.approval_requests(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_approval_requests_reviewed_at ON public.approval_requests(reviewed_at DESC);

-- Update the index name for reviewer_id
DROP INDEX IF EXISTS idx_approval_requests_reviewed_by;
CREATE INDEX IF NOT EXISTS idx_approval_requests_reviewer_id ON public.approval_requests(reviewer_id);

-- =====================================================
-- Update triggers to use new column names
-- =====================================================

-- Drop old trigger and function
DROP TRIGGER IF EXISTS create_approval_on_user_creation ON public.users;
DROP FUNCTION IF EXISTS public.create_approval_request();

-- Recreate function with new column names
CREATE OR REPLACE FUNCTION public.create_approval_request()
RETURNS TRIGGER
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    -- Only create approval request if user status is pending
    IF NEW.status = 'pending' THEN
        INSERT INTO public.approval_requests (user_id, status, created_at)
        VALUES (NEW.id, 'pending', NOW())
        ON CONFLICT (user_id) DO NOTHING;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Recreate trigger
CREATE TRIGGER create_approval_on_user_creation
    AFTER INSERT ON public.users
    FOR EACH ROW
    EXECUTE FUNCTION public.create_approval_request();

-- =====================================================
-- Update the status sync trigger
-- =====================================================

DROP TRIGGER IF EXISTS sync_approval_request_status ON public.users;
DROP FUNCTION IF EXISTS public.update_approval_request_status();

CREATE OR REPLACE FUNCTION public.update_approval_request_status()
RETURNS TRIGGER
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    IF NEW.status != OLD.status THEN
        UPDATE public.approval_requests
        SET
            status = NEW.status,
            reviewed_at = NOW()
        WHERE user_id = NEW.id AND status = 'pending';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER sync_approval_request_status
    AFTER UPDATE ON public.users
    FOR EACH ROW
    EXECUTE FUNCTION public.update_approval_request_status();

-- =====================================================
-- Migrate existing pending users
-- =====================================================

-- Create approval requests for any existing pending users that don't have one
INSERT INTO public.approval_requests (user_id, status, created_at)
SELECT id, 'pending', created_at
FROM public.users
WHERE status = 'pending'
ON CONFLICT (user_id) DO NOTHING;

-- Verify the migration
SELECT 
    'approval_requests table updated successfully' as message,
    COUNT(*) as total_requests,
    SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as pending_requests,
    SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) as approved_requests,
    SUM(CASE WHEN status = 'rejected' THEN 1 ELSE 0 END) as rejected_requests
FROM public.approval_requests;

