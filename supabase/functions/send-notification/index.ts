import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0"

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
      { auth: { persistSession: false } }
    )

    const { user_id, title, body, type, payload } = await req.json()

    // 1. Log notification to database
    const { error: dbError } = await supabaseClient
      .from('notifications')
      .insert({
        user_id,
        title,
        body,
        type,
        payload: payload || {}
      })

    if (dbError) {
      return new Response(JSON.stringify({ error: 'Failed to record notification', details: dbError.message }), { status: 500, headers: corsHeaders })
    }

    // 2. Fetch user's FCM token
    const { data: user, error: userError } = await supabaseClient
      .from('users')
      .select('fcm_token')
      .eq('id', user_id)
      .single()

    if (userError || !user || !user.fcm_token) {
      // Return ok even if no FCM token is available, since we recorded it in-app
      return new Response(JSON.stringify({ success: true, warning: 'Notification recorded in DB, but no FCM token found for user' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    // 3. Send via FCM
    const fcmServerKey = Deno.env.get('FCM_SERVER_KEY')
    if (fcmServerKey) {
      try {
        await fetch('https://fcm.googleapis.com/fcm/send', {
          method: 'POST',
          headers: {
            'Authorization': `key=${fcmServerKey}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            to: user.fcm_token,
            notification: { title, body },
            data: { type, payload: JSON.stringify(payload || {}) },
          }),
        })
      } catch (fcmErr) {
        console.error("FCM Send Error:", fcmErr)
      }
    }

    return new Response(JSON.stringify({ success: true }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })

  } catch (err) {
    return new Response(JSON.stringify({ error: err.message }), { status: 500, headers: corsHeaders })
  }
})
