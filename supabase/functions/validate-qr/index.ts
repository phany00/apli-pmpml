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

    const { qr_data, conductor_id } = await req.json()

    // 1. Decode QR Data
    let decoded: any
    try {
      decoded = JSON.parse(atob(qr_data))
    } catch (_) {
      return new Response(JSON.stringify({ valid: false, reason: 'tampered' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
    }

    const secret = Deno.env.get('QR_SECRET_KEY') ?? 'local_fallback_secret_key_12345678'
    const encoder = new TextEncoder()

    // 2. Identify if Ticket or Pass
    if (decoded.tid) {
      // Validate Ticket
      const { tid, uid, vf, vu, sig } = decoded

      // Local HMAC check
      const dataStr = `${tid}.${uid}.${vf}.${vu}`
      const keyData = encoder.encode(secret)
      const messageData = encoder.encode(dataStr)

      const cryptoKey = await crypto.subtle.importKey(
        "raw",
        keyData,
        { name: "HMAC", hash: "SHA-256" },
        false,
        ["sign"]
      )
      const signatureBuffer = await crypto.subtle.sign("HMAC", cryptoKey, messageData)
      const hashArray = Array.from(new Uint8Array(signatureBuffer))
      const sigHex = hashArray.map(b => b.toString(16).padStart(2, '0')).join('')

      if (sigHex !== sig) {
        return new Response(JSON.stringify({ valid: false, reason: 'tampered' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
      }

      // Check expiry time
      const now = Math.floor(Date.now() / 1000)
      if (now > vu) {
        return new Response(JSON.stringify({ valid: false, reason: 'expired' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
      }
      if (now < vf) {
        return new Response(JSON.stringify({ valid: false, reason: 'not_yet_valid' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
      }

      // Check DB state (to prevent reuse / check if cancelled)
      const { data: ticket, error: ticketError } = await supabaseClient
        .from('tickets')
        .select('*, users(name)')
        .eq('id', tid)
        .single()

      if (ticketError || !ticket) {
        return new Response(JSON.stringify({ valid: false, reason: 'not_found' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
      }

      if (ticket.status === 'used') {
        return new Response(JSON.stringify({ valid: false, reason: 'already_used' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
      }

      if (ticket.status === 'expired' || ticket.status === 'cancelled') {
        return new Response(JSON.stringify({ valid: false, reason: ticket.status }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
      }

      // Mark as used
      await supabaseClient
        .from('tickets')
        .update({ status: 'used' })
        .eq('id', tid)

      return new Response(JSON.stringify({
        valid: true,
        type: 'ticket',
        ticket: {
          id: ticket.id,
          passenger_count: ticket.passenger_count,
          fare: ticket.fare,
          passenger_name: ticket.users?.name || 'Passenger',
          valid_until: ticket.valid_until
        }
      }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })

    } else if (decoded.pid) {
      // Validate Pass
      const { pid, uid, ts, sig } = decoded

      // Get pass from database
      const { data: pass, error: passError } = await supabaseClient
        .from('passes')
        .select('*, users(name)')
        .eq('id', pid)
        .single()

      if (passError || !pass) {
        return new Response(JSON.stringify({ valid: false, reason: 'not_found' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
      }

      if (pass.status !== 'active') {
        return new Response(JSON.stringify({ valid: false, reason: 'inactive_pass', status: pass.status }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
      }

      // Check timestamp window (allow +/- 1 min for clock skew)
      const currentTs = Math.floor(Date.now() / 60000)
      const tsDiff = Math.abs(currentTs - ts)
      if (tsDiff > 2) {
        return new Response(JSON.stringify({ valid: false, reason: 'expired_qr' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
      }

      // Verify HMAC using pass-specific secret
      const passData = `${pid}.${pass.user_id}.${ts}`
      const passKeyData = encoder.encode(pass.qr_refresh_secret)
      const passMessageData = encoder.encode(passData)

      const passCryptoKey = await crypto.subtle.importKey(
        "raw",
        passKeyData,
        { name: "HMAC", hash: "SHA-256" },
        false,
        ["sign"]
      )
      const passSignatureBuffer = await crypto.subtle.sign("HMAC", passCryptoKey, passMessageData)
      const passHashArray = Array.from(new Uint8Array(passSignatureBuffer))
      const passSigHex = passHashArray.map(b => b.toString(16).padStart(2, '0')).join('')

      if (passSigHex !== sig) {
        return new Response(JSON.stringify({ valid: false, reason: 'tampered' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
      }

      return new Response(JSON.stringify({
        valid: true,
        type: 'pass',
        pass: {
          id: pass.id,
          pass_type: pass.pass_type,
          passenger_name: pass.users?.name || 'Passenger',
          valid_until: pass.valid_until
        }
      }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
    }

    return new Response(JSON.stringify({ valid: false, reason: 'invalid_payload' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })

  } catch (err) {
    return new Response(JSON.stringify({ error: err.message }), { status: 500, headers: corsHeaders })
  }
})
