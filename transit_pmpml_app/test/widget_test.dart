import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:transit_pmpml_app/app.dart';

void main() {
  testWidgets('Smoke test Apli PMPML', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    // Verify that our app is mounted
    expect(find.byType(MyApp), findsOneWidget);
  });
}
