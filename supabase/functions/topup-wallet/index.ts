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

    const { amount, razorpay_payment_id, razorpay_order_id, razorpay_signature } = await req.json()

    if (!amount || amount < 50 || amount > 5000) {
      return new Response(JSON.stringify({ error: 'Invalid top-up amount. Min ₹50, Max ₹5000.' }), { status: 400, headers: corsHeaders })
    }

    // Fetch user's wallet
    const { data: wallet, error: walletError } = await supabaseClient
      .from('wallets')
      .select('id, balance')
      .eq('user_id', user.id)
      .single()

    if (walletError || !wallet) {
      return new Response(JSON.stringify({ error: 'Wallet not found' }), { status: 404, headers: corsHeaders })
    }

    // In production, verify Razorpay signature here using Deno Web Crypto:
    // HmacSHA256(order_id + "|" + payment_id, secret) == signature

    // Insert payment record
    const { data: payment, error: paymentError } = await supabaseClient
      .from('payments')
      .insert({
        user_id: user.id,
        amount,
        method: 'upi',
        provider_txn_id: razorpay_payment_id,
        status: 'success',
        metadata: { razorpay_order_id, razorpay_signature }
      })
      .select()
      .single()

    if (paymentError) {
      return new Response(JSON.stringify({ error: 'Failed to record payment', details: paymentError.message }), { status: 500, headers: corsHeaders })
    }

    // Credit the wallet
    const { error: creditError } = await supabaseClient.rpc('credit_wallet', {
      p_wallet_id: wallet.id,
      p_amount: amount,
      p_user_id: user.id,
      p_note: `Topup via UPI (ID: ${razorpay_payment_id})`
    })

    if (creditError) {
      return new Response(JSON.stringify({ error: 'Failed to credit wallet', details: creditError.message }), { status: 500, headers: corsHeaders })
    }

    // Fetch updated wallet
    const { data: updatedWallet } = await supabaseClient
      .from('wallets')
      .select('balance')
      .eq('id', wallet.id)
      .single()

    return new Response(JSON.stringify({
      success: true,
      new_balance: updatedWallet?.balance || (Number(wallet.balance) + amount),
      transaction_id: payment.id
    }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })

  } catch (err) {
    return new Response(JSON.stringify({ error: err.message }), { status: 500, headers: corsHeaders })
  }
})
