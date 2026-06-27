import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chalo_dukaan/presentation/pages/welcome_page.dart';

void main() {
  group('WelcomePage Widget Tests', () {
    testWidgets('should display app title and subtitle', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: WelcomePage(),
          ),
        ),
      );

      // Assert
      expect(find.text('CHALO DUKAAN'), findsOneWidget);
      expect(find.text('Voice-Powered Billing'), findsOneWidget);
    });

    testWidgets('should display welcome message in Hindi', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: WelcomePage(),
          ),
        ),
      );

      // Wait for widget to settle
      await tester.pumpAndSettle();

      // Assert
      expect(find.textContaining('चलो दुकान में आपका स्वागत है'), findsOneWidget);
    });

    testWidgets('should display store icon', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: WelcomePage(),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.store), findsOneWidget);
    });

    testWidgets('should display microphone button', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: WelcomePage(),
          ),
        ),
      );

      // Wait for initialization
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.mic), findsAtLeastNWidget(1));
    });

    testWidgets('should show loading indicator during initialization', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: WelcomePage(),
          ),
        ),
      );

      // Assert (before pumpAndSettle)
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Initializing voice services...'), findsOneWidget);
    });

    testWidgets('should have gradient background', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: WelcomePage(),
          ),
        ),
      );

      // Assert
      final containerFinder = find.byType(Container).first;
      final container = tester.widget<Container>(containerFinder);
      final decoration = container.decoration as BoxDecoration?;
      
      expect(decoration?.gradient, isA<LinearGradient>());
    });

    testWidgets('should display voice control widget after initialization', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: WelcomePage(),
          ),
        ),
      );

      // Wait for initialization
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Tap mic to start speaking'), findsOneWidget);
    });
  });
}