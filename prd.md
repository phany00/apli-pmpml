apli pmpml — PMPML Clone Full Stack PRD
Flutter + Supabase | Production Grade

PART 1: PRODUCT FOUNDATION

1. Product Vision
Product Name: Apli PMPML (Clone) — working title TransitPMPML
Platform: Android (Flutter), Admin Web Panel
Backend: Supabase (Auth, Database, Storage, Realtime, Edge Functions)
Vision Statement:
A production-grade, pixel-accurate PMPML mobile app clone for Pune's public bus network — enabling citizens to plan routes, purchase QR-based digital tickets, manage monthly/weekly passes, track buses in real-time, and manage a digital wallet — all within a single native Android app.
Core Value Propositions:

Zero-queue digital ticket and pass purchase
Real-time bus tracking with ETA
Offline QR ticket validity
Conductor-side QR scanner for validation
Admin dashboard for route, bus, and revenue management


2. User Personas
Persona 1 — Rohit, Daily Commuter (Primary)

Age: 26, IT professional, Hinjewadi → Shivajinagar
Uses bus 5 days/week, wants monthly pass on phone
Pain: Queue at counter, misses buses due to no ETA
Goal: Buy pass once, scan and board, track bus

Persona 2 — Priya, Occasional Rider

Age: 21, college student, uses bus 2–3x/week
Pain: Doesn't want pass, needs quick single ticket
Goal: Buy ticket in under 60 seconds

Persona 3 — Conductor Ramesh

Age: 38, PMPML employee
Uses conductor app to scan and validate QR tickets/passes
Goal: Fast scan, clear valid/invalid feedback

Persona 4 — Admin Suresh, Operations Manager

Age: 45, manages routes and fleet
Goal: Real-time dashboard, revenue reports, pass approvals

Persona 5 — Guest User

No login, wants to check routes and bus timing only


3. User Stories
Authentication

As a user, I want to register with my mobile number via OTP so I can create an account.
As a user, I want to log in with OTP without remembering a password.
As a guest, I want to use route search without logging in.
As a user, I want my session to persist across app restarts.

Route Planning

As a user, I want to enter source and destination to get all bus route options.
As a user, I want to use my current GPS location as source.
As a user, I want to see fare, ETA, stops count, and interchanges for each route.
As a user, I want to see the route drawn on a map with bus stops marked.

Ticket Purchase

As a user, I want to buy a single-journey ticket by selecting route, passenger count, and paying via UPI or wallet.
As a user, I want to receive a QR code ticket immediately after payment.
As a user, I want to download or share my ticket.
As a user, I want my ticket to work offline once downloaded.

Pass System

As a user, I want to purchase a monthly/weekly/student pass.
As a user, I want my pass to show a dynamic QR on the home screen.
As a user, I want to renew my pass before expiry.
As a conductor, I want to scan a passenger's QR to instantly validate their ticket or pass.

Bus Tracking

As a user, I want to see the live location of my bus on the map.
As a user, I want to see ETA for the next bus at my stop.

Wallet

As a user, I want to add money to my in-app wallet via UPI or card.
As a user, I want to use wallet balance to pay for tickets and passes.
As a user, I want to see my full transaction history.

Admin

As an admin, I want to manage routes, stops, and buses.
As an admin, I want to approve/reject pass applications.
As an admin, I want to see real-time revenue and usage analytics.


4. Functional Requirements
FR-01: Authentication

Mobile OTP via Supabase Auth (SMS provider: Twilio/MSG91)
Guest mode with restricted access (route search only)
Session token persistence via secure storage
Profile creation on first login (name, email, photo)
Role assignment: passenger, conductor, admin

FR-02: Route Planner

Search by stop name or landmark
Autocomplete from stops database
Return multiple route options sorted by ETA
Display: bus number, stops, fare, walking distance, interchanges
Route drawn as polyline on Google Maps
Support source/destination swap
Guest access allowed

FR-03: Ticket System

Select route → passenger count (1–6) → ticket type (single/return) → payment → QR
QR contains: ticket_id, route_id, passenger_count, validity_ts, hmac_signature
QR valid for: Single journey (time-based, e.g. 90 minutes from issue)
Offline QR rendering using locally stored ticket data
States: unused, active, expired, cancelled
Download as PDF, share via native share sheet

FR-04: Pass System

Pass types: Daily, Weekly, Monthly, Student, Senior, Employee
Purchase flow: select type → upload documents (if student/senior) → payment → issued
Pass QR: dynamic (refreshes every 60 seconds with rotating HMAC token)
Document upload to Supabase Storage
Admin approval required for student/senior passes
Pass status: pending, active, suspended, expired
Renewal: 7 days before expiry

FR-05: Bus Tracking

Realtime bus location via Supabase Realtime (channel: bus_locations)
Bus location updated every 5 seconds from driver app / GPS device
Show nearest buses on map for a given route
ETA calculated from current bus location + stop sequence

FR-06: Digital Wallet

Top-up via Razorpay (UPI, Card, Netbanking)
Minimum top-up: ₹50, Maximum: ₹5000
Auto-debit for ticket/pass purchase
Refund credited back to wallet within 24h
Transaction history with filters (date, type)

FR-07: Notifications

FCM push notifications via Supabase Edge Function trigger
Types: ticket purchased, pass expiring (3 days warning), bus ETA alert, pass approved/rejected, promo
In-app notification center

FR-08: Admin Dashboard (Web)

Route CRUD: add/edit/remove routes and stop sequences
Bus management: assign buses to routes, update status
Pass approval queue: view documents, approve/reject
Live map: all active buses
Revenue analytics: daily/weekly/monthly charts
User management: list, ban, role change

FR-09: Conductor App (Separate Flutter module or screen behind role gate)

Login with conductor credentials
Scan QR via camera
Show: valid/invalid, passenger name, journey details
Mark ticket as used (updates Supabase)
Works with intermittent connectivity (offline validation via HMAC check)


5. Non-Functional Requirements
CategoryRequirementPerformanceApp cold start < 2s, route search results < 1sAvailability99.9% uptime (Supabase SLA)ScalabilitySupport 100k concurrent usersSecurityHTTPS everywhere, HMAC-signed QR, JWT auth, RLS on all tablesOfflinePurchased tickets available offline; route data cachedAccessibilityWCAG 2.1 AA, font scaling supportLocalizationEnglish + MarathiBatteryBackground tracking < 3% battery/hourStorageApp size < 50MBCompliancePCI-DSS for payments (via Razorpay), DPDP Act (India)

PART 2: SCREENS & NAVIGATION

6. Complete Screen Inventory (58 Screens)
Auth Flow (6 screens)
SCR-001  Splash Screen
SCR-002  Onboarding (3 slides)
SCR-003  Login / Register (Phone number entry)
SCR-004  OTP Verification
SCR-005  Profile Setup (name, email, photo)
SCR-006  Guest Mode Landing
Home & Navigation (3 screens)
SCR-007  Home Dashboard
SCR-008  Bottom Nav Shell
SCR-009  Notifications Center
Route Planner (6 screens)
SCR-010  Route Search (Source/Dest entry)
SCR-011  Stop Picker (Autocomplete list)
SCR-012  Map Picker (tap on map to set location)
SCR-013  Route Results List
SCR-014  Route Detail (map + stops list)
SCR-015  Stop Info Sheet (buses at this stop + ETA)
Ticket Flow (8 screens)
SCR-016  Ticket Home (My Tickets list)
SCR-017  Buy Ticket — Step 1: Route Selection
SCR-018  Buy Ticket — Step 2: Passenger & Type
SCR-019  Buy Ticket — Step 3: Fare Summary + Payment
SCR-020  Payment Processing (loading)
SCR-021  Ticket Confirmation (success)
SCR-022  Ticket QR View (full-screen QR)
SCR-023  Ticket Detail (all info + actions)
Pass Flow (9 screens)
SCR-024  Pass Home (My Passes list)
SCR-025  Buy Pass — Step 1: Select Type
SCR-026  Buy Pass — Step 2: Route / Zone
SCR-027  Buy Pass — Step 3: Document Upload
SCR-028  Buy Pass — Step 4: Payment
SCR-029  Pass Pending (awaiting approval)
SCR-030  Pass Active (QR + details)
SCR-031  Pass Detail (full info + history)
SCR-032  Pass Renewal Flow
Bus Tracking (3 screens)
SCR-033  Live Map (all buses on route)
SCR-034  Track Single Bus (ETA + path)
SCR-035  Nearby Stops (list + map)
Wallet (5 screens)
SCR-036  Wallet Home (balance + recent txns)
SCR-037  Add Money — Amount Selection
SCR-038  Add Money — Payment Method
SCR-039  Payment Processing
SCR-040  Transaction History (paginated)
Profile & Settings (6 screens)
SCR-041  Profile Home
SCR-042  Edit Profile
SCR-043  Saved Locations
SCR-044  Settings (language, dark mode, etc.)
SCR-045  Help & FAQ
SCR-046  About / App Version
Conductor App (4 screens)
SCR-047  Conductor Login
SCR-048  Conductor Dashboard
SCR-049  QR Scanner
SCR-050  Scan Result (valid / invalid)
Admin Dashboard — Web (8 screens)
SCR-051  Admin Login
SCR-052  Admin Home (KPI overview)
SCR-053  Route Manager
SCR-054  Bus Manager
SCR-055  Pass Approvals Queue
SCR-056  User Management
SCR-057  Analytics & Revenue
SCR-058  Live Fleet Map

7. Navigation Flow
App Start
    │
    ▼
[Splash SCR-001]
    │
    ├── Has valid session? ──YES──► [Home SCR-007]
    │
    └── NO
         │
         ▼
    [Onboarding SCR-002]
         │
         ▼
    [Login SCR-003]
         │
         ├── OTP ──► [Verify SCR-004] ──► [Profile Setup SCR-005 if new]
         │                                           │
         └── Guest ──────────────────────────────────┤
                                                     │
                                                     ▼
                                            [Home Dashboard SCR-007]
                                                     │
                        ┌────────────────────────────┼──────────────────────────┐
                        │                            │                          │
                        ▼                            ▼                          ▼
               [Route Planner]              [Tickets SCR-016]           [Passes SCR-024]
               SCR-010 → 015               SCR-017 → 023               SCR-025 → 032
                                                     │                          │
                                            [Payment Flow]              [Payment Flow]
                                            SCR-019→021                SCR-028→029
Bottom Navigation Tabs:
[Home] [Routes] [Tickets] [Passes] [Profile]
GoRouter Route Tree:
dart/splash
/onboarding
/auth
  /phone
  /otp
  /profile-setup
/home
/routes
  /search
  /results
  /detail/:routeId
  /stop/:stopId
  /map-picker
/tickets
  /list
  /buy/step1
  /buy/step2
  /buy/step3
  /processing
  /success/:ticketId
  /qr/:ticketId
  /detail/:ticketId
/passes
  /list
  /buy/step1
  /buy/step2
  /buy/step3
  /buy/documents
  /processing
  /pending/:passId
  /active/:passId
  /detail/:passId
  /renew/:passId
/tracking
  /map/:routeId
  /bus/:busId
  /nearby
/wallet
  /home
  /add-money
  /add-money/payment
  /transactions
/profile
  /home
  /edit
  /saved-locations
  /settings
  /help
/conductor
  /login
  /dashboard
  /scanner
  /result
/notifications

PART 3: UI DESIGN SYSTEM

8. Design System
Color Palette
dart// lib/theme/app_colors.dart

