import 'package:flutter_test/flutter_test.dart';
import 'package:insurance_claims/main.dart';

void main() {
  testWidgets('Insurance Claims App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const InsuranceClaimsApp());

    // Verify that our app loads and shows the claims list screen
    expect(find.text('Insurance Claims'), findsOneWidget);
    expect(find.text('Search claims...'), findsOneWidget);
  });
}
