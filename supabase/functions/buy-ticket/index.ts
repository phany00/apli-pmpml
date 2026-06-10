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

    // Verify JWT and get user
    const authHeader = req.headers.get('Authorization')
    if (!authHeader) {
      return new Response(JSON.stringify({ error: 'Missing auth header' }), { status: 401, headers: corsHeaders })
    }
    const token = authHeader.replace('Bearer ', '')
    const { data: { user }, error: authError } = await supabaseClient.auth.getUser(token)
    if (authError || !user) {
      return new Response(JSON.stringify({ error: 'Invalid token' }), { status: 401, headers: corsHeaders })
    }

    const { route_id, from_stop_id, to_stop_id, passenger_count, ticket_type, payment_method } = await req.json()

    // 1. Fetch fare from route
    const { data: route, error: routeError } = await supabaseClient
      .from('routes')
      .select('base_fare')
      .eq('id', route_id)
      .single()

    if (routeError || !route) {
      return new Response(JSON.stringify({ error: 'Route not found' }), { status: 404, headers: corsHeaders })
    }

    const baseFare = Number(route.base_fare)
    // Basic fare calculation (can be customized)
    const multiplier = ticket_type === 'return' ? 1.8 : 1.0
    const calculatedFare = baseFare * passenger_count * multiplier

    if (payment_method === 'wallet') {
      // Get wallet
      const { data: wallet, error: walletError } = await supabaseClient
        .from('wallets')
        .select('id, balance')
        .eq('user_id', user.id)
        .single()

      if (walletError || !wallet) {
        return new Response(JSON.stringify({ error: 'Wallet not found' }), { status: 404, headers: corsHeaders })
      }

      if (Number(wallet.balance) < calculatedFare) {
        return new Response(JSON.stringify({ error: 'insufficient_wallet_balance' }), { status: 400, headers: corsHeaders })
      }

      // Perform transaction in DB: update wallet and insert transaction
      const { error: updateError } = await supabaseClient.rpc('debit_wallet', {
        p_wallet_id: wallet.id,
        p_amount: calculatedFare,
        p_user_id: user.id,
        p_note: `Ticket purchase for route ID ${route_id}`
      })

      if (updateError) {
        return new Response(JSON.stringify({ error: 'Failed to debit wallet', details: updateError.message }), { status: 500, headers: corsHeaders })
      }
    } else {
      // In production, we'd verify Razorpay payment here. Since mock/upi, we assume payment success
    }

    // 2. Generate HMAC QR
    const ticketId = crypto.randomUUID()
    const validFrom = new Date()
    const validUntil = new Date(validFrom.getTime() + 90 * 60 * 1000) // 90 mins valid

    // Create HMAC signature
    const secret = Deno.env.get('QR_SECRET_KEY') ?? 'local_fallback_secret_key_12345678'
    const encoder = new TextEncoder()
    const dataStr = `${ticketId}.${user.id}.${validFrom.getTime() / 1000}.${validUntil.getTime() / 1000}`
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

    const payload = {
      tid: ticketId,
      uid: user.id,
      rid: route_id,
      pax: passenger_count,
      vf: Math.floor(validFrom.getTime() / 1000),
      vu: Math.floor(validUntil.getTime() / 1000),
      sig: sigHex
    }

    const qrToken = btoa(JSON.stringify(payload))

    // 3. Create Ticket record
    const { data: ticket, error: ticketError } = await supabaseClient
      .from('tickets')
      .insert({
        id: ticketId,
        user_id: user.id,
        route_id,
        from_stop_id,
        to_stop_id,
        passenger_count,
        ticket_type,
        fare: calculatedFare,
        status: 'unused',
        qr_token: qrToken,
        qr_secret_hash: sigHex, // store hash for validation
        valid_from: validFrom.toISOString(),
        valid_until: validUntil.toISOString()
      })
      .select()
      .single()

    if (ticketError) {
      return new Response(JSON.stringify({ error: 'Failed to create ticket', details: ticketError.message }), { status: 500, headers: corsHeaders })
    }

    return new Response(JSON.stringify({ success: true, ticket }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })

  } catch (err) {
    return new Response(JSON.stringify({ error: err.message }), { status: 500, headers: corsHeaders })
  }
})