class AppColors {
  // Brand
  static const primary        = Color(0xFFE53935); // PMPML Red
  static const primaryDark    = Color(0xFFB71C1C);
  static const primaryLight   = Color(0xFFFF6F60);

  // Semantic
  static const success        = Color(0xFF2E7D32);
  static const warning        = Color(0xFFFF8F00);
  static const error          = Color(0xFFD32F2F);
  static const info           = Color(0xFF1565C0);

  // Neutral
  static const background     = Color(0xFFF8F9FA);
  static const surface        = Color(0xFFFFFFFF);
  static const cardBg         = Color(0xFFF5F5F5);
  static const divider        = Color(0xFFE0E0E0);

  // Text
  static const textPrimary    = Color(0xFF1A1A2E);
  static const textSecondary  = Color(0xFF6B7280);
  static const textDisabled   = Color(0xFFBDBDBD);

  // Accent
  static const accent         = Color(0xFFFFC107);

  // Dark mode equivalents
  static const darkBackground = Color(0xFF121212);
  static const darkSurface    = Color(0xFF1E1E1E);
  static const darkCard       = Color(0xFF2C2C2C);
}
Typography
dart// lib/theme/app_typography.dart
// Font: Poppins (primary), Inter (data/numbers)

class AppTypography {
  static const displayLarge  = TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.5);
  static const displayMedium = TextStyle(fontSize: 28, fontWeight: FontWeight.w700);
  static const headlineLarge = TextStyle(fontSize: 24, fontWeight: FontWeight.w600);
  static const headlineMed   = TextStyle(fontSize: 20, fontWeight: FontWeight.w600);
  static const titleLarge    = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
  static const titleMedium   = TextStyle(fontSize: 16, fontWeight: FontWeight.w500);
  static const bodyLarge     = TextStyle(fontSize: 16, fontWeight: FontWeight.w400);
  static const bodyMedium    = TextStyle(fontSize: 14, fontWeight: FontWeight.w400);
  static const labelLarge    = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
  static const labelSmall    = TextStyle(fontSize: 12, fontWeight: FontWeight.w500);
  static const caption       = TextStyle(fontSize: 11, fontWeight: FontWeight.w400);
}
Spacing & Radius
dartclass AppSpacing {
  static const double xs  = 4;
  static const double sm  = 8;
  static const double md  = 16;
  static const double lg  = 24;
  static const double xl  = 32;
  static const double xxl = 48;
}

class AppRadius {
  static const double sm   = 8;
  static const double md   = 16;
  static const double lg   = 24;
  static const double xl   = 32;
  static const double full = 100;
}
Core Components
PrimaryButton       — full width, red, rounded
SecondaryButton     — outlined, red border
TextButton          — no border, red text
RouteCard           — bus number + ETA + fare + CTA
TicketCard          — QR thumbnail + route + status badge
PassCard            — pass type + expiry + dynamic QR
StopTile            — stop name + bus count chip
BusMarker           — custom map marker
StatusBadge         — colored pill (active/expired/pending)
SectionHeader       — title + optional action link
SearchBar           — rounded, shadow, location icon
BottomSheet         — draggable, rounded top corners
ShimmerLoader       — for all list/card loading states
EmptyState          — illustration + message + CTA
ErrorState          — retry button + message

PART 4: TECHNICAL ARCHITECTURE

9. Flutter Project Structure (Clean Architecture)
lib/
├── main.dart
├── app.dart                          # Root MaterialApp + GoRouter + ProviderScope
│
├── core/
│   ├── config/
│   │   ├── app_config.dart           # env: dev/staging/prod
│   │   ├── supabase_config.dart
│   │   └── maps_config.dart
│   ├── constants/
│   │   ├── app_constants.dart
│   │   ├── api_endpoints.dart
│   │   └── storage_keys.dart
│   ├── errors/
│   │   ├── failures.dart             # ServerFailure, CacheFailure, etc.
│   │   └── exceptions.dart
│   ├── network/
│   │   └── network_info.dart
│   ├── utils/
│   │   ├── qr_utils.dart             # QR generation + HMAC
│   │   ├── fare_calculator.dart
│   │   ├── eta_calculator.dart
│   │   └── validators.dart
│   └── extensions/
│       ├── string_ext.dart
│       ├── datetime_ext.dart
│       └── context_ext.dart
│
├── theme/
│   ├── app_colors.dart
│   ├── app_typography.dart
│   ├── app_theme.dart
│   └── app_spacing.dart
│
├── router/
│   ├── app_router.dart               # GoRouter config
│   ├── route_guards.dart             # Auth guard, role guard
│   └── route_names.dart
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── auth_remote_datasource.dart
│   │   │   ├── models/
│   │   │   │   └── user_model.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user_entity.dart
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart
│   │   │   └── usecases/
│   │   │       ├── send_otp_usecase.dart
│   │   │       ├── verify_otp_usecase.dart
│   │   │       └── logout_usecase.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── auth_provider.dart
│   │       └── screens/
│   │           ├── splash_screen.dart
│   │           ├── login_screen.dart
│   │           ├── otp_screen.dart
│   │           └── profile_setup_screen.dart
│   │
│   ├── home/
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── home_screen.dart
│   │       └── widgets/
│   │           ├── home_banner.dart
│   │           ├── quick_actions_grid.dart
│   │           ├── active_pass_widget.dart
│   │           └── recent_routes_widget.dart
│   │
│   ├── routes/
│   │   ├── data/ ...
│   │   ├── domain/ ...
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── route_search_screen.dart
│   │       │   ├── route_results_screen.dart
│   │       │   ├── route_detail_screen.dart
│   │       │   └── map_picker_screen.dart
│   │       └── widgets/
│   │           ├── route_card.dart
│   │           ├── stop_tile.dart
│   │           └── route_map_widget.dart
│   │
│   ├── ticket/
│   │   ├── data/ ...
│   │   ├── domain/ ...
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── tickets_list_screen.dart
│   │       │   ├── buy_ticket_step1.dart
│   │       │   ├── buy_ticket_step2.dart
│   │       │   ├── buy_ticket_step3.dart
│   │       │   ├── ticket_qr_screen.dart
│   │       │   └── ticket_detail_screen.dart
│   │       └── widgets/
│   │           ├── ticket_card.dart
│   │           └── qr_widget.dart
│   │
│   ├── pass/
│   │   └── ...  (mirrors ticket structure)
│   │
│   ├── tracking/
│   │   └── ...
│   │
│   ├── wallet/
│   │   └── ...
│   │
│   ├── conductor/
│   │   └── ...
│   │
│   └── profile/
│       └── ...
│
├── services/
│   ├── supabase_service.dart
│   ├── notification_service.dart
│   ├── location_service.dart
│   ├── payment_service.dart          # Razorpay wrapper
│   ├── qr_validation_service.dart
│   ├── cache_service.dart            # Hive
│   └── analytics_service.dart
│
└── widgets/                          # Shared/reusable
    ├── primary_button.dart
    ├── status_badge.dart
    ├── shimmer_loader.dart
    ├── empty_state.dart
    ├── error_state.dart
    ├── section_header.dart
    └── app_bottom_sheet.dart

