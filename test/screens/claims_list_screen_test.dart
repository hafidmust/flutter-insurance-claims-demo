import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:insurance_claims/bloc/claims_bloc.dart';
import 'package:insurance_claims/screens/claims_list_screen.dart';
import 'package:insurance_claims/services/claim_service.dart';

void main() {
  group('ClaimsListScreen Widget Tests', () {
    late ClaimsBloc claimsBloc;

    setUp(() {
      claimsBloc = ClaimsBloc(claimService: ClaimService());
    });

    tearDown(() {
      claimsBloc.close();
    });

    testWidgets('should display app bar with correct title', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: claimsBloc,
            child: const ClaimsListScreen(),
          ),
        ),
      );

      expect(find.text('Insurance Claims'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('should display search field', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: claimsBloc,
            child: const ClaimsListScreen(),
          ),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Search claims...'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('should display loading indicator initially', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: claimsBloc,
            child: const ClaimsListScreen(),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should update search field text', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: claimsBloc,
            child: const ClaimsListScreen(),
          ),
        ),
      );

      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'test search');
      expect(find.text('test search'), findsOneWidget);
    });

    testWidgets('should have proper scaffold structure', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: claimsBloc,
            child: const ClaimsListScreen(),
          ),
        ),
      );

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(Column), findsWidgets);
      expect(find.byType(Expanded), findsOneWidget);
    });
  });
}