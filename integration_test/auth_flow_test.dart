import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nesst/core/strings.dart';
import 'package:nesst/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Auth flow', () {
    testWidgets('app starts on login screen when unauthenticated', (tester) async {
      await tester.pumpWidget(const NesseApp());
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Should see the login screen
      expect(find.text('Nesst'), findsOneWidget);
      expect(find.text(S.appSubtitle), findsOneWidget);
      expect(find.text(S.orContinueWithEmail), findsOneWidget);
    });

    testWidgets('can type email and password', (tester) async {
      await tester.pumpWidget(const NesseApp());
      await tester.pumpAndSettle(const Duration(seconds: 2));

      await tester.enterText(
        find.widgetWithText(TextFormField, S.email),
        'test@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, S.password),
        'password123',
      );
      await tester.pumpAndSettle();

      expect(find.text('test@example.com'), findsOneWidget);
      expect(find.text('password123'), findsNothing); // obscured
    });

    testWidgets('can switch to sign-up and see name field', (tester) async {
      await tester.pumpWidget(const NesseApp());
      await tester.pumpAndSettle(const Duration(seconds: 2));

      await tester.tap(find.text(S.createAccount));
      await tester.pumpAndSettle();

      expect(find.text(S.name), findsOneWidget);
    });

    testWidgets('empty form shows validation errors', (tester) async {
      await tester.pumpWidget(const NesseApp());
      await tester.pumpAndSettle(const Duration(seconds: 2));

      await tester.tap(find.widgetWithText(FilledButton, S.signIn));
      await tester.pumpAndSettle();

      expect(find.text(S.fieldRequiredEmail), findsOneWidget);
      expect(find.text(S.fieldRequiredPassword), findsOneWidget);
    });
  });
}