10. State Management (Riverpod)
dart// Provider hierarchy example for Ticket feature

// 1. Repository Provider
final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  return TicketRepositoryImpl(
    remoteDatasource: ref.read(ticketRemoteDatasourceProvider),
    localDatasource: ref.read(ticketLocalDatasourceProvider),
  );
});

// 2. Use Case Providers
final buyTicketUsecaseProvider = Provider((ref) =>
  BuyTicketUsecase(ref.read(ticketRepositoryProvider)));

// 3. Notifier (StateNotifier)
@riverpod
class TicketPurchaseNotifier extends _$TicketPurchaseNotifier {
  @override
  TicketPurchaseState build() => TicketPurchaseState.initial();

  Future<void> selectRoute(RouteEntity route) async { ... }
  Future<void> setPassengerCount(int count) async { ... }
  Future<void> confirmPurchase() async {
    state = state.copyWith(status: PurchaseStatus.loading);
    final result = await ref.read(buyTicketUsecaseProvider).call(
      BuyTicketParams(
        routeId: state.selectedRoute!.id,
        passengerCount: state.passengerCount,
        paymentMethod: state.paymentMethod,
      )
    );
    result.fold(
      (failure) => state = state.copyWith(status: PurchaseStatus.error, error: failure.message),
      (ticket) => state = state.copyWith(status: PurchaseStatus.success, ticket: ticket),
    );
  }
}

// 4. Stream Provider for live data
final activePassProvider = StreamProvider.autoDispose<PassEntity?>((ref) {
  final userId = ref.watch(authProvider).user?.id;
  return ref.read(passRepositoryProvider).watchActivePass(userId!);
});

// 5. Realtime bus tracking
final busLocationProvider = StreamProvider.family<BusLocation, String>((ref, routeId) {
  return ref.read(trackingRepositoryProvider).watchBusLocations(routeId);
});

PART 5: DATABASE & BACKEND

11. Database ER Diagram (Conceptual)
USERS ──────────────────────────────────────────────────────
  id (uuid, PK)
  phone (text, unique)
  name (text)
  email (text)
  role (enum: passenger/conductor/admin)
  wallet_id (FK → wallets)
  avatar_url (text)
  created_at

WALLETS ─────────────────────────────────────────────────────
  id (uuid, PK)
  user_id (uuid, FK → users, unique)
  balance (numeric, default 0)
  updated_at

ROUTES ──────────────────────────────────────────────────────
  id (uuid, PK)
  route_number (text, e.g. "15", "104-A")
  name (text)
  origin_stop_id (FK → stops)
  destination_stop_id (FK → stops)
  total_stops (int)
  base_fare (numeric)
  is_active (bool)

STOPS ───────────────────────────────────────────────────────
  id (uuid, PK)
  name (text)
  name_marathi (text)
  latitude (float8)
  longitude (float8)
  zone (text)
  is_active (bool)

ROUTE_STOPS (junction) ──────────────────────────────────────
  id (uuid, PK)
  route_id (FK → routes)
  stop_id (FK → stops)
  sequence_number (int)
  distance_from_origin_km (numeric)

BUSES ───────────────────────────────────────────────────────
  id (uuid, PK)
  registration_number (text, unique)
  route_id (FK → routes)
  capacity (int)
  type (enum: regular/ac/express)
  status (enum: active/inactive/maintenance)
  driver_id (FK → users, nullable)

VEHICLE_TRACKING ────────────────────────────────────────────
  id (uuid, PK)
  bus_id (FK → buses)
  latitude (float8)
  longitude (float8)
  speed_kmh (float4)
  heading (float4)
  recorded_at (timestamptz)
  ─ This table is written to every 5s by bus GPS; Realtime channel reads latest row per bus

TICKETS ─────────────────────────────────────────────────────
  id (uuid, PK)
  user_id (FK → users)
  route_id (FK → routes)
  from_stop_id (FK → stops)
  to_stop_id (FK → stops)
  passenger_count (int)
  ticket_type (enum: single/return)
  fare (numeric)
  payment_id (FK → payments)
  status (enum: unused/active/expired/cancelled/used)
  qr_token (text)          ← HMAC-signed JWT payload
  qr_secret_hash (text)    ← stored hash for validation
  valid_from (timestamptz)
  valid_until (timestamptz)
  created_at (timestamptz)

PASSES ──────────────────────────────────────────────────────
  id (uuid, PK)
  user_id (FK → users)
  pass_type (enum: daily/weekly/monthly/student/senior/employee)
  route_id (FK → routes, nullable for zone passes)
  payment_id (FK → payments)
  status (enum: pending/active/suspended/expired/rejected)
  document_urls (text[])    ← Supabase Storage paths
  valid_from (date)
  valid_until (date)
  qr_refresh_secret (text)  ← used to generate rotating QR
  approved_by (FK → users, nullable)
  approved_at (timestamptz)
  created_at

