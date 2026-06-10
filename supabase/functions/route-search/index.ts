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

    const url = new URL(req.url)
    const from_stop = url.searchParams.get('from_stop')
    const to_stop = url.searchParams.get('to_stop')

    if (!from_stop || !to_stop) {
      return new Response(JSON.stringify({ error: 'Missing from_stop or to_stop query parameters' }), { status: 400, headers: corsHeaders })
    }

    // Find routes that pass through BOTH from_stop and to_stop, where from_stop comes BEFORE to_stop in sequence_number.
    // We can do this with a direct query joining route_stops
    const { data: routeStopsFrom, error: errFrom } = await supabaseClient
      .from('route_stops')
      .select('route_id, sequence_number, stop_id')
      .eq('stop_id', from_stop)

    const { data: routeStopsTo, error: errTo } = await supabaseClient
      .from('route_stops')
      .select('route_id, sequence_number, stop_id')
      .eq('stop_id', to_stop)

    if (errFrom || errTo || !routeStopsFrom || !routeStopsTo) {
      return new Response(JSON.stringify({ error: 'Stops query failed' }), { status: 500, headers: corsHeaders })
    }

    const matchingRoutesList: any[] = []

    for (const rsFrom of routeStopsFrom) {
      const rsTo = routeStopsTo.find(x => x.route_id === rsFrom.route_id && x.sequence_number > rsFrom.sequence_number)
      if (rsTo) {
        // Fetch route details
        const { data: route } = await supabaseClient
          .from('routes')
          .select('*')
          .eq('id', rsFrom.route_id)
          .single()

        if (route) {
          // Fetch stop names
          const { data: sFrom } = await supabaseClient.from('stops').select('name').eq('id', from_stop).single()
          const { data: sTo } = await supabaseClient.from('stops').select('name').eq('id', to_stop).single()

          // Fetch next buses ETA (simulated or tracking)
          const { data: nextBuses } = await supabaseClient
            .from('buses')
            .select('id, registration_number')
            .eq('route_id', route.id)
            .limit(2)

          const mappedBuses = (nextBuses || []).map((bus, idx) => ({
            bus_id: bus.id,
            eta_minutes: (idx + 1) * 8 + Math.floor(Math.random() * 5),
            current_stop: idx === 0 ? 'Nearby Stop' : '2 Stops away'
          }))

          matchingRoutesList.push({
            route_id: route.id,
            route_number: route.route_number,
            bus_name: route.name,
            from_stop: sFrom?.name || 'From Stop',
            to_stop: sTo?.name || 'To Stop',
            stops_count: rsTo.sequence_number - rsFrom.sequence_number,
            fare: Number(route.base_fare),
            eta_minutes: mappedBuses[0]?.eta_minutes || 15,
            interchanges: 0,
            walking_distance_m: 150,
            next_buses: mappedBuses,
            polyline: "a_b_c_d_polyline_placeholder"
          })
        }
      }
    }

    return new Response(JSON.stringify({ routes: matchingRoutesList }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })

  } catch (err) {
    return new Response(JSON.stringify({ error: err.message }), { status: 500, headers: corsHeaders })
  }
})
