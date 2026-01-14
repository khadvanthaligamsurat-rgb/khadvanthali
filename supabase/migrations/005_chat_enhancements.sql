-- Migration to add WhatsApp-like features: Replies, Reactions, Read Receipts, Media Types

-- 1. Add new columns to messages table
ALTER TABLE messages
ADD COLUMN IF NOT EXISTS reply_to_message_id UUID REFERENCES messages(id) ON DELETE SET NULL,
ADD COLUMN IF NOT EXISTS is_forwarded BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS type TEXT DEFAULT 'text' CHECK (type IN ('text', 'image', 'video', 'audio', 'file')),
ADD COLUMN IF NOT EXISTS file_url TEXT,
ADD COLUMN IF NOT EXISTS metadata JSONB DEFAULT '{}'::jsonb;

-- 2. Create message_reactions table
CREATE TABLE IF NOT EXISTS message_reactions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    reaction TEXT NOT NULL, -- The emoji character
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE(message_id, user_id, reaction)
);

-- 3. Create message_read_receipts table
CREATE TABLE IF NOT EXISTS message_read_receipts (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    read_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE(message_id, user_id)
);

-- 4. Add RLS policies (assuming RLS is enabled on messages, we need it for new tables too)
ALTER TABLE message_reactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE message_read_receipts ENABLE ROW LEVEL SECURITY;

-- Policies for message_reactions
CREATE POLICY "Users can see all reactions for messages they can see"
    ON message_reactions FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM messages m
            JOIN group_members gm ON gm.group_id = m.group_id
            WHERE m.id = message_reactions.message_id
            AND gm.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can add reactions to messages they can see"
    ON message_reactions FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM messages m
            JOIN group_members gm ON gm.group_id = m.group_id
            WHERE m.id = message_reactions.message_id
            AND gm.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete their own reactions"
    ON message_reactions FOR DELETE
    USING (auth.uid() = user_id);

-- Policies for message_read_receipts
CREATE POLICY "Users can see read receipts for messages they can see"
    ON message_read_receipts FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM messages m
            JOIN group_members gm ON gm.group_id = m.group_id
            WHERE m.id = message_read_receipts.message_id
            AND gm.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can add their own read receipts"
    ON message_read_receipts FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- 5. Data Migration (Optional/Safe defaults already set)
-- No data migration needed as new columns have defaults or are nullable.
