import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insurance_claims/screens/claim_detail_screen.dart';
import 'package:insurance_claims/models/claim.dart';

void main() {
  group('ClaimDetailScreen Widget Tests', () {
    const testClaim = Claim(
      id: 1,
      claimantId: 101,
      title: 'Vehicle damage claim',
      description: 'My car was hit from behind at a traffic light while waiting for the signal to change.',
    );

    testWidgets('should display app bar with correct title', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ClaimDetailScreen(claim: testClaim),
        ),
      );

      expect(find.text('Claim Details'), findsNWidgets(2)); // One in AppBar, one in content
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('should display claim information correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ClaimDetailScreen(claim: testClaim),
        ),
      );

      // Check if claim information is displayed
      expect(find.text('Claim Information'), findsOneWidget);
      expect(find.text('Claim ID:'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Claimant ID:'), findsOneWidget);
      expect(find.text('101'), findsOneWidget);
    });

    testWidgets('should display claim details correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ClaimDetailScreen(claim: testClaim),
        ),
      );

      // Check if claim details are displayed
      expect(find.text('Claim Details'), findsNWidgets(2)); // One in AppBar, one in content
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Vehicle damage claim'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
      expect(find.text('My car was hit from behind at a traffic light while waiting for the signal to change.'), findsOneWidget);
    });

    testWidgets('should have proper scaffold structure', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ClaimDetailScreen(claim: testClaim),
        ),
      );

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(find.byType(Card), findsNWidgets(2)); // Two cards: one for info, one for details
    });

    testWidgets('should display back button in app bar', (WidgetTester tester) async {
      // Create a navigation structure to test back button
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ClaimDetailScreen(claim: testClaim),
                    ),
                  );
                },
                child: const Text('Navigate'),
              ),
            ),
          ),
        ),
      );

      // Navigate to detail screen
      await tester.tap(find.text('Navigate'));
      await tester.pumpAndSettle();

      // Check if back button exists
      expect(find.byType(BackButton), findsOneWidget);
    });

    testWidgets('should handle long text properly', (WidgetTester tester) async {
      final longDescription = 'This is an extremely long claim description that contains a lot of details about the incident. ' * 10;
      final claimWithLongText = Claim(
        id: 999,
        claimantId: 888,
        title: 'This is a very long claim title that should be displayed properly without overflow issues',
        description: longDescription,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ClaimDetailScreen(claim: claimWithLongText),
        ),
      );

      // Ensure no overflow errors occur
      expect(tester.takeException(), isNull);
      
      // Check that the content is displayed
      expect(find.text('This is a very long claim title that should be displayed properly without overflow issues'), findsOneWidget);
      expect(find.textContaining('This is an extremely long claim description'), findsOneWidget);
    });

    testWidgets('should display claim with different data correctly', (WidgetTester tester) async {
      const differentClaim = Claim(
        id: 2000,
        claimantId: 500,
        title: 'Property damage',
        description: 'Window broken by storm',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: ClaimDetailScreen(claim: differentClaim),
        ),
      );

      expect(find.text('2000'), findsOneWidget);
      expect(find.text('500'), findsOneWidget);
      expect(find.text('Property damage'), findsOneWidget);
      expect(find.text('Window broken by storm'), findsOneWidget);
    });
  });
}