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

    const { pass_type, route_id, payment_method, razorpay_payment_id, document_urls } = await req.json()

    // Determine Fare based on pass type
    let fare = 50.00
    let durationDays = 1
    if (pass_type === 'weekly') {
      fare = 300.00
      durationDays = 7
    } else if (pass_type === 'monthly') {
      fare = 1000.00
      durationDays = 30
    } else if (pass_type === 'student') {
      fare = 500.00 // Student concession
      durationDays = 30
    } else if (pass_type === 'senior') {
      fare = 400.00
      durationDays = 30
    } else if (pass_type === 'employee') {
      fare = 0.00
      durationDays = 365
    }

    // Check wallet balance if payment_method is wallet
    if (payment_method === 'wallet' && fare > 0) {
      const { data: wallet, error: walletError } = await supabaseClient
        .from('wallets')
        .select('id, balance')
        .eq('user_id', user.id)
        .single()

      if (walletError || !wallet) {
        return new Response(JSON.stringify({ error: 'Wallet not found' }), { status: 404, headers: corsHeaders })
      }

      if (Number(wallet.balance) < fare) {
        return new Response(JSON.stringify({ error: 'insufficient_wallet_balance' }), { status: 400, headers: corsHeaders })
      }

      // Debit wallet balance
      const { error: updateError } = await supabaseClient.rpc('debit_wallet', {
        p_wallet_id: wallet.id,
        p_amount: fare,
        p_user_id: user.id,
        p_note: `Purchase of ${pass_type} pass`
      })

      if (updateError) {
        return new Response(JSON.stringify({ error: 'Failed to debit wallet', details: updateError.message }), { status: 500, headers: corsHeaders })
      }
    }

    // For passes with document verification requirements (student/senior), default to pending approval. Otherwise active.
    const requiresVerification = ['student', 'senior', 'employee'].includes(pass_type)
    const status = requiresVerification ? 'pending' : 'active'

    const validFrom = new Date()
    const validUntil = new Date()
    validUntil.setDate(validFrom.getDate() + durationDays)

    // Generate secret for rotating QR
    const qrRefreshSecret = crypto.randomUUID()

    // Insert pass record
    const { data: pass, error: passError } = await supabaseClient
      .from('passes')
      .insert({
        user_id: user.id,
        pass_type,
        route_id: route_id || null,
        status,
        document_urls: document_urls || [],
        valid_from: validFrom.toISOString().split('T')[0],
        valid_until: validUntil.toISOString().split('T')[0],
        qr_refresh_secret: qrRefreshSecret
      })
      .select()
      .single()

    if (passError) {
      return new Response(JSON.stringify({ error: 'Failed to create pass', details: passError.message }), { status: 500, headers: corsHeaders })
    }

    return new Response(JSON.stringify({
      success: true,
      pass_id: pass.id,
      status: pass.status,
      message: status === 'pending' ? 'Under review. Active within 24 hours.' : 'Pass purchased successfully.'
    }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })

  } catch (err) {
    return new Response(JSON.stringify({ error: err.message }), { status: 500, headers: corsHeaders })
  }
})
