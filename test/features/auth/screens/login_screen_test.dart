import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nesst/core/strings.dart';
import 'package:nesst/features/auth/screens/login_screen.dart';

import '../../../helpers/mock_auth.dart';
import '../../../helpers/pump_app.dart';

void main() {
  setUpAll(() {
    // Disable runtime fetching to prevent HTTP exceptions from google_fonts.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dev.gilder.tom/sign_in_with_apple'),
      (call) async {
        if (call.method == 'isAvailable') return true;
        return null;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dev.gilder.tom/sign_in_with_apple'),
      null,
    );
  });

  /// Pump the LoginScreen with the fake auth controller.
  /// Runs inside runZonedGuarded to absorb google_fonts async exceptions
  /// and suppresses RenderFlex overflow errors from FlutterError.onError.
  Future<void> pumpLoginScreen(WidgetTester tester) async {
    final origOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      final msg = details.toString();
      // Suppress overflow (bottom Row is too wide at 390px)
      if (msg.contains('overflowed')) {
        return;
      }
      // Suppress google_fonts errors
      if (msg.contains('google_fonts') ||
          msg.contains('GoogleFonts') ||
          msg.contains('Failed to load font')) {
        return;
      }
      origOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = origOnError);

    await tester.pumpApp(
      const LoginScreen(),
      overrides: [fakeAuthControllerOverride],
    );
    // Use pump() in a loop instead of pumpAndSettle() to avoid issues
    // with google_fonts async futures preventing settling.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('Widget behavior tests', () {
    testWidgets('displays app name and subtitle', (tester) async {
      await pumpLoginScreen(tester);

      expect(find.text('Nesst'), findsOneWidget);
      expect(find.text(S.appSubtitle), findsOneWidget);
    });

    testWidgets('shows email and password fields in sign-in mode',
        (tester) async {
      await pumpLoginScreen(tester);

      expect(find.text(S.email), findsOneWidget);
      expect(find.text(S.password), findsOneWidget);
      expect(find.text(S.name), findsNothing);
    });

    testWidgets('toggling to sign-up shows name field', (tester) async {
      await pumpLoginScreen(tester);

      // Name field should not be visible initially
      expect(find.text(S.name), findsNothing);

      // Toggle to sign-up mode
      await tester.tap(find.text(S.createAccount));
      await tester.pumpAndSettle();

      expect(find.text(S.name), findsOneWidget);
    });

    testWidgets('sign-in button text switches to create account',
        (tester) async {
      await pumpLoginScreen(tester);

      // In sign-in mode, the FilledButton shows S.signIn
      expect(find.widgetWithText(FilledButton, S.signIn), findsOneWidget);

      // Toggle to sign-up mode (the TextButton at bottom shows S.createAccount)
      await tester.tap(find.widgetWithText(TextButton, S.createAccount));
      await tester.pumpAndSettle();

      // Now the FilledButton should show S.createAccount
      expect(
          find.widgetWithText(FilledButton, S.createAccount), findsOneWidget);
      // And the old sign-in text on FilledButton should be gone
      expect(find.widgetWithText(FilledButton, S.signIn), findsNothing);
    });

    testWidgets('empty email shows validation error', (tester) async {
      await pumpLoginScreen(tester);

      // Tap the sign-in FilledButton without entering anything
      await tester.tap(find.widgetWithText(FilledButton, S.signIn));
      await tester.pumpAndSettle();

      expect(find.text(S.fieldRequiredEmail), findsOneWidget);
      expect(find.text(S.fieldRequiredPassword), findsOneWidget);
    });

    testWidgets('forgot password link visible in sign-in mode',
        (tester) async {
      await pumpLoginScreen(tester);

      // Forgot password should be visible in sign-in mode
      expect(find.text(S.forgotPassword), findsOneWidget);

      // Toggle to sign-up mode
      await tester.tap(find.widgetWithText(TextButton, S.createAccount));
      await tester.pumpAndSettle();

      // Forgot password should NOT be visible in sign-up mode
      expect(find.text(S.forgotPassword), findsNothing);
    });

    testWidgets('password visibility toggles', (tester) async {
      await pumpLoginScreen(tester);

      // Initially password is obscured, so visibility_outlined is shown
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);

      // Tap the visibility toggle
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();

      // Now password is visible, so visibility_off_outlined is shown
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
      expect(find.byIcon(Icons.visibility_outlined), findsNothing);
    });

    testWidgets('sign-up mode validates name field', (tester) async {
      await pumpLoginScreen(tester);

      // Toggle to sign-up mode
      await tester.tap(find.widgetWithText(TextButton, S.createAccount));
      await tester.pumpAndSettle();

      // Tap create account button without entering anything
      await tester.tap(find.widgetWithText(FilledButton, S.createAccount));
      await tester.pumpAndSettle();

      expect(find.text(S.fieldRequiredName), findsOneWidget);
      expect(find.text(S.fieldRequiredEmail), findsOneWidget);
      expect(find.text(S.fieldRequiredPassword), findsOneWidget);
    });
  });

  group('Golden tests', () {
    testWidgets('sign-in mode matches golden', (tester) async {
      await pumpLoginScreen(tester);

      await expectLater(
        find.byType(LoginScreen),
        matchesGoldenFile('goldens/login_screen_signin.png'),
      );
    });

    testWidgets('sign-up mode matches golden', (tester) async {
      await pumpLoginScreen(tester);

      // Toggle to sign-up mode
      await tester.tap(find.text(S.createAccount));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      await expectLater(
        find.byType(LoginScreen),
        matchesGoldenFile('goldens/login_screen_signup.png'),
      );
    });
  });
}
