enum Environment { dev, staging, prod }

class AppConfig {
  static Environment environment = Environment.dev; // Default to dev for local mocking

  static String get supabaseUrl {
    switch (environment) {
      case Environment.dev:
        return 'https://dev-pmpml-clone.supabase.co';
      case Environment.staging:
        return 'https://staging-pmpml-clone.supabase.co';
      case Environment.prod:
        return 'https://prod-pmpml-clone.supabase.co';
    }
  }

  static String get supabaseAnonKey {
    return 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.mock_anon_key_for_compilation_and_local_mocking';
  }

  static String get razorpayKeyId {
    return 'rzp_test_mockkey1234';
  }

  static String get mapsApiKey {
    return 'AIzaSyMockKeyForMaps123456789';
  }

  static Duration get ticketValidity => const Duration(hours: 1, minutes: 30);
  
  // Set this flag to use local simulation layers instead of real endpoints (useful for testing/demoing)
  static const bool useMockServices = true;
}
