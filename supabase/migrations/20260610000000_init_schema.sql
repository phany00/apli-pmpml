-- Enable UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ENUM TYPES
CREATE TYPE user_role AS ENUM ('passenger', 'conductor', 'admin');
CREATE TYPE ticket_status AS ENUM ('unused', 'active', 'expired', 'cancelled', 'used');
CREATE TYPE pass_type AS ENUM ('daily', 'weekly', 'monthly', 'student', 'senior', 'employee');
CREATE TYPE pass_status AS ENUM ('pending', 'active', 'suspended', 'expired', 'rejected');
CREATE TYPE payment_method AS ENUM ('upi', 'card', 'wallet', 'netbanking');
CREATE TYPE payment_status AS ENUM ('pending', 'success', 'failed', 'refunded');
CREATE TYPE bus_status AS ENUM ('active', 'inactive', 'maintenance');
CREATE TYPE bus_type AS ENUM ('regular', 'ac', 'express');
CREATE TYPE txn_type AS ENUM ('credit', 'debit');
CREATE TYPE txn_ref_type AS ENUM ('ticket', 'pass', 'topup', 'refund');

-- USERS (extends Supabase auth.users)
CREATE TABLE public.users (
  id              UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  phone           TEXT UNIQUE NOT NULL,
  name            TEXT,
  email           TEXT,
  role            user_role DEFAULT 'passenger',
  avatar_url      TEXT,
  fcm_token       TEXT,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- WALLETS
CREATE TABLE public.wallets (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id         UUID UNIQUE NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  balance         NUMERIC(10,2) DEFAULT 0.00 CHECK (balance >= 0),
  updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- STOPS
CREATE TABLE public.stops (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name            TEXT NOT NULL,
  name_marathi    TEXT,
  latitude        FLOAT8 NOT NULL,
  longitude       FLOAT8 NOT NULL,
  zone            TEXT,
  is_active       BOOLEAN DEFAULT TRUE,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ROUTES
CREATE TABLE public.routes (
  id                    UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  route_number          TEXT UNIQUE NOT NULL,
  name                  TEXT NOT NULL,
  origin_stop_id        UUID REFERENCES public.stops(id),
  destination_stop_id   UUID REFERENCES public.stops(id),
  total_stops           INT DEFAULT 0,
  base_fare             NUMERIC(6,2) NOT NULL,
  is_active             BOOLEAN DEFAULT TRUE,
  created_at            TIMESTAMPTZ DEFAULT NOW()
);

-- ROUTE_STOPS (junction with sequence)
CREATE TABLE public.route_stops (
  id                       UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  route_id                 UUID NOT NULL REFERENCES public.routes(id) ON DELETE CASCADE,
  stop_id                  UUID NOT NULL REFERENCES public.stops(id),
  sequence_number          INT NOT NULL,
  distance_from_origin_km  NUMERIC(6,2) DEFAULT 0,
  UNIQUE(route_id, sequence_number)
);

-- BUSES
CREATE TABLE public.buses (
  id                    UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  registration_number   TEXT UNIQUE NOT NULL,
  route_id              UUID REFERENCES public.routes(id),
  capacity              INT DEFAULT 60,
  type                  bus_type DEFAULT 'regular',
  status                bus_status DEFAULT 'active',
  driver_id             UUID REFERENCES public.users(id),
  created_at            TIMESTAMPTZ DEFAULT NOW()
);

-- VEHICLE_TRACKING
CREATE TABLE public.vehicle_tracking (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  bus_id          UUID NOT NULL REFERENCES public.buses(id) ON DELETE CASCADE,
  latitude        FLOAT8 NOT NULL,
  longitude       FLOAT8 NOT NULL,
  speed_kmh       FLOAT4 DEFAULT 0,
  heading         FLOAT4 DEFAULT 0,
  recorded_at     TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_vehicle_tracking_bus_id ON public.vehicle_tracking(bus_id);
CREATE INDEX idx_vehicle_tracking_recorded_at ON public.vehicle_tracking(recorded_at DESC);

-- PAYMENTS
CREATE TABLE public.payments (
  id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id           UUID NOT NULL REFERENCES public.users(id),
  amount            NUMERIC(10,2) NOT NULL,
  method            payment_method NOT NULL,
  provider_txn_id   TEXT,
  status            payment_status DEFAULT 'pending',
  metadata          JSONB DEFAULT '{}',
  created_at        TIMESTAMPTZ DEFAULT NOW()
);

-- TICKETS
CREATE TABLE public.tickets (
  id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id           UUID NOT NULL REFERENCES public.users(id),
  route_id          UUID NOT NULL REFERENCES public.routes(id),
  from_stop_id      UUID REFERENCES public.stops(id),
  to_stop_id        UUID REFERENCES public.stops(id),
  passenger_count   INT DEFAULT 1 CHECK (passenger_count BETWEEN 1 AND 6),
  ticket_type       TEXT DEFAULT 'single',
  fare              NUMERIC(8,2) NOT NULL,
  payment_id        UUID REFERENCES public.payments(id),
  status            ticket_status DEFAULT 'unused',
  qr_token          TEXT NOT NULL,
  qr_secret_hash    TEXT NOT NULL,
  valid_from        TIMESTAMPTZ NOT NULL,
  valid_until       TIMESTAMPTZ NOT NULL,
  created_at        TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_tickets_user_id ON public.tickets(user_id);
CREATE INDEX idx_tickets_status ON public.tickets(status);

-- PASSES
CREATE TABLE public.passes (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id             UUID NOT NULL REFERENCES public.users(id),
  pass_type           pass_type NOT NULL,
  route_id            UUID REFERENCES public.routes(id),
  payment_id          UUID REFERENCES public.payments(id),
  status              pass_status DEFAULT 'pending',
  document_urls       TEXT[] DEFAULT '{}',
  valid_from          DATE,
  valid_until         DATE,
  qr_refresh_secret   TEXT NOT NULL,
  approved_by         UUID REFERENCES public.users(id),
  approved_at         TIMESTAMPTZ,
  created_at          TIMESTAMPTZ DEFAULT NOW()
);

-- TRANSACTIONS
CREATE TABLE public.transactions (
  id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  wallet_id         UUID NOT NULL REFERENCES public.wallets(id),
  type              txn_type NOT NULL,
  amount            NUMERIC(10,2) NOT NULL,
  reference_id      TEXT,
  reference_type    txn_ref_type,
  note              TEXT,
  balance_after     NUMERIC(10,2),
  created_at        TIMESTAMPTZ DEFAULT NOW()
);

-- NOTIFICATIONS
CREATE TABLE public.notifications (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  title       TEXT NOT NULL,
  body        TEXT NOT NULL,
  type        TEXT NOT NULL,
  payload     JSONB DEFAULT '{}',
  is_read     BOOLEAN DEFAULT FALSE,
  sent_at     TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_notifications_user_id ON public.notifications(user_id, is_read);

-- Enable RLS on all tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.passes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stops ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.routes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.route_stops ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.buses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vehicle_tracking ENABLE ROW LEVEL SECURITY;

-- USERS: can read/update own row only
CREATE POLICY "users_self" ON public.users FOR ALL USING (auth.uid() = id) WITH CHECK (auth.uid() = id);

-- WALLETS: own wallet only
CREATE POLICY "wallets_self" ON public.wallets FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- TICKETS: own tickets only
CREATE POLICY "tickets_self" ON public.tickets FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- PASSES: own passes only
CREATE POLICY "passes_self" ON public.passes FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- STOPS & ROUTES: public read
CREATE POLICY "stops_public_read" ON public.stops FOR SELECT USING (TRUE);
CREATE POLICY "routes_public_read" ON public.routes FOR SELECT USING (TRUE);
CREATE POLICY "route_stops_public_read" ON public.route_stops FOR SELECT USING (TRUE);

-- BUSES: public read (for tracking)
CREATE POLICY "buses_public_read" ON public.buses FOR SELECT USING (TRUE);
CREATE POLICY "vehicle_tracking_public_read" ON public.vehicle_tracking FOR SELECT USING (TRUE);

-- NOTIFICATIONS: own only
CREATE POLICY "notifs_self" ON public.notifications FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- PAYMENTS: own only
CREATE POLICY "payments_self" ON public.payments FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- TRIGGER to create a user profile in public.users on auth.users sign up
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.users (id, phone, name, email, role)
  VALUES (
    new.id,
    COALESCE(new.phone, ''),
    COALESCE(new.raw_user_meta_data->>'name', ''),
    new.email,
    'passenger'
  );
  
  -- Create associated wallet
  INSERT INTO public.wallets (user_id, balance)
  VALUES (new.id, 0.00);
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- DEBIT WALLET RPC FUNCTION
CREATE OR REPLACE FUNCTION public.debit_wallet(
  p_wallet_id UUID,
  p_amount NUMERIC,
  p_user_id UUID,
  p_note TEXT
) RETURNS VOID AS $$
DECLARE
  v_current_balance NUMERIC;
BEGIN
  -- Select and lock the wallet row
  SELECT balance INTO v_current_balance
  FROM public.wallets
  WHERE id = p_wallet_id AND user_id = p_user_id
  FOR UPDATE;
  
  IF v_current_balance IS NULL THEN
    RAISE EXCEPTION 'Wallet not found';
  END IF;
  
  IF v_current_balance < p_amount THEN
    RAISE EXCEPTION 'Insufficient balance';
  END IF;
  
  -- Update wallet balance
  UPDATE public.wallets
  SET balance = balance - p_amount,
      updated_at = NOW()
  WHERE id = p_wallet_id;
  
  -- Insert transaction
  INSERT INTO public.transactions (wallet_id, type, amount, reference_type, note, balance_after)
  VALUES (p_wallet_id, 'debit', p_amount, 'ticket', p_note, v_current_balance - p_amount);
  
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- CREDIT WALLET RPC FUNCTION
CREATE OR REPLACE FUNCTION public.credit_wallet(
  p_wallet_id UUID,
  p_amount NUMERIC,
  p_user_id UUID,
  p_note TEXT
) RETURNS VOID AS $$
DECLARE
  v_current_balance NUMERIC;
BEGIN
  -- Select and lock the wallet row
  SELECT balance INTO v_current_balance
  FROM public.wallets
  WHERE id = p_wallet_id AND user_id = p_user_id
  FOR UPDATE;
  
  IF v_current_balance IS NULL THEN
    RAISE EXCEPTION 'Wallet not found';
  END IF;
  
  -- Update wallet balance
  UPDATE public.wallets
  SET balance = balance + p_amount,
      updated_at = NOW()
  WHERE id = p_wallet_id;
  
  -- Insert transaction
  INSERT INTO public.transactions (wallet_id, type, amount, reference_type, note, balance_after)
  VALUES (p_wallet_id, 'credit', p_amount, 'topup', p_note, v_current_balance + p_amount);
  
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