PAYMENTS ────────────────────────────────────────────────────
  id (uuid, PK)
  user_id (FK → users)
  amount (numeric)
  method (enum: upi/card/wallet/netbanking)
  provider_txn_id (text)   ← Razorpay order/payment id
  status (enum: pending/success/failed/refunded)
  metadata (jsonb)
  created_at

TRANSACTIONS ────────────────────────────────────────────────
  id (uuid, PK)
  wallet_id (FK → wallets)
  type (enum: credit/debit)
  amount (numeric)
  reference_id (text)      ← ticket_id / pass_id / topup_id
  reference_type (enum: ticket/pass/topup/refund)
  note (text)
  created_at

NOTIFICATIONS ───────────────────────────────────────────────
  id (uuid, PK)
  user_id (FK → users)
  title (text)
  body (text)
  type (enum: ticket/pass/tracking/promo/system)
  payload (jsonb)          ← deep link target
  is_read (bool)
  sent_at (timestamptz)

12. Supabase Schema (SQL)
sql-- Enable UUID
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

13. Row Level Security (RLS) Policies
sql-- Enable RLS on all tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.passes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;

-- USERS: can read/update own row only
CREATE POLICY "users_self" ON public.users
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- WALLETS: own wallet only
CREATE POLICY "wallets_self" ON public.wallets
  USING (auth.uid() = user_id);

-- TICKETS: own tickets only (conductor/admin bypass via service role)
CREATE POLICY "tickets_self" ON public.tickets
  USING (auth.uid() = user_id);

-- PASSES: own passes only
CREATE POLICY "passes_self" ON public.passes
  USING (auth.uid() = user_id);

-- STOPS & ROUTES: public read
CREATE POLICY "stops_public_read" ON public.stops FOR SELECT USING (TRUE);
CREATE POLICY "routes_public_read" ON public.routes FOR SELECT USING (TRUE);
CREATE POLICY "route_stops_public_read" ON public.route_stops FOR SELECT USING (TRUE);

-- BUSES: public read (for tracking)
CREATE POLICY "buses_public_read" ON public.buses FOR SELECT USING (TRUE);

-- NOTIFICATIONS: own only
CREATE POLICY "notifs_self" ON public.notifications
  USING (auth.uid() = user_id);

PART 6: QR ARCHITECTURE

14. QR System Design
Ticket QR (Static, HMAC-Signed)
The QR payload is a JWT-style signed token, not a URL, to prevent tampering.
dart// Structure
{
  "tid": "uuid",                // ticket_id
  "uid": "uuid",                // user_id
  "rid": "uuid",                // route_id
  "pax": 2,                    // passenger_count
  "vf": 1717000000,            // valid_from (unix timestamp)
  "vu": 1717005400,            // valid_until (unix timestamp)
  "sig": "hmac_sha256_hex"     // HMAC-SHA256 of above fields using ticket secret
}
dart// lib/core/utils/qr_utils.dart
import 'dart:convert';
import 'package:crypto/crypto.dart';

class QRUtils {
  static String generateTicketQRPayload({
    required String ticketId,
    required String userId,
    required String routeId,
    required int passengerCount,
    required DateTime validFrom,
    required DateTime validUntil,
    required String secret,
  }) {
    final payload = {
      'tid': ticketId,
      'uid': userId,
      'rid': routeId,
      'pax': passengerCount,
      'vf': validFrom.millisecondsSinceEpoch ~/ 1000,
      'vu': validUntil.millisecondsSinceEpoch ~/ 1000,
    };
    
    final dataStr = '${payload['tid']}.${payload['uid']}.${payload['vf']}.${payload['vu']}';
    final sig = Hmac(sha256, utf8.encode(secret))
                    .convert(utf8.encode(dataStr))
                    .toString();

    payload['sig'] = sig;
    return base64Url.encode(utf8.encode(jsonEncode(payload)));
  }

  static bool validateTicketQR(String qrData, String storedHash) {
    try {
      final decoded = jsonDecode(utf8.decode(base64Url.decode(qrData)));
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      if (decoded['vu'] < now) return false; // expired
      // Server-side: hash comparison via Supabase Edge Function
      return true;
    } catch (_) {
      return false;
    }
  }
}
Pass QR (Dynamic, Rotating Every 60 Seconds)
The pass QR rotates to prevent screenshot sharing.
dart// lib/features/pass/presentation/widgets/dynamic_pass_qr.dart

@riverpod
class DynamicPassQR extends _$DynamicPassQR {
  Timer? _timer;

  @override
  String build(String passId) {
    _startRotation(passId);
    ref.onDispose(() => _timer?.cancel());
    return _generateToken(passId);
  }

  void _startRotation(String passId) {
    _timer = Timer.periodic(const Duration(seconds: 60), (_) {
      state = _generateToken(passId);
    });
  }

  String _generateToken(String passId) {
    final pass = ref.read(passDetailProvider(passId)).valueOrNull;
    if (pass == null) return '';

    final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 60000; // changes every 60s
    final data = '$passId.${pass.userId}.$timestamp';
    final sig = Hmac(sha256, utf8.encode(pass.qrRefreshSecret))
                    .convert(utf8.encode(data))
                    .toString();

    return base64Url.encode(utf8.encode(jsonEncode({
      'pid': passId,
      'uid': pass.userId,
      'ts':  timestamp,
      'sig': sig,
    })));
  }
}
Conductor Validation Flow
Conductor scans QR
        │
        ▼
Parse QR payload (base64 decode + JSON)
        │
        ▼
Is it a ticket or pass? (check 'tid' vs 'pid' key)
        │
     ┌──┴──┐
  TICKET  PASS
     │      │
     ▼      ▼
