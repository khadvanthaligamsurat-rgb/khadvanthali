import { serve } from "https://deno.land/std@0.177.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2"

const ONESIGNAL_APP_ID = Deno.env.get('ONESIGNAL_APP_ID');
const ONESIGNAL_REST_API_KEY = Deno.env.get('ONESIGNAL_REST_API_KEY');
const SUPABASE_URL = Deno.env.get('SUPABASE_URL');
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');

const supabase = createClient(
  SUPABASE_URL!,
  SUPABASE_SERVICE_ROLE_KEY!
);

serve(async (req) => {
  try {
    const payload = await req.json();
    const { record, table, type } = payload;

    if (!ONESIGNAL_APP_ID || !ONESIGNAL_REST_API_KEY) {
      return new Response(JSON.stringify({ error: 'OneSignal credentials not set' }), { status: 500 });
    }

    let notificationData: any = {
      app_id: ONESIGNAL_APP_ID,
    };

    if (table === 'messages' && type === 'INSERT') {
      const { group_id, user_id, content, type: msgType } = record;

      // 1. Fetch group name and sender name
      const { data: groupData } = await supabase
        .from('groups')
        .select('name')
        .eq('id', group_id)
        .single();
      
      const { data: userData } = await supabase
        .from('users')
        .select('full_name')
        .eq('id', user_id)
        .single();

      const groupName = groupData?.name || 'Group';
      const senderName = userData?.full_name || 'Someone';
      const messagePreview = msgType === 'text' ? content : `Sent a ${msgType}`;

      // 2. Fetch all members except sender
      const { data: members } = await supabase
        .from('group_members')
        .select('user_id')
        .eq('group_id', group_id)
        .neq('user_id', user_id);

      if (!members || members.length === 0) {
        return new Response(JSON.stringify({ message: 'No recipients found' }), { status: 200 });
      }

      notificationData = {
        ...notificationData,
        include_external_user_ids: members.map(m => m.user_id),
        headings: { en: groupName },
        contents: { en: `${senderName}: ${messagePreview}` },
        data: { type: 'chat', group_id: group_id },
      };

    } else if (table === 'advertisements' && type === 'INSERT') {
      const { caption } = record;

      notificationData = {
        ...notificationData,
        included_segments: ['All'],
        headings: { en: 'New Community Advertisement' },
        contents: { en: caption || 'Check out our latest update!' },
        data: { type: 'advertisement' },
      };
    } else {
      return new Response(JSON.stringify({ message: 'Irrelevant trigger' }), { status: 200 });
    }

    // Send to OneSignal
    const response = await fetch('https://onesignal.com/api/v1/notifications', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
        'Authorization': `Basic ${ONESIGNAL_REST_API_KEY}`,
      },
      body: JSON.stringify(notificationData),
    });

    const result = await response.json();
    return new Response(JSON.stringify(result), { status: 200 });

  } catch (err) {
    return new Response(JSON.stringify({ error: err.message }), { status: 400 });
  }
})
