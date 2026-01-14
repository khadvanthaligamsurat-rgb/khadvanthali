-- Create storage buckets if they don't exist
INSERT INTO storage.buckets (id, name, public)
VALUES 
  ('profile-images', 'profile-images', true),
  ('chat-images', 'chat-images', true),
  ('advertisements', 'advertisements', true),
  ('form-uploads', 'form-uploads', true)
ON CONFLICT (id) DO NOTHING;

-- Policy to allow public access to file uploads
-- Note: Adjust policies as needed for security. For now, we allow authenticated users to upload and everyone to read public buckets.

-- Profile Images
CREATE POLICY "Public Access Profile Images"
ON storage.objects FOR SELECT
USING ( bucket_id = 'profile-images' );

CREATE POLICY "Authenticated Upload Profile Images"
ON storage.objects FOR INSERT
WITH CHECK ( bucket_id = 'profile-images' AND auth.role() = 'authenticated' );

-- Chat Images (and Videos/Files)
CREATE POLICY "Public Access Chat Images"
ON storage.objects FOR SELECT
USING ( bucket_id = 'chat-images' );

CREATE POLICY "Authenticated Upload Chat Images"
ON storage.objects FOR INSERT
WITH CHECK ( bucket_id = 'chat-images' AND auth.role() = 'authenticated' );

-- Advertisements
CREATE POLICY "Public Access Advertisements"
ON storage.objects FOR SELECT
USING ( bucket_id = 'advertisements' );

CREATE POLICY "Authenticated Upload Advertisements"
ON storage.objects FOR INSERT
WITH CHECK ( bucket_id = 'advertisements' AND auth.role() = 'authenticated' );

-- Form Uploads
CREATE POLICY "Public Access Form Uploads"
ON storage.objects FOR SELECT
USING ( bucket_id = 'form-uploads' );

CREATE POLICY "Authenticated Upload Form Uploads"
ON storage.objects FOR INSERT
WITH CHECK ( bucket_id = 'form-uploads' AND auth.role() = 'authenticated' );