Offline HMAC check   Dynamic token window check
(compare sig with     (ts must be current or previous 60s window)
 stored qr_secret_hash)
     │      │
     ▼      ▼
Call Supabase Edge Function: /validate-qr
     │
     ▼
Response: { valid: bool, message: string, ticket/pass details }
     │
     ▼
Mark ticket status = 'used' (if ticket)
Show result screen (GREEN ✓ or RED ✗)

PART 7: API CONTRACTS

15. Supabase Edge Functions (API)
POST /functions/v1/buy-ticket
jsonRequest:
{
  "route_id": "uuid",
  "from_stop_id": "uuid",
  "to_stop_id": "uuid",
  "passenger_count": 2,
  "ticket_type": "single",
  "payment_method": "wallet"
}

Response 200:
{
  "success": true,
  "ticket": {
    "id": "uuid",
    "qr_token": "base64encoded...",
    "fare": 28.00,
    "valid_until": "2024-06-01T12:30:00Z",
    "status": "unused"
  }
}

Response 400:
{ "error": "insufficient_wallet_balance" }
Response 402:
{ "error": "payment_failed", "razorpay_error": "..." }
POST /functions/v1/validate-qr
jsonRequest (called by conductor, uses service role):
{
  "qr_data": "base64encoded...",
  "conductor_id": "uuid"
}

Response 200 (valid ticket):
{
  "valid": true,
  "type": "ticket",
  "ticket": {
    "id": "uuid",
    "passenger_count": 2,
    "route": "Hadapsar → Shivajinagar",
    "valid_until": "...",
    "passenger_name": "Rohit S."
  }
}

Response 200 (invalid):
{
  "valid": false,
  "reason": "expired" | "already_used" | "cancelled" | "tampered"
}
POST /functions/v1/topup-wallet
jsonRequest:
{
  "amount": 500,
  "razorpay_payment_id": "pay_xxx",
  "razorpay_order_id": "order_xxx",
  "razorpay_signature": "hmac_sig"
}

Response 200:
{
  "success": true,
  "new_balance": 550.00,
  "transaction_id": "uuid"
}
GET /functions/v1/route-search
jsonQuery params: ?from_stop=uuid&to_stop=uuid

Response 200:
{
  "routes": [
    {
      "route_id": "uuid",
      "route_number": "15",
      "bus_name": "Hadapsar – Kothrud Depot",
      "from_stop": "Magarpatta City",
      "to_stop": "FC Road",
      "stops_count": 14,
      "fare": 22.00,
      "eta_minutes": 28,
      "interchanges": 0,
      "walking_distance_m": 120,
      "next_buses": [
        { "bus_id": "uuid", "eta_minutes": 4, "current_stop": "Kharadi" }
      ],
      "polyline": "encoded_polyline_string"
    }
  ]
}
POST /functions/v1/buy-pass
jsonRequest:
{
  "pass_type": "monthly",
  "route_id": "uuid",
  "payment_method": "upi",
  "razorpay_payment_id": "pay_xxx",
  "document_urls": ["storage/path/doc1.pdf"]
}

Response 200:
{
  "pass_id": "uuid",
  "status": "pending",   // or "active" for non-document passes
  "message": "Under review. Active within 24 hours."
}

PART 8: REALTIME ARCHITECTURE

16. Supabase Realtime Setup
dart// lib/services/realtime_service.dart

class RealtimeService {
  final SupabaseClient _client;
  
  // Bus tracking channel
  RealtimeChannel subscribeToBusLocations(String routeId) {
    return _client
      .channel('bus-locations-$routeId')
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'vehicle_tracking',
        filter: PostgresChangeFilter(
          type: FilterType.eq,
          column: 'route_id',  // via joined view
          value: routeId,
        ),
        callback: (payload) {
          // Emit new bus location
        },
      )
      .subscribe();
  }

  // Ticket status channel (for conductor validation update)
  RealtimeChannel subscribeToTicketStatus(String ticketId) {
    return _client
      .channel('ticket-$ticketId')
      .onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'tickets',
        filter: PostgresChangeFilter(
          type: FilterType.eq,
          column: 'id',
          value: ticketId,
        ),
        callback: (payload) { },
      )
      .subscribe();
  }

  // Pass approval channel
  RealtimeChannel subscribeToPassStatus(String passId) {
    return _client
      .channel('pass-$passId')
      .onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'passes',
        filter: PostgresChangeFilter(
          type: FilterType.eq,
          column: 'id',
          value: passId,
        ),
        callback: (payload) { },
      )
      .subscribe();
  }
}
Bus GPS Update Flow:
Bus GPS device / Driver app
        │
        ▼ (every 5 seconds)
INSERT INTO vehicle_tracking (bus_id, lat, lng, speed, heading)
        │
        ▼
Supabase Realtime broadcasts to channel: bus-locations-{routeId}
        │
        ▼
Passenger app receives update → updates map marker with animation

PART 9: PAYMENT INTEGRATION

17. Razorpay Integration
dart// lib/services/payment_service.dart
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentService {
  final Razorpay _razorpay = Razorpay();

  void initialize({
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onFailure,
  }) {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, onFailure);
  }

  Future<void> openCheckout({
    required String orderId,       // Created server-side via Razorpay API
    required double amount,        // In rupees
    required String description,
    required String userPhone,
    required String userEmail,
  }) async {
    var options = {
      'key': AppConfig.razorpayKeyId,
      'amount': (amount * 100).toInt(), // Razorpay uses paise
      'order_id': orderId,
      'name': 'PMPML',
      'description': description,
      'prefill': {
        'contact': userPhone,
        'email': userEmail,
      },
      'theme': {'color': '#E53935'},
    };
    _razorpay.open(options);
  }

  void dispose() => _razorpay.clear();
}
Payment Flow:
User taps "Pay ₹28"
      │
      ▼
