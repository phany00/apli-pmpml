import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../core/utils/qr_utils.dart';

// Providers for simulated states
final userRoleProvider = StateProvider<String>((ref) => 'passenger'); // passenger, conductor
final walletBalanceProvider = StateProvider<double>((ref) => 250.00);
final userPhoneProvider = StateProvider<String>((ref) => '');
final userNameProvider = StateProvider<String>((ref) => '');

// ----------------------------------------------------
// SCR-001 Splash Screen
// ----------------------------------------------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        context.go('/onboarding');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.directions_bus, size: 80, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Apli PMPML',
              style: AppTypography.displayLarge.copyWith(color: Colors.white),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Transit & Ticketing',
              style: AppTypography.titleMedium.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-002 Onboarding Screen
// ----------------------------------------------------
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Map<String, String>> slides = [
    {
      'title': 'Track Live Buses',
      'desc': 'Real-time GPS tracking of Pune buses. Know exactly when your bus will arrive.'
    },
    {
      'title': 'Digital Tickets & Passes',
      'desc': 'Skip the conductor queues. Buy tickets and passes instantly on your phone.'
    },
    {
      'title': 'Secure Wallet',
      'desc': 'Top up your wallet easily via UPI and make single-tap quick payments.'
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (idx) => setState(() => _currentIndex = idx),
                itemCount: slides.length,
                itemBuilder: (context, idx) {
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          idx == 0
                              ? Icons.map_outlined
                              : idx == 1
                                  ? Icons.qr_code_2_outlined
                                  : Icons.account_balance_wallet_outlined,
                          size: 120,
                          color: AppColors.primary,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          slides[idx]['title']!,
                          style: AppTypography.headlineLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          slides[idx]['desc']!,
                          style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                slides.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentIndex == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentIndex == index ? AppColors.primary : AppColors.divider,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => context.go('/auth/phone'),
                    child: const Text('Skip', style: TextStyle(color: AppColors.textSecondary)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_currentIndex == slides.length - 1) {
                        context.go('/auth/phone');
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeIn,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_currentIndex == slides.length - 1 ? 'Start' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-003 Login / Register Screen
// ----------------------------------------------------
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phoneController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Login / Register')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.lg),
            const Icon(Icons.directions_bus, size: 60, color: AppColors.primary),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Enter your mobile number to proceed.',
              style: AppTypography.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                prefixText: '+91 ',
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: () {
                if (phoneController.text.length == 10) {
                  ref.read(userPhoneProvider.notifier).state = phoneController.text;
                  context.go('/auth/otp');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid 10-digit number')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              child: const Text('Get OTP'),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {
                context.go('/auth/guest');
              },
              child: const Text('Browse as Guest', style: TextStyle(color: AppColors.primary)),
            )
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-004 OTP Verification Screen
// ----------------------------------------------------
class OtpScreen extends ConsumerWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final otpController = TextEditingController();
    final phone = ref.watch(userPhoneProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Verification')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Enter the 6-digit OTP sent to +91 $phone',
              style: AppTypography.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, letterSpacing: 8),
              decoration: const InputDecoration(
                labelText: 'OTP Code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Use mock OTP: 123456',
              style: TextStyle(color: AppColors.textSecondary, fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: () {
                if (otpController.text == '123456') {
                  context.go('/auth/profile-setup');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid OTP. Use 123456')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              child: const Text('Verify OTP'),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-005 Profile Setup Screen
// ----------------------------------------------------
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final nameController = TextEditingController();
  String _selectedRole = 'passenger';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Setup')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Complete your Profile',
              style: AppTypography.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Select Your Role', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              value: _selectedRole,
              items: const [
                DropdownMenuItem(value: 'passenger', child: Text('Passenger (Commuter)')),
                DropdownMenuItem(value: 'conductor', child: Text('Conductor (PMPML Staff)')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedRole = val;
                  });
                }
              },
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  ref.read(userNameProvider.notifier).state = nameController.text;
                  ref.read(userRoleProvider.notifier).state = _selectedRole;
                  if (_selectedRole == 'conductor') {
                    context.go('/conductor/dashboard');
                  } else {
                    context.go('/home');
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter your name')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              child: const Text('Save and Continue'),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-006 Guest Mode Landing Screen
// ----------------------------------------------------
class GuestLandingScreen extends StatelessWidget {
  const GuestLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guest Mode')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainbracingAlignmentCenter,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.directions_bus, size: 80, color: AppColors.primary),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Welcome to TransitPMPML',
              style: AppTypography.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'In Guest Mode, you can search routes and check schedules. Log in to buy tickets, passes, or use the wallet.',
              style: AppTypography.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => context.go('/routes/search'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              child: const Text('Search Routes'),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: () => context.go('/auth/phone'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              child: const Text('Sign In / Register'),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper alignment value for compilation fix
const MainAxisAlignment MainbracingAlignmentCenter = MainAxisAlignment.center;

// ----------------------------------------------------
// SCR-007 Home Dashboard Screen
// ----------------------------------------------------
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(walletBalanceProvider);
    final userName = ref.watch(userNameProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(userName.isEmpty ? 'Dashboard' : 'Hi, $userName'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => context.push('/notifications'),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wallet Quick Status
            Card(
              color: AppColors.primary,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet, color: Colors.white, size: 40),
                    const SizedBox(width: AppSpacing.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Wallet Balance', style: TextStyle(color: Colors.white70)),
                        Text('₹${balance.toStringAsFixed(2)}',
                            style: AppTypography.headlineLarge.copyWith(color: Colors.white)),
                      ],
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () => context.push('/wallet/add-money'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                      ),
                      child: const Text('Top Up'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Quick Actions
            const Text('Quick Actions', style: AppTypography.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.5,
              children: [
                _buildActionCard(context, Icons.map, 'Route Planner', '/routes/search'),
                _buildActionCard(context, Icons.confirmation_number, 'Buy Ticket', '/tickets/buy/step1'),
                _buildActionCard(context, Icons.badge, 'Buy Pass', '/passes/buy/step1'),
                _buildActionCard(context, Icons.history, 'Tickets / Passes', '/tickets/list'),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Active Tickets / Passes Banner Mock
            const Text('Active Transit Documents', style: AppTypography.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: ListTile(
                leading: const Icon(Icons.qr_code, color: AppColors.success, size: 36),
                title: const Text('Active Weekly Pass'),
                subtitle: const Text('Expires in 4 days'),
                trailing: TextButton(
                  onPressed: () => context.push('/passes/list'),
                  child: const Text('View'),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const PmpmlBottomNavBar(currentIndex: 0),
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title, String route) {
    return Card(
      elevation: 1,
      child: InkWell(
        onTap: () => context.push(route),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 28),
              const SizedBox(height: AppSpacing.sm),
              Text(title, style: AppTypography.labelLarge, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

// Bottom navigation custom widget
class PmpmlBottomNavBar extends StatelessWidget {
  final int currentIndex;
  const PmpmlBottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      onTap: (index) {
        if (index == 0) context.go('/home');
        if (index == 1) context.go('/routes/search');
        if (index == 2) context.go('/tickets/list');
        if (index == 3) context.go('/passes/list');
        if (index == 4) context.go('/profile/home');
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Routes'),
        BottomNavigationBarItem(icon: Icon(Icons.confirmation_number), label: 'Tickets'),
        BottomNavigationBarItem(icon: Icon(Icons.badge), label: 'Passes'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ],
    );
  }
}

// ----------------------------------------------------
// SCR-009 Notifications Center
// ----------------------------------------------------
class NotificationsCenterScreen extends StatelessWidget {
  const NotificationsCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: const [
          ListTile(
            leading: Icon(Icons.badge, color: AppColors.primary),
            title: Text('Pass Activated Successfully!'),
            subtitle: Text('Your Monthly Pass is now active. Scan at board.'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.wallet, color: AppColors.success),
            title: Text('Wallet credited with ₹500'),
            subtitle: Text('Top-up transaction success. Ref: pay_UPI12345'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.info_outline, color: AppColors.info),
            title: Text('Route 15 schedule update'),
            subtitle: Text('Added 2 extra morning buses for Hadapsar Route.'),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-010 Route Search Screen
// ----------------------------------------------------
class RouteSearchScreen extends ConsumerStatefulWidget {
  const RouteSearchScreen({super.key});

  @override
  ConsumerState<RouteSearchScreen> createState() => _RouteSearchScreenState();
}

class _RouteSearchScreenState extends ConsumerState<RouteSearchScreen> {
  final fromController = TextEditingController();
  final toController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Route Planner')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: fromController,
              decoration: InputDecoration(
                labelText: 'From (Source Stop)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.map),
                  onPressed: () => context.push('/routes/map-picker'),
                ),
              ),
              onTap: () {
                // Instantly select mock stop Katraj for demo
                fromController.text = 'Katraj Depot';
              },
            ),
            const SizedBox(height: AppSpacing.md),
            const Center(child: Icon(Icons.swap_vert, size: 30, color: AppColors.primary)),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: toController,
              decoration: InputDecoration(
                labelText: 'To (Destination Stop)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.map),
                  onPressed: () => context.push('/routes/map-picker'),
                ),
              ),
              onTap: () {
                // Instantly select mock stop Shivajinagar for demo
                toController.text = 'Shivajinagar Station';
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: () {
                if (fromController.text.isNotEmpty && toController.text.isNotEmpty) {
                  context.push('/routes/results');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select source and destination')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              child: const Text('Find Routes'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const PmpmlBottomNavBar(currentIndex: 1),
    );
  }
}

// ----------------------------------------------------
// SCR-011 Stop Picker (mock placeholder)
// ----------------------------------------------------
class StopPickerScreen extends StatelessWidget {
  const StopPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Stop')),
      body: ListView(
        children: ['Swargate', 'Katraj Depot', 'Shivajinagar', 'Hadapsar Depot', 'Kothrud Depot']
            .map((stop) => ListTile(
                  title: Text(stop),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Navigator.pop(context, stop),
                ))
            .toList(),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-012 Map Picker Screen
// ----------------------------------------------------
class MapPickerScreen extends StatelessWidget {
  const MapPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tap on Map')),
      body: Stack(
        children: [
          Container(
            color: Colors.grey[200],
            child: const Center(
              child: Text(
                'Google Maps Simulation\nTap anywhere to select location',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
          ),
          Positioned(
            bottom: AppSpacing.lg,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, 'Custom Map Stop'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Selected Stop'),
            ),
          )
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-013 Route Results List Screen
// ----------------------------------------------------
class RouteResultsScreen extends StatelessWidget {
  const RouteResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Results')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _buildRouteResultCard(context, '15-AC', 'Hadapsar - FC Road', '15 mins', '₹20.00', '10 stops'),
          _buildRouteResultCard(context, '104', 'Hadapsar - Kothrud', '22 mins', '₹25.00', '16 stops'),
          _buildRouteResultCard(context, '98-EXP', 'Hadapsar - Katraj', '28 mins', '₹30.00', '12 stops'),
        ],
      ),
    );
  }

  Widget _buildRouteResultCard(BuildContext context, String num, String name, String eta, String fare, String stops) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          child: Text(num, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        title: Text(name),
        subtitle: Text('$stops • ETA: $eta'),
        trailing: Text(fare, style: AppTypography.titleLarge.copyWith(color: AppColors.primary)),
        onTap: () => context.push('/routes/detail/route123'),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-014 Route Detail Screen
// ----------------------------------------------------
class RouteDetailScreen extends StatelessWidget {
  final String routeId;
  const RouteDetailScreen({super.key, required this.routeId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Route Detail')),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              color: Colors.red[50],
              child: const Center(
                child: Text('Live Map view showing Bus Markers & Path'),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const ListTile(
                  leading: Icon(Icons.directions_bus, color: AppColors.primary),
                  title: Text('Route 15-AC (Hadapsar - FC Road)'),
                  subtitle: Text('Base Fare: ₹20 • Regular AC Bus'),
                ),
                const Divider(),
                const Text('Bus Stops List', style: AppTypography.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                _buildStopStep('Hadapsar Depot', 'Origin', true),
                _buildStopStep('Magarpatta City', 'Next: 5m away', false),
                _buildStopStep('Swargate Depot', 'ETA: 12m', false),
                _buildStopStep('FC Road College', 'Destination', false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStopStep(String stop, String status, bool isOrigin) {
    return ListTile(
      leading: Icon(isOrigin ? Icons.radio_button_checked : Icons.radio_button_off, color: AppColors.primary),
      title: Text(stop),
      subtitle: Text(status),
    );
  }
}

// ----------------------------------------------------
// SCR-015 Stop Info Sheet Screen (Stub)
// ----------------------------------------------------
class StopInfoSheetScreen extends StatelessWidget {
  final String stopId;
  const StopInfoSheetScreen({super.key, required this.stopId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stop Information')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: const [
          ListTile(
            title: Text('Katraj Depot'),
            subtitle: Text('Zone: Zone-A • Pune South'),
          ),
          Divider(),
          Text('Upcoming Buses', style: AppTypography.titleMedium),
          ListTile(
            leading: Icon(Icons.directions_bus),
            title: Text('Bus 15-AC'),
            subtitle: Text('Hadapsar • ETA: 4 mins'),
          ),
          ListTile(
            leading: Icon(Icons.directions_bus),
            title: Text('Bus 104'),
            subtitle: Text('Kothrud • ETA: 12 mins'),
          )
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-016 Ticket Home & Passes List Screen
// ----------------------------------------------------
class TicketsListScreen extends ConsumerWidget {
  const TicketsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Transit Items')),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Tickets'),
                Tab(text: 'Passes'),
              ],
              labelColor: AppColors.primary,
              indicatorColor: AppColors.primary,
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Tickets Tab
                  ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      _buildMockTicket(context, 'Katraj Depot → Shivajinagar', '₹20.00', 'Active', 'T-1002'),
                      _buildMockTicket(context, 'Swargate → Hadapsar', '₹15.00', 'Expired', 'T-1001'),
                    ],
                  ),
                  // Passes Tab
                  ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      _buildMockPass(context, 'Weekly Zone-A Pass', 'Active', 'Valid until: June 17, 2026', 'P-502'),
                      _buildMockPass(context, 'Student concession Monthly', 'Expired', 'Expired on May 30, 2026', 'P-501'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const PmpmlBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildMockTicket(BuildContext context, String route, String fare, String status, String code) {
    return Card(
      child: ListTile(
        title: Text(route),
        subtitle: Text('ID: $code • $fare'),
        trailing: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: status == 'Active' ? AppColors.success.withOpacity(0.1) : AppColors.divider,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            status,
            style: TextStyle(color: status == 'Active' ? AppColors.success : AppColors.textSecondary),
          ),
        ),
        onTap: () => context.push('/tickets/detail/$code'),
      ),
    );
  }

  Widget _buildMockPass(BuildContext context, String title, String status, String expiry, String code) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text('ID: $code • $expiry'),
        trailing: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: status == 'Active' ? AppColors.success.withOpacity(0.1) : AppColors.divider,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            status,
            style: TextStyle(color: status == 'Active' ? AppColors.success : AppColors.textSecondary),
          ),
        ),
        onTap: () => context.push('/passes/detail/$code'),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-017 Buy Ticket Flow - Step 1: Route Selection
// ----------------------------------------------------
class BuyTicketStep1 extends ConsumerStatefulWidget {
  const BuyTicketStep1({super.key});

  @override
  ConsumerState<BuyTicketStep1> createState() => _BuyTicketStep1State();
}

class _BuyTicketStep1State extends ConsumerState<BuyTicketStep1> {
  String _selectedRoute = 'Katraj - Shivajinagar (Route 15)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buy Ticket - Step 1')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Select Bus Route', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              value: _selectedRoute,
              items: const [
                DropdownMenuItem(value: 'Katraj - Shivajinagar (Route 15)', child: Text('Katraj - Shivajinagar (Route 15)')),
                DropdownMenuItem(value: 'Hadapsar - FC Road (Route 104)', child: Text('Hadapsar - FC Road (Route 104)')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedRoute = val);
                }
              },
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () {
                context.push('/tickets/buy/step2');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              child: const Text('Next: Passenger count'),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-018 Buy Ticket Flow - Step 2: Passenger & Type
// ----------------------------------------------------
class BuyTicketStep2 extends StatefulWidget {
  const BuyTicketStep2({super.key});

  @override
  State<BuyTicketStep2> createState() => _BuyTicketStep2State();
}

class _BuyTicketStep2State extends State<BuyTicketStep2> {
  int _passengerCount = 1;
  String _ticketType = 'single'; // single or return

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buy Ticket - Step 2')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Passenger Count (Max 6)', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, size: 36),
                  onPressed: () {
                    if (_passengerCount > 1) {
                      setState(() => _passengerCount--);
                    }
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Text('$_passengerCount', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 36),
                  onPressed: () {
                    if (_passengerCount < 6) {
                      setState(() => _passengerCount++);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Ticket Type', style: AppTypography.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Single'),
                    value: 'single',
                    groupValue: _ticketType,
                    onChanged: (val) {
                      if (val != null) setState(() => _ticketType = val);
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Return'),
                    value: 'return',
                    groupValue: _ticketType,
                    onChanged: (val) {
                      if (val != null) setState(() => _ticketType = val);
                    },
                  ),
                )
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () {
                context.push('/tickets/buy/step3');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              child: const Text('Next: Payment Summary'),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-019 Buy Ticket Flow - Step 3: Fare Summary + Payment
// ----------------------------------------------------
class BuyTicketStep3 extends ConsumerWidget {
  const BuyTicketStep3({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(walletBalanceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Fare Summary')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Fare Details', style: AppTypography.headlineLarge),
            const SizedBox(height: AppSpacing.md),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Route: Katraj - Shivajinagar'),
                Text('15-AC'),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Passengers:'),
                Text('1'),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Amount to pay', style: AppTypography.titleLarge),
                Text('₹20.00', style: AppTypography.titleLarge.copyWith(color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Wallet Balance: ₹${balance.toStringAsFixed(2)}'),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: () {
                if (balance >= 20.00) {
                  ref.read(walletBalanceProvider.notifier).state = balance - 20.00;
                  context.go('/tickets/processing');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Insufficient Wallet Balance. Please add money.')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              child: const Text('Pay from Wallet'),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-020 Payment Processing Screen
// ----------------------------------------------------
class PaymentProcessingScreen extends StatefulWidget {
  const PaymentProcessingScreen({super.key});

  @override
  State<PaymentProcessingScreen> createState() => _PaymentProcessingScreenState();
}

class _PaymentProcessingScreenState extends State<PaymentProcessingScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        context.go('/tickets/success/T-1002');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: AppSpacing.md),
            Text('Processing Payment...', style: AppTypography.titleLarge),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-021 Ticket Confirmation (Success)
// ----------------------------------------------------
class TicketSuccessScreen extends StatelessWidget {
  final String ticketId;
  const TicketSuccessScreen({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.check_circle, color: AppColors.success, size: 80),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Ticket Purchased Successfully!',
              style: AppTypography.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Ticket ID: $ticketId\nValid for 90 minutes.',
              style: AppTypography.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => context.go('/tickets/qr/$ticketId'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Show QR Code'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed: () => context.go('/home'),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-022 Ticket QR View
// ----------------------------------------------------
class TicketQrScreen extends ConsumerWidget {
  final String ticketId;
  const TicketQrScreen({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Generate secure local HMAC string for simulated QR data
    final qrData = QRUtils.generateTicketQRPayload(
      ticketId: ticketId,
      userId: 'usr_mock123',
      routeId: 'route_15',
      passengerCount: 1,
      validFrom: DateTime.now(),
      validUntil: DateTime.now().add(const Duration(minutes: 90)),
      secret: 'local_fallback_secret_key_12345678',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Ticket QR')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Scan this QR code at board', style: AppTypography.titleLarge.copyWith(color: AppColors.textPrimary)),
              const SizedBox(height: AppSpacing.xl),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.divider),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 240.0,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Ticket ID: $ticketId', style: AppTypography.bodyLarge),
              const SizedBox(height: AppSpacing.sm),
              const Text('Single Journey • Katraj → Shivajinagar', style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-023 Ticket Detail Screen
// ----------------------------------------------------
class TicketDetailScreen extends StatelessWidget {
  final String ticketId;
  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ticket Details')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    const Text('Transit Ticket', style: AppTypography.headlineMed),
                    const Divider(),
                    _buildDetailRow('Ticket ID', ticketId),
                    _buildDetailRow('Route', '15-AC (Katraj Depot → Shivajinagar)'),
                    _buildDetailRow('Passengers', '1 Adult'),
                    _buildDetailRow('Fare Paid', '₹20.00'),
                    _buildDetailRow('Status', 'UNUSED'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => context.push('/tickets/qr/$ticketId'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: const Text('View QR Code'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// SCR-024 to SCR-032 Passes Screens (cons)
// ----------------------------------------------------
class PassDetailScreen extends ConsumerWidget {
  final String passId;
  const PassDetailScreen({super.key, required this.passId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Dynamic TOTP window calculation for pass QR
    final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 60000;
    final qrData = QRUtils.generatePassQRPayload(
      passId: passId,
      userId: 'usr_mock123',
      refreshSecret: 'pass_secret_key_998877665544',
      timestamp: timestamp,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Pass Detail')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            const Text('Rotating Pass QR', style: AppTypography.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            const Text('Rotates every 60s for security', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 200,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    const Text('Weekly Route Pass', style: AppTypography.headlineMed),
                    const Divider(),
                    const Text('Pass ID: P-502', style: TextStyle(fontWeight: FontWeight.bold)),
                    const Text('Valid till: June 17, 2026', style: TextStyle(color: AppColors.success)),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// Additional stubs for GoRouter integration
class BuyPassStep1 extends StatelessWidget {
  const BuyPassStep1({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buy Pass - Step 1')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Weekly Pass (Unlimited travel in zone)'),
            subtitle: const Text('₹300.00'),
            onTap: () => context.push('/passes/buy/step2'),
          ),
          ListTile(
            title: const Text('Monthly Pass (All zones)'),
            subtitle: const Text('₹1000.00'),
            onTap: () => context.push('/passes/buy/step2'),
          ),
        ],
      ),
    );
  }
}

class BuyPassStep2 extends StatelessWidget {
  const BuyPassStep2({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Zone')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(title: const Text('All Zones'), onTap: () => context.push('/passes/buy/step3')),
          ListTile(title: const Text('Zone A Only'), onTap: () => context.push('/passes/buy/step3')),
        ],
      ),
    );
  }
}

class BuyPassStep3 extends StatelessWidget {
  const BuyPassStep3({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Document Upload')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.upload_file, size: 60, color: AppColors.primary),
            const Text('Upload photo ID for validation (student/senior only)'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.push('/passes/buy/documents'),
              child: const Text('Select File'),
            ),
            TextButton(
              onPressed: () => context.push('/passes/processing'),
              child: const Text('Skip & Pay (Normal Pass)'),
            )
          ],
        ),
      ),
    );
  }
}

class PassDocumentUploadScreen extends StatelessWidget {
  const PassDocumentUploadScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Documents')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => context.push('/passes/processing'),
          child: const Text('Complete Upload & Pay'),
        ),
      ),
    );
  }
}

class PassProcessingScreen extends StatefulWidget {
  const PassProcessingScreen({super.key});
  @override
  State<PassProcessingScreen> createState() => _PassProcessingScreenState();
}

class _PassProcessingScreenState extends State<PassProcessingScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        context.go('/passes/active/P-502');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class PassPendingScreen extends StatelessWidget {
  final String passId;
  const PassPendingScreen({super.key, required this.passId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pass Pending')),
      body: Center(child: Text('Pass ID $passId is currently pending approval.')),
    );
  }
}

class PassActiveScreen extends StatelessWidget {
  final String passId;
  const PassActiveScreen({super.key, required this.passId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pass Issued!')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline, size: 70, color: AppColors.success),
            const SizedBox(height: 10),
            Text('Pass $passId active and ready!'),
            ElevatedButton(
              onPressed: () => context.push('/passes/detail/$passId'),
              child: const Text('Show Pass QR'),
            )
          ],
        ),
      ),
    );
  }
}

class PassRenewScreen extends StatelessWidget {
  final String passId;
  const PassRenewScreen({super.key, required this.passId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Renew Pass')),
      body: Center(child: Text('Renew pass $passId')),
    );
  }
}

// ----------------------------------------------------
// SCR-033 to SCR-035 Bus Tracking Screens
// ----------------------------------------------------
class LiveMapScreen extends StatelessWidget {
  final String routeId;
  const LiveMapScreen({super.key, required this.routeId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Live Map Route $routeId')),
      body: const Center(child: Text('Google Maps tracking all buses on route')),
    );
  }
}

class TrackSingleBusScreen extends StatelessWidget {
  final String busId;
  const TrackSingleBusScreen({super.key, required this.busId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Track Bus $busId')),
      body: const Center(child: Text('Single bus live status')),
    );
  }
}

class NearbyStopsScreen extends StatelessWidget {
  const NearbyStopsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Stops')),
      body: const Center(child: Text('Stops located within 1KM')),
    );
  }
}

// ----------------------------------------------------
// SCR-036 to SCR-040 Wallet Screens
// ----------------------------------------------------
class WalletHomeScreen extends ConsumerWidget {
  const WalletHomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(walletBalanceProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My Wallet')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Current Balance: ₹${balance.toStringAsFixed(2)}', style: AppTypography.headlineLarge),
            ElevatedButton(
              onPressed: () => context.push('/wallet/add-money'),
              child: const Text('Add Money'),
            ),
            const Divider(),
            const Text('Transaction History', style: AppTypography.titleMedium),
            Expanded(
              child: ListView(
                children: const [
                  ListTile(title: Text('Ticket Debit'), subtitle: Text('-₹20.00'), trailing: Text('June 10')),
                  ListTile(title: Text('Wallet Top-up'), subtitle: Text('+₹500.00'), trailing: Text('June 09')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WalletAddMoneyScreen extends ConsumerWidget {
  const WalletAddMoneyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Money')),
      body: ListView(
        children: [50, 100, 200, 500].map((amount) {
          return ListTile(
            title: Text('Add ₹$amount'),
            onTap: () {
              // Add balance and direct back
              ref.read(walletBalanceProvider.notifier).state += amount;
              context.go('/home');
            },
          );
        }).toList(),
      ),
    );
  }
}

class WalletPaymentScreen extends StatelessWidget {
  const WalletPaymentScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Selection')),
      body: Center(child: ElevatedButton(onPressed: () => context.go('/home'), child: const Text('Complete Payment'))),
    );
  }
}

class WalletTransactionsScreen extends StatelessWidget {
  const WalletTransactionsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Transactions')),
      body: const Center(child: Text('Paginated list of transactions')),
    );
  }
}

// ----------------------------------------------------
// SCR-041 to SCR-046 Profile Screens
// ----------------------------------------------------
class ProfileHomeScreen extends ConsumerWidget {
  const ProfileHomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userRoleProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Edit Profile'),
            onTap: () => context.push('/profile/edit'),
          ),
          ListTile(
            leading: const Icon(Icons.pin_drop),
            title: const Text('Saved Locations'),
            onTap: () => context.push('/profile/saved-locations'),
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () => context.push('/profile/settings'),
          ),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Help & FAQ'),
            onTap: () => context.push('/profile/help'),
          ),
          if (role == 'passenger')
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text('Switch to Conductor Mode'),
              onTap: () {
                ref.read(userRoleProvider.notifier).state = 'conductor';
                context.go('/conductor/dashboard');
              },
            )
          else
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Switch to Passenger Mode'),
              onTap: () {
                ref.read(userRoleProvider.notifier).state = 'passenger';
                context.go('/home');
              },
            ),
        ],
      ),
      bottomNavigationBar: const PmpmlBottomNavBar(currentIndex: 4),
    );
  }
}

class ProfileEditScreen extends StatelessWidget {
  const ProfileEditScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: const Center(child: Text('Edit details')),
    );
  }
}

class ProfileLocationsScreen extends StatelessWidget {
  const ProfileLocationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Locations')),
      body: const Center(child: Text('Manage Home / Work location shortcuts')),
    );
  }
}

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const Center(child: Text('Toggle Language, Dark Mode, and Cache')),
    );
  }
}

class ProfileHelpScreen extends StatelessWidget {
  const ProfileHelpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & FAQ')),
      body: const Center(child: Text('Contact support')),
    );
  }
}

// ----------------------------------------------------
// SCR-047 to SCR-050 Conductor Screens
// ----------------------------------------------------
class ConductorLoginScreen extends StatelessWidget {
  const ConductorLoginScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conductor Auth')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => context.go('/conductor/dashboard'),
          child: const Text('Verify Employee Credentials'),
        ),
      ),
    );
  }
}

class ConductorDashboardScreen extends ConsumerWidget {
  const ConductorDashboardScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conductor Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () {
              ref.read(userRoleProvider.notifier).state = 'passenger';
              context.go('/home');
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainbracingAlignmentCenter,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.qr_code_scanner, size: 80, color: AppColors.primary),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.push('/conductor/scanner'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Launch Ticket Scanner'),
            ),
          ],
        ),
      ),
    );
  }
}

class ConductorScannerScreen extends StatefulWidget {
  const ConductorScannerScreen({super.key});
  @override
  State<ConductorScannerScreen> createState() => _ConductorScannerScreenState();
}

class _ConductorScannerScreenState extends State<ConductorScannerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR Scanner')),
      body: Stack(
        children: [
          Container(
            color: Colors.black,
            child: const Center(
              child: Text('Camera Viewport Running Mobile Scanner', style: TextStyle(color: Colors.white)),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: () {
                    // Simulate scanning a Valid Ticket
                    context.go('/conductor/result?valid=true&type=ticket');
                  },
                  child: const Text('Simulate Scan VALID TICKET'),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    // Simulate scanning an Invalid Ticket
                    context.go('/conductor/result?valid=false&reason=expired');
                  },
                  child: const Text('Simulate Scan INVALID TICKET'),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class ConductorResultScreen extends StatelessWidget {
  final bool isValid;
  final String? type;
  final String? reason;
  const ConductorResultScreen({super.key, required this.isValid, this.type, this.reason});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Result')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainbracingAlignmentCenter,
            children: [
              Icon(
                isValid ? Icons.check_circle : Icons.cancel,
                color: isValid ? AppColors.success : AppColors.error,
                size: 90,
              ),
              const SizedBox(height: 20),
              Text(
                isValid ? 'VALID TRANSIT DOCUMENT' : 'INVALID / FRAUDULENT TICKET',
                style: AppTypography.headlineMed.copyWith(color: isValid ? AppColors.success : AppColors.error),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              if (!isValid)
                Text('Reason: ${reason ?? 'unknown'}', style: AppTypography.bodyLarge),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => context.go('/conductor/dashboard'),
                child: const Text('Back to Dashboard'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
