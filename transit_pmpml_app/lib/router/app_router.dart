import 'package:go_router/go_router.dart';
import '../features/mock_screens.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // Root / Splash
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    // Onboarding
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    // Auth Flow
    GoRoute(
      path: '/auth/phone',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/auth/otp',
      builder: (context, state) => const OtpScreen(),
    ),
    GoRoute(
      path: '/auth/profile-setup',
      builder: (context, state) => const ProfileSetupScreen(),
    ),
    GoRoute(
      path: '/auth/guest',
      builder: (context, state) => const GuestLandingScreen(),
    ),
    // Home Dashboard
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeDashboardScreen(),
    ),
    // Notifications Center
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsCenterScreen(),
    ),
    // Route Planner
    GoRoute(
      path: '/routes/search',
      builder: (context, state) => const RouteSearchScreen(),
    ),
    GoRoute(
      path: '/routes/results',
      builder: (context, state) => const RouteResultsScreen(),
    ),
    GoRoute(
      path: '/routes/detail/:routeId',
      builder: (context, state) => RouteDetailScreen(
        routeId: state.pathParameters['routeId'] ?? 'route_15',
      ),
    ),
    GoRoute(
      path: '/routes/stop/:stopId',
      builder: (context, state) => StopInfoSheetScreen(
        stopId: state.pathParameters['stopId'] ?? 'stop_1',
      ),
    ),
    GoRoute(
      path: '/routes/map-picker',
      builder: (context, state) => const MapPickerScreen(),
    ),
    // Ticket Flow
    GoRoute(
      path: '/tickets/list',
      builder: (context, state) => const TicketsListScreen(),
    ),
    GoRoute(
      path: '/tickets/buy/step1',
      builder: (context, state) => const BuyTicketStep1(),
    ),
    GoRoute(
      path: '/tickets/buy/step2',
      builder: (context, state) => const BuyTicketStep2(),
    ),
    GoRoute(
      path: '/tickets/buy/step3',
      builder: (context, state) => const BuyTicketStep3(),
    ),
    GoRoute(
      path: '/tickets/processing',
      builder: (context, state) => const PaymentProcessingScreen(),
    ),
    GoRoute(
      path: '/tickets/success/:ticketId',
      builder: (context, state) => TicketSuccessScreen(
        ticketId: state.pathParameters['ticketId'] ?? 'T-0000',
      ),
    ),
    GoRoute(
      path: '/tickets/qr/:ticketId',
      builder: (context, state) => TicketQrScreen(
        ticketId: state.pathParameters['ticketId'] ?? 'T-0000',
      ),
    ),
    GoRoute(
      path: '/tickets/detail/:ticketId',
      builder: (context, state) => TicketDetailScreen(
        ticketId: state.pathParameters['ticketId'] ?? 'T-0000',
      ),
    ),
    // Pass Flow
    GoRoute(
      path: '/passes/list',
      builder: (context, state) => const TicketsListScreen(), // shares tab view
    ),
    GoRoute(
      path: '/passes/buy/step1',
      builder: (context, state) => const BuyPassStep1(),
    ),
    GoRoute(
      path: '/passes/buy/step2',
      builder: (context, state) => const BuyPassStep2(),
    ),
    GoRoute(
      path: '/passes/buy/step3',
      builder: (context, state) => const BuyPassStep3(),
    ),
    GoRoute(
      path: '/passes/buy/documents',
      builder: (context, state) => const PassDocumentUploadScreen(),
    ),
    GoRoute(
      path: '/passes/processing',
      builder: (context, state) => const PassProcessingScreen(),
    ),
    GoRoute(
      path: '/passes/pending/:passId',
      builder: (context, state) => PassPendingScreen(
        passId: state.pathParameters['passId'] ?? 'P-0000',
      ),
    ),
    GoRoute(
      path: '/passes/active/:passId',
      builder: (context, state) => PassActiveScreen(
        passId: state.pathParameters['passId'] ?? 'P-0000',
      ),
    ),
    GoRoute(
      path: '/passes/detail/:passId',
      builder: (context, state) => PassDetailScreen(
        passId: state.pathParameters['passId'] ?? 'P-0000',
      ),
    ),
    GoRoute(
      path: '/passes/renew/:passId',
      builder: (context, state) => PassRenewScreen(
        passId: state.pathParameters['passId'] ?? 'P-0000',
      ),
    ),
    // Bus Tracking
    GoRoute(
      path: '/tracking/map/:routeId',
      builder: (context, state) => LiveMapScreen(
        routeId: state.pathParameters['routeId'] ?? 'route_15',
      ),
    ),
    GoRoute(
      path: '/tracking/bus/:busId',
      builder: (context, state) => TrackSingleBusScreen(
        busId: state.pathParameters['busId'] ?? 'bus_1',
      ),
    ),
    GoRoute(
      path: '/tracking/nearby',
      builder: (context, state) => const NearbyStopsScreen(),
    ),
    // Wallet
    GoRoute(
      path: '/wallet/home',
      builder: (context, state) => const WalletHomeScreen(),
    ),
    GoRoute(
      path: '/wallet/add-money',
      builder: (context, state) => const WalletAddMoneyScreen(),
    ),
    GoRoute(
      path: '/wallet/add-money/payment',
      builder: (context, state) => const WalletPaymentScreen(),
    ),
    GoRoute(
      path: '/wallet/transactions',
      builder: (context, state) => const WalletTransactionsScreen(),
    ),
    // Profile
    GoRoute(
      path: '/profile/home',
      builder: (context, state) => const ProfileHomeScreen(),
    ),
    GoRoute(
      path: '/profile/edit',
      builder: (context, state) => const ProfileEditScreen(),
    ),
    GoRoute(
      path: '/profile/saved-locations',
      builder: (context, state) => const ProfileLocationsScreen(),
    ),
    GoRoute(
      path: '/profile/settings',
      builder: (context, state) => const ProfileSettingsScreen(),
    ),
    GoRoute(
      path: '/profile/help',
      builder: (context, state) => const ProfileHelpScreen(),
    ),
    // Conductor
    GoRoute(
      path: '/conductor/login',
      builder: (context, state) => const ConductorLoginScreen(),
    ),
    GoRoute(
      path: '/conductor/dashboard',
      builder: (context, state) => const ConductorDashboardScreen(),
    ),
    GoRoute(
      path: '/conductor/scanner',
      builder: (context, state) => const ConductorScannerScreen(),
    ),
    GoRoute(
      path: '/conductor/result',
      builder: (context, state) => ConductorResultScreen(
        isValid: state.uri.queryParameters['valid'] == 'true',
        type: state.uri.queryParameters['type'],
        reason: state.uri.queryParameters['reason'],
      ),
    ),
  ],
);