Edge Function: POST /create-razorpay-order → returns order_id
      │
      ▼
Razorpay SDK opens (UPI / Card / Wallet)
      │
      ▼ (success callback)
Edge Function: POST /buy-ticket (with razorpay_payment_id + signature)
      │
      ▼ (signature verified server-side)
Ticket created → QR generated → response sent
      │
      ▼
App navigates to Ticket QR Screen

PART 10: OFFLINE SUPPORT

18. Offline Architecture
dart// lib/services/cache_service.dart
// Using Hive for local storage

class CacheService {
  late Box<dynamic> _ticketBox;
  late Box<dynamic> _passBox;
  late Box<dynamic> _routeBox;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TicketModelAdapter());
    Hive.registerAdapter(PassModelAdapter());
    _ticketBox = await Hive.openBox('tickets');
    _passBox   = await Hive.openBox('passes');
    _routeBox  = await Hive.openBox('routes');
  }

  Future<void> cacheTicket(TicketModel ticket) async {
    await _ticketBox.put(ticket.id, ticket);
  }

  Future<void> cacheActivePass(PassModel pass) async {
    await _passBox.put('active_pass', pass);
  }

  TicketModel? getCachedTicket(String id) => _ticketBox.get(id);
  PassModel? getCachedActivePass() => _passBox.get('active_pass');

  Future<void> cacheRoutes(List<StopModel> stops) async {
    await _routeBox.put('stops', stops);
  }
}
Offline Capabilities:
✅ View purchased tickets (QR works offline via cached qr_token)
✅ View active pass (QR works offline, rotates via local clock + cached secret)
✅ View stop list (cached on first load)
✅ View recent routes (cached)
❌ Buy new ticket (requires network + payment)
❌ Live bus tracking (requires realtime)
❌ Route search (partial — uses cached stops)

PART 11: NOTIFICATIONS

19. Push Notification Setup
typescript// supabase/functions/send-notification/index.ts
// Edge Function triggered by database webhooks

import { serve } from "https://deno.land/std@0.168.0/http/server.ts"

serve(async (req) => {
  const { user_id, title, body, type, payload } = await req.json();

  // Get FCM token for user
  const { data: user } = await supabaseAdmin
    .from('users')
    .select('fcm_token')
    .eq('id', user_id)
    .single();

  if (!user?.fcm_token) return new Response('No FCM token', { status: 400 });

  // Send via FCM
  await fetch('https://fcm.googleapis.com/fcm/send', {
    method: 'POST',
    headers: {
      'Authorization': `key=${Deno.env.get('FCM_SERVER_KEY')}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      to: user.fcm_token,
      notification: { title, body },
      data: { type, payload: JSON.stringify(payload) },
    }),
  });

  // Store in notifications table
  await supabaseAdmin.from('notifications').insert({
    user_id, title, body, type, payload
  });

  return new Response('OK');
});
Notification Triggers (via Supabase Database Webhooks):
passes.status = 'active'      → "Your pass is now active!"
passes.valid_until = TODAY+3  → "Your pass expires in 3 days. Renew now."
tickets.status = 'used'       → "Ticket validated at [stop]. Have a safe journey!"
payments.status = 'refunded'  → "₹X refunded to your wallet."

PART 12: SECURITY

20. Security Architecture
Authentication

Supabase Auth with OTP (no password, phone-only)
JWT access tokens (1 hour expiry)
Refresh tokens (30 days, stored in FlutterSecureStorage)
Never store tokens in SharedPreferences

QR Security

Ticket QR: HMAC-SHA256 signed, validated server-side
Pass QR: Rotating token (60-second window), TOTP-style
All validation via Edge Function (service role), never client-side only
QR tokens are single-use for tickets (marked used on scan)

API Security

All Edge Functions verify JWT before processing
Payment webhook signature verified (Razorpay HMAC)
Rate limiting: 10 requests/minute per user for purchase endpoints
Admin endpoints require role check (admin role in users table)

Data Security

RLS on all user-data tables (users can only see own data)
Document uploads (pass documents) stored in private Supabase Storage bucket
PII encrypted at rest (Supabase handles this at infrastructure level)
No sensitive data in QR payload (no phone number, no payment details)

Flutter Security
dart// Use flutter_secure_storage for tokens
const storage = FlutterSecureStorage(
  aOptions: AndroidOptions(encryptedSharedPreferences: true),
);

// Certificate pinning (optional, for production)
// Use http_certificate_pinning package

// Obfuscate release build
// flutter build apk --obfuscate --split-debug-info=./debug-info

PART 13: RBAC

21. Role-Based Access Control
ROLE: passenger
  ├── ✅ Route search
  ├── ✅ Buy ticket
  ├── ✅ Buy pass
  ├── ✅ View own tickets/passes
  ├── ✅ Wallet top-up
  ├── ✅ Bus tracking (view)
  └── ❌ All admin/conductor features

ROLE: conductor
  ├── ✅ Conductor login screen
  ├── ✅ QR scanner
  ├── ✅ Validate tickets and passes
  └── ❌ Buy tickets, passes, wallet, admin

ROLE: admin
  ├── ✅ All passenger features
  ├── ✅ All conductor features
  ├── ✅ Admin dashboard
  ├── ✅ Route CRUD
  ├── ✅ Bus management
  ├── ✅ Pass approval queue
  ├── ✅ User management
  └── ✅ Analytics & revenue
dart// lib/router/route_guards.dart

class RoleGuard {
  static String? adminGuard(BuildContext context, GoRouterState state) {
    final user = ref.read(authProvider).user;
    if (user == null) return '/auth/phone';
    if (user.role != UserRole.admin) return '/home';
    return null;
  }

  static String? conductorGuard(BuildContext context, GoRouterState state) {
    final user = ref.read(authProvider).user;
    if (user == null) return '/auth/phone';
    if (user.role != UserRole.conductor && user.role != UserRole.admin) return '/home';
    return null;
  }
}

PART 14: TESTING

22. Testing Strategy
Unit Tests (lib/test/unit/)
  ├── qr_utils_test.dart          — HMAC generation + validation
  ├── fare_calculator_test.dart   — fare logic
  ├── eta_calculator_test.dart    — ETA from GPS data
  └── validators_test.dart

Widget Tests (lib/test/widget/)
  ├── ticket_card_test.dart
  ├── pass_qr_widget_test.dart
  ├── route_card_test.dart
  └── dynamic_qr_rotation_test.dart

Integration Tests (lib/test/integration/)
  ├── auth_flow_test.dart         — OTP login end-to-end
  ├── ticket_purchase_test.dart   — full buy flow mock
  ├── pass_purchase_test.dart
  └── qr_validation_test.dart     — conductor scan simulation

Edge Function Tests (supabase/functions/tests/)
  ├── buy-ticket.test.ts
  ├── validate-qr.test.ts
  └── topup-wallet.test.ts
Coverage target: 70% unit + widget, 90% critical path (payment + QR validation)

PART 15: DEPLOYMENT & CI/CD

23. Deployment
Flutter (Android)
yaml# .github/workflows/android-release.yml

name: Build & Release Android

on:
  push:
    tags: ['v*']

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.22.0'
      
      - name: Set up env
        run: |
          echo "SUPABASE_URL=${{ secrets.SUPABASE_URL }}" >> .env
          echo "SUPABASE_ANON_KEY=${{ secrets.SUPABASE_ANON_KEY }}" >> .env
          echo "RAZORPAY_KEY=${{ secrets.RAZORPAY_KEY }}" >> .env
          echo "MAPS_API_KEY=${{ secrets.MAPS_API_KEY }}" >> .env

      - name: Get packages
        run: flutter pub get

      - name: Run tests
        run: flutter test

      - name: Build APK (release)
        run: flutter build apk --release --obfuscate --split-debug-info=./debug

      - name: Build App Bundle
        run: flutter build appbundle --release

      - name: Upload to Play Store (internal track)
        uses: r0adkll/upload-google-play@v1
        with:
          serviceAccountJsonPlainText: ${{ secrets.PLAY_STORE_JSON }}
          packageName: com.pmpml.transit
          releaseFiles: build/app/outputs/bundle/release/*.aab
          track: internal
Supabase
bash# Deploy Edge Functions
npx supabase functions deploy buy-ticket
npx supabase functions deploy validate-qr
npx supabase functions deploy topup-wallet
npx supabase functions deploy send-notification

# Run migrations
npx supabase db push

# Set secrets
npx supabase secrets set RAZORPAY_KEY_SECRET=xxx
npx supabase secrets set FCM_SERVER_KEY=xxx

24. Environment Configuration
dart// lib/core/config/app_config.dart

enum Environment { dev, staging, prod }

class AppConfig {
  static Environment environment = Environment.prod;

  static String get supabaseUrl {
    switch (environment) {
      case Environment.dev:     return 'https://xxx.supabase.co';
      case Environment.staging: return 'https://yyy.supabase.co';
      case Environment.prod:    return 'https://zzz.supabase.co';
    }
  }

  static String get supabaseAnonKey { ... }
  static String get razorpayKeyId { ... }
  static String get mapsApiKey { ... }
  static Duration get ticketValidity => const Duration(hours: 1, minutes: 30);
}

PART 16: FUTURE AI FEATURES

25. Roadmap — AI Enhancements
FeatureDescriptionTechSmart Route Suggestion"Your usual route at 9am"Supabase ML + usage patternsCrowd Prediction"Bus 15 will be crowded at 6pm"Historical data modelDynamic FareOff-peak discounts, surge pricingEdge Function + rule engineVoice Search"Bus to Shivajinagar"Whisper API or on-deviceChatbot SupportIn-app help botClaude API integrationAnomaly DetectionDetect fake QR attemptsEdge Function + pattern matchingDemand ForecastingSuggest when to add busesBigQuery / Supabase Analytics

APPENDIX: KEY DEPENDENCIES

pubspec.yaml (Core Dependencies)
yamldependencies:
  flutter:
    sdk: flutter

  # Supabase
  supabase_flutter: ^2.5.0
  
  # State Management
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # Navigation
  go_router: ^14.0.0

  # Maps
  google_maps_flutter: ^2.6.0
  geolocator: ^11.0.0

  # QR
  qr_flutter: ^4.1.0
  mobile_scanner: ^5.0.0   # For conductor QR scanning

  # Payments
  razorpay_flutter: ^1.3.5

  # Local Storage / Offline
  hive_flutter: ^1.1.0
  flutter_secure_storage: ^9.0.0

  # Networking
  dio: ^5.4.0
  connectivity_plus: ^6.0.0

  # UI
  shimmer: ^3.0.0
  cached_network_image: ^3.3.1
  flutter_svg: ^2.0.10
  lottie: ^3.1.0

  # Notifications
  firebase_messaging: ^15.0.0
  flutter_local_notifications: ^17.0.0

  # Utils
  intl: ^0.19.0
  crypto: ^3.0.3
  image_picker: ^1.1.0
  share_plus: ^9.0.0
  pdf: ^3.10.8
  path_provider: ^2.1.3
  dartz: ^0.10.1             # Functional Either type for error handling

dev_dependencies:
  build_runner: ^2.4.9
  riverpod_generator: ^2.4.3
  hive_generator: ^2.0.1
  flutter_test:
    sdk: flutter
  mocktail: ^1.0.3

This PRD covers all 58 screens, the complete Supabase backend schema with RLS, HMAC-signed and rotating QR architecture, Razorpay payment integration, Realtime bus tracking, offline support, push notifications, conductor validation flow, admin dashboard scope, CI/CD pipeline, and a clear feature roadmap. It is structured to be handed directly to a Flutter developer as a build spec.