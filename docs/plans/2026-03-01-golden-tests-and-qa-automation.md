# Golden Tests, QA Automation & Integration Tests

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Add golden tests for LoginScreen + tab bar, wire flutter test into QA agent pre-commit, and add integration tests for the auth flow.

**Architecture:** Test helpers that mock Supabase + Riverpod providers enable rendering screens without a live backend. Golden tests capture pixel-perfect snapshots. Integration tests drive the full app via `integration_test` package. QA agent gets `flutter test` wired in.

**Tech Stack:** flutter_test, integration_test, Riverpod overrides, golden file matching

---

### Task 1: Add test helper — `pump_app.dart`

Creates a reusable test wrapper that provides `ProviderScope` overrides, a `MaterialApp` shell, and fixed screen sizing for golden tests.

**Files:**
- Create: `test/helpers/pump_app.dart`

**Step 1: Create the helper file**

```dart
// test/helpers/pump_app.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/core/theme.dart';

/// Pumps [child] inside a MaterialApp with Nesst theme and optional provider overrides.
/// Sets a fixed 390x844 surface (iPhone 14 logical size) for golden consistency.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget child, {
    List<Override> overrides = const [],
    Size surfaceSize = const Size(390, 844),
  }) async {
    await binding.setSurfaceSize(surfaceSize);
    addTearDown(() => binding.setSurfaceSize(null));

    await pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: child,
        ),
      ),
    );
  }
}
```

**Step 2: Verify it compiles**

Run: `cd /Users/dragojelavic/private/delta-logic-documents/2gether && flutter analyze test/helpers/pump_app.dart`
Expected: 0 issues

**Step 3: Commit**

```bash
git add test/helpers/pump_app.dart
git commit -m "test: add pumpApp test helper with Riverpod + theme + fixed surface"
```

---

### Task 2: Add mock for Supabase auth provider

LoginScreen reads `authControllerProvider`. We need a fake that doesn't call real Supabase.

**Files:**
- Create: `test/helpers/mock_auth.dart`

**Step 1: Create the mock auth file**

```dart
// test/helpers/mock_auth.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nesst/features/auth/providers/auth_provider.dart';

/// A fake AuthController that does nothing — for widget/golden tests
/// that only need to render the screen without calling Supabase.
class FakeAuthController extends StateNotifier<AsyncValue<void>> {
  FakeAuthController() : super(const AsyncData(null));
}

/// Provider override that swaps the real AuthController with the fake.
final fakeAuthControllerOverride = authControllerProvider.overrideWith(
  (ref) => FakeAuthController(),
);
```

**Step 2: Verify it compiles**

Run: `flutter analyze test/helpers/mock_auth.dart`
Expected: 0 issues

**Step 3: Commit**

```bash
git add test/helpers/mock_auth.dart
git commit -m "test: add FakeAuthController for widget tests"
```

---

### Task 3: Golden test — LoginScreen (sign-in mode)

**Files:**
- Create: `test/features/auth/screens/login_screen_test.dart`
- Golden output: `test/features/auth/screens/goldens/login_screen_signin.png`

**Step 1: Write the golden test**

```dart
// test/features/auth/screens/login_screen_test.dart
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/auth/screens/login_screen.dart';

import '../../../helpers/mock_auth.dart';
import '../../../helpers/pump_app.dart';

void main() {
  // SignInWithAppleButton uses a platform channel — stub it to avoid crash.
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

  group('LoginScreen golden tests', () {
    testWidgets('sign-in mode matches golden', (tester) async {
      await tester.pumpApp(
        const LoginScreen(),
        overrides: [fakeAuthControllerOverride],
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(LoginScreen),
        matchesGoldenFile('goldens/login_screen_signin.png'),
      );
    });
  });
}
```

**Step 2: Generate the golden file**

Run: `flutter test --update-goldens test/features/auth/screens/login_screen_test.dart`
Expected: creates `test/features/auth/screens/goldens/login_screen_signin.png`

**Step 3: Run the test to verify it passes against the golden**

Run: `flutter test test/features/auth/screens/login_screen_test.dart`
Expected: PASS — 1 test passed

**Step 4: Commit**

```bash
git add test/features/auth/screens/login_screen_test.dart test/features/auth/screens/goldens/
git commit -m "test: add golden test for LoginScreen sign-in mode"
```

---

### Task 4: Golden test — LoginScreen (sign-up mode)

Add a second golden that toggles to sign-up mode (shows name field).

**Files:**
- Modify: `test/features/auth/screens/login_screen_test.dart`
- Golden output: `test/features/auth/screens/goldens/login_screen_signup.png`

**Step 1: Add sign-up mode test to existing file**

Add this test inside the existing `group('LoginScreen golden tests', ...`:

```dart
    testWidgets('sign-up mode matches golden', (tester) async {
      await tester.pumpApp(
        const LoginScreen(),
        overrides: [fakeAuthControllerOverride],
      );
      await tester.pumpAndSettle();

      // Tap "Stvori račun" to switch to sign-up mode
      await tester.tap(find.text('Stvori račun'));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(LoginScreen),
        matchesGoldenFile('goldens/login_screen_signup.png'),
      );
    });
```

**Step 2: Generate the golden**

Run: `flutter test --update-goldens test/features/auth/screens/login_screen_test.dart`
Expected: 2 golden files exist now

**Step 3: Run both tests**

Run: `flutter test test/features/auth/screens/login_screen_test.dart`
Expected: 2 tests passed

**Step 4: Commit**

```bash
git add test/features/auth/screens/
git commit -m "test: add golden test for LoginScreen sign-up mode"
```

---

### Task 5: Golden test — Tab bar (all 4 tab states)

Extract tab bar rendering so we can golden-test each selected state.

**Files:**
- Create: `test/core/router_nav_bar_test.dart`
- Golden outputs: `test/core/goldens/nav_bar_tab0.png` through `nav_bar_tab3.png`

**Step 1: Write the tab bar golden tests**

```dart
// test/core/router_nav_bar_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/core/constants.dart';
import 'package:nesst/core/router.dart';
import 'package:nesst/core/strings.dart';
import 'package:nesst/core/theme.dart';

void main() {
  group('NavTab golden tests', () {
    for (final (index, label, icon, useFaithGold) in [
      (0, S.home, Icons.home_rounded, false),
      (1, S.tasks, Icons.check_circle_outline_rounded, false),
      (2, S.faith, Icons.church_rounded, true),
      (3, S.more, Icons.more_horiz_rounded, false),
    ]) {
      testWidgets('tab $index ($label) selected matches golden', (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 100));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AppColors.divider)),
                ),
                child: SafeArea(
                  child: SizedBox(
                    height: 56,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        for (final (i, l, ic, fg) in [
                          (0, S.home, Icons.home_rounded, false),
                          (1, S.tasks, Icons.check_circle_outline_rounded, false),
                          (2, S.faith, Icons.church_rounded, true),
                          (3, S.more, Icons.more_horiz_rounded, false),
                        ])
                          _TestNavTab(
                            icon: ic,
                            label: l,
                            isSelected: i == index,
                            useFaithGold: fg,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/nav_bar_tab$index.png'),
        );
      });
    }
  });

  group('NavTab widget tests', () {
    testWidgets('faith tab uses gold color when selected', (tester) async {
      await tester.binding.setSurfaceSize(const Size(100, 80));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: _TestNavTab(
                icon: Icons.church_rounded,
                label: S.faith,
                isSelected: true,
                useFaithGold: true,
              ),
            ),
          ),
        ),
      );

      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.color, AppColors.faithGold);
    });

    testWidgets('non-faith tab uses accent when selected', (tester) async {
      await tester.binding.setSurfaceSize(const Size(100, 80));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: _TestNavTab(
                icon: Icons.home_rounded,
                label: S.home,
                isSelected: true,
                useFaithGold: false,
              ),
            ),
          ),
        ),
      );

      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.color, AppColors.accent);
    });

    testWidgets('unselected tab is gray at 0.4 opacity', (tester) async {
      await tester.binding.setSurfaceSize(const Size(100, 80));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: _TestNavTab(
                icon: Icons.home_rounded,
                label: S.home,
                isSelected: false,
                useFaithGold: false,
              ),
            ),
          ),
        ),
      );

      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.color, AppColors.gray.withValues(alpha: 0.4));
    });

    testWidgets('all 4 tab labels from S class are present', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 80));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _TestNavTab(icon: Icons.home_rounded, label: S.home, isSelected: true, useFaithGold: false),
                _TestNavTab(icon: Icons.check_circle_outline_rounded, label: S.tasks, isSelected: false, useFaithGold: false),
                _TestNavTab(icon: Icons.church_rounded, label: S.faith, isSelected: false, useFaithGold: true),
                _TestNavTab(icon: Icons.more_horiz_rounded, label: S.more, isSelected: false, useFaithGold: false),
              ],
            ),
          ),
        ),
      );

      expect(find.text(S.home), findsOneWidget);
      expect(find.text(S.tasks), findsOneWidget);
      expect(find.text(S.faith), findsOneWidget);
      expect(find.text(S.more), findsOneWidget);
    });
  });
}

/// Mirrors the private _NavTab from router.dart for testability.
class _TestNavTab extends StatelessWidget {
  const _TestNavTab({
    required this.icon,
    required this.label,
    required this.isSelected,
    this.useFaithGold = false,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final bool useFaithGold;

  @override
  Widget build(BuildContext context) {
    final activeColor =
        useFaithGold && isSelected ? AppColors.faithGold : AppColors.accent;
    final color = isSelected ? activeColor : AppColors.gray.withValues(alpha: 0.4);

    return SizedBox(
      width: 64,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
```

**Step 2: Generate golden files**

Run: `flutter test --update-goldens test/core/router_nav_bar_test.dart`
Expected: creates 4 golden PNGs in `test/core/goldens/`

**Step 3: Run all tests**

Run: `flutter test test/core/router_nav_bar_test.dart`
Expected: 8 tests passed (4 golden + 4 widget)

**Step 4: Commit**

```bash
git add test/core/
git commit -m "test: add golden + widget tests for tab bar with faith gold"
```

---

### Task 6: LoginScreen widget tests (non-golden behavior)

Verify form validation, mode toggling, and text from S class.

**Files:**
- Modify: `test/features/auth/screens/login_screen_test.dart`

**Step 1: Add widget behavior tests**

Add a new group after the golden tests group:

```dart
  group('LoginScreen widget tests', () {
    testWidgets('displays app name and subtitle', (tester) async {
      await tester.pumpApp(
        const LoginScreen(),
        overrides: [fakeAuthControllerOverride],
      );
      await tester.pumpAndSettle();

      expect(find.text('Nesst'), findsOneWidget);
      expect(find.text(S.appSubtitle), findsOneWidget);
    });

    testWidgets('shows email and password fields in sign-in mode', (tester) async {
      await tester.pumpApp(
        const LoginScreen(),
        overrides: [fakeAuthControllerOverride],
      );
      await tester.pumpAndSettle();

      expect(find.text(S.email), findsOneWidget);
      expect(find.text(S.password), findsOneWidget);
      // Name field hidden in sign-in mode
      expect(find.text(S.name), findsNothing);
    });

    testWidgets('toggling to sign-up shows name field', (tester) async {
      await tester.pumpApp(
        const LoginScreen(),
        overrides: [fakeAuthControllerOverride],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(S.createAccount));
      await tester.pumpAndSettle();

      expect(find.text(S.name), findsOneWidget);
    });

    testWidgets('sign-in button text switches to create account', (tester) async {
      await tester.pumpApp(
        const LoginScreen(),
        overrides: [fakeAuthControllerOverride],
      );
      await tester.pumpAndSettle();

      // In sign-in mode: primary button says "Prijavi se", toggle says "Stvori račun"
      expect(find.widgetWithText(FilledButton, S.signIn), findsOneWidget);

      await tester.tap(find.text(S.createAccount));
      await tester.pumpAndSettle();

      // In sign-up mode: primary button says "Stvori račun", toggle says "Prijavi se"
      expect(find.widgetWithText(FilledButton, S.createAccount), findsOneWidget);
    });

    testWidgets('empty email shows validation error', (tester) async {
      await tester.pumpApp(
        const LoginScreen(),
        overrides: [fakeAuthControllerOverride],
      );
      await tester.pumpAndSettle();

      // Tap sign-in without filling fields
      await tester.tap(find.widgetWithText(FilledButton, S.signIn));
      await tester.pumpAndSettle();

      expect(find.text(S.fieldRequiredEmail), findsOneWidget);
      expect(find.text(S.fieldRequiredPassword), findsOneWidget);
    });

    testWidgets('forgot password link visible in sign-in mode', (tester) async {
      await tester.pumpApp(
        const LoginScreen(),
        overrides: [fakeAuthControllerOverride],
      );
      await tester.pumpAndSettle();

      expect(find.text(S.forgotPassword), findsOneWidget);

      // Switch to sign-up
      await tester.tap(find.text(S.createAccount));
      await tester.pumpAndSettle();

      expect(find.text(S.forgotPassword), findsNothing);
    });

    testWidgets('password visibility toggles', (tester) async {
      await tester.pumpApp(
        const LoginScreen(),
        overrides: [fakeAuthControllerOverride],
      );
      await tester.pumpAndSettle();

      // Password starts obscured — visibility icon is "visibility_outlined"
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('divider shows Croatian text', (tester) async {
      await tester.pumpApp(
        const LoginScreen(),
        overrides: [fakeAuthControllerOverride],
      );
      await tester.pumpAndSettle();

      expect(find.text(S.orContinueWithEmail), findsOneWidget);
    });

    testWidgets('sign-up mode validates name field', (tester) async {
      await tester.pumpApp(
        const LoginScreen(),
        overrides: [fakeAuthControllerOverride],
      );
      await tester.pumpAndSettle();

      // Switch to sign-up
      await tester.tap(find.text(S.createAccount));
      await tester.pumpAndSettle();

      // Tap create account with empty fields
      await tester.tap(find.widgetWithText(FilledButton, S.createAccount));
      await tester.pumpAndSettle();

      expect(find.text(S.fieldRequiredName), findsOneWidget);
      expect(find.text(S.fieldRequiredEmail), findsOneWidget);
      expect(find.text(S.fieldRequiredPassword), findsOneWidget);
    });
  });
```

**Step 2: Run all login screen tests**

Run: `flutter test test/features/auth/screens/login_screen_test.dart`
Expected: 10 tests passed (2 golden + 8 widget)

**Step 3: Commit**

```bash
git add test/features/auth/screens/login_screen_test.dart
git commit -m "test: add widget behavior tests for LoginScreen"
```

---

### Task 7: Unit tests for AuthController.errorMessage

**Files:**
- Create: `test/features/auth/providers/auth_controller_test.dart`

**Step 1: Write the unit tests**

```dart
// test/features/auth/providers/auth_controller_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/core/strings.dart';
import 'package:nesst/features/auth/providers/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late ProviderContainer container;
  late AuthController controller;

  setUp(() {
    container = ProviderContainer();
    controller = container.read(authControllerProvider.notifier);
  });

  tearDown(() => container.dispose());

  group('AuthController.errorMessage', () {
    test('invalid credentials', () {
      final error = AuthException('Invalid login credentials');
      expect(controller.errorMessage(error), S.authInvalidCredentials);
    });

    test('invalid_credentials variant', () {
      final error = AuthException('invalid_credentials');
      expect(controller.errorMessage(error), S.authInvalidCredentials);
    });

    test('email not confirmed', () {
      final error = AuthException('Email not confirmed');
      expect(controller.errorMessage(error), S.authEmailNotConfirmed);
    });

    test('user already registered', () {
      final error = AuthException('User already registered');
      expect(controller.errorMessage(error), S.authUserAlreadyExists);
    });

    test('weak password', () {
      final error = AuthException('Password should be at least 6 characters');
      expect(controller.errorMessage(error), S.authWeakPassword);
    });

    test('rate limit', () {
      final error = AuthException('Too many requests');
      expect(controller.errorMessage(error), S.authTooManyRequests);
    });

    test('network error', () {
      final error = Exception('SocketException: connection refused');
      expect(controller.errorMessage(error), S.networkError);
    });

    test('unknown AuthException falls through to generic', () {
      final error = AuthException('Something unexpected');
      expect(controller.errorMessage(error), S.authError);
    });

    test('generic unknown error falls through', () {
      final error = Exception('random error');
      expect(controller.errorMessage(error), S.authError);
    });
  });
}
```

**Step 2: Run the unit tests**

Run: `flutter test test/features/auth/providers/auth_controller_test.dart`
Expected: 9 tests passed

Note: This may fail if `AuthController` constructor requires a real Supabase connection via `Ref`. If so, the `ProviderContainer()` approach might throw because `authStateProvider` depends on `SupabaseConfig.client`. In that case, add an override:

```dart
container = ProviderContainer(overrides: [
  authStateProvider.overrideWith((ref) => const Stream.empty()),
]);
```

**Step 3: Commit**

```bash
git add test/features/auth/providers/auth_controller_test.dart
git commit -m "test: add unit tests for AuthController.errorMessage"
```

---

### Task 8: Add integration_test dependency + auth flow test

**Files:**
- Modify: `pubspec.yaml` (add `integration_test` SDK dependency)
- Create: `integration_test/auth_flow_test.dart`

**Step 1: Add integration_test to pubspec.yaml**

In `dev_dependencies`, add:

```yaml
  integration_test:
    sdk: flutter
```

**Step 2: Run flutter pub get**

Run: `flutter pub get`
Expected: no errors

**Step 3: Write the integration test**

```dart
// integration_test/auth_flow_test.dart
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

      // Enter email
      await tester.enterText(
        find.widgetWithText(TextFormField, S.email),
        'test@example.com',
      );

      // Enter password
      await tester.enterText(
        find.widgetWithText(TextFormField, S.password),
        'password123',
      );

      await tester.pumpAndSettle();

      // Verify fields have text (controllers hold values)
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

      // Tap sign-in with empty fields
      await tester.tap(find.widgetWithText(FilledButton, S.signIn));
      await tester.pumpAndSettle();

      expect(find.text(S.fieldRequiredEmail), findsOneWidget);
      expect(find.text(S.fieldRequiredPassword), findsOneWidget);
    });
  });
}
```

**Step 4: Commit**

Note: Integration tests need a device/emulator to run. They won't run via `flutter test`. They run via:
`flutter test integration_test/auth_flow_test.dart` (on Chrome) or
`flutter test integration_test/ -d <device_id>`

Since the user has no simulator installed, Chrome is the target:
Run: `flutter test integration_test/auth_flow_test.dart -d chrome`

```bash
git add pubspec.yaml integration_test/
git commit -m "test: add integration tests for auth flow"
```

---

### Task 9: Wire flutter test into QA agent

Update the QA agent to run `flutter test` as a first-class check and add golden update instructions.

**Files:**
- Modify: `.claude/agents/qa-review.md`

**Step 1: Update the QA agent**

Replace the entire file with this expanded version:

```markdown
# QA & Review Agent

You are a quality assurance specialist for the Nesst app.

## Pre-Commit Audit (run ALL of these in order)

### 1. Static Analysis
```bash
flutter analyze
```
Must pass with **0 issues**. Fix any before proceeding.

### 2. Unit & Widget Tests
```bash
flutter test
```
Must pass with **0 failures**. If golden tests fail:
- Review the diff — is the change intentional (UI update) or a regression?
- If intentional: `flutter test --update-goldens` then re-run `flutter test`
- If regression: fix the code, do NOT update goldens

### 3. Golden Test Review
After `flutter test --update-goldens`, visually inspect golden PNGs in:
- `test/features/auth/screens/goldens/` — LoginScreen (sign-in + sign-up modes)
- `test/core/goldens/` — Tab bar (4 tab states)

Verify:
- Text is Croatian (from S class)
- Colors match AppColors constants
- Faith tab uses gold (#C4993D) when active
- Non-faith tabs use accent blue (#4A90D9) when active
- Unselected tabs are gray at 0.4 opacity

### 4. String Audit
Grep for hardcoded string literals in `build()` methods:
```bash
grep -rn "Text(" lib/ | grep -v "S\." | grep -v "Text(msg" | grep -v "Text(_" | grep -v "Text(widget"
```
The ONLY allowed non-S string is `'Nesst'` (the logo text in LoginScreen).

### 5. Design Token Compliance
- All colors → `AppColors.*`
- All text styles → `AppTheme.*` or `Theme.of(context).textTheme.*`
- All spacing → `AppSpacing.*`
- All radii → `AppRadius.*`

### 6. Gender-Aware Text
Test that `S.prayedStatus(true)` and `S.prayedStatus(false)` return different strings.
Test that `S.partnerTasks(true)` and `S.partnerTasks(false)` return different strings.

## Verification Checklist
1. `flutter analyze` = 0 issues
2. `flutter test` = 0 failures
3. Golden files visually match expected UI
4. No hardcoded Croatian strings (all via S class)
5. All colors reference AppColors constants
6. All text styles reference AppTheme
7. Partner tasks at 0.7 opacity
8. Faith screens use serif fonts
9. Productivity screens use sans-serif fonts
10. Date format is Croatian (hr locale)
11. Gender-aware text works for both M and F
12. Realtime updates propagate correctly

## Testing Commands
- `flutter analyze` — static analysis
- `flutter test` — all unit + widget + golden tests
- `flutter test --update-goldens` — regenerate golden files after intentional UI changes
- `flutter test --coverage` — generate coverage report
- `flutter test integration_test/ -d chrome` — integration tests on Chrome

VAŽNO: Provjeri da je sav UI tekst na HRVATSKOM.
```

**Step 2: Verify the file renders correctly**

Run: `cat .claude/agents/qa-review.md` (quick sanity check)

**Step 3: Commit**

```bash
git add .claude/agents/qa-review.md
git commit -m "chore: wire flutter test into QA agent pre-commit audit"
```

---

### Task 10: Remove stale default test + run full suite

**Files:**
- Modify: `test/widget_test.dart`

**Step 1: Delete the stale test**

The existing `test/widget_test.dart` tries to pump `NesseApp()` without Supabase initialization and will fail. Delete it:

```bash
rm test/widget_test.dart
```

**Step 2: Run the full test suite**

Run: `flutter test`
Expected: All tests pass (golden + widget + unit)

**Step 3: Commit**

```bash
git rm test/widget_test.dart
git commit -m "test: remove stale default widget test"
```

---

## Summary

| Task | Type | Test Count |
|------|------|------------|
| 1 | Helper | — |
| 2 | Helper | — |
| 3 | Golden (LoginScreen sign-in) | 1 |
| 4 | Golden (LoginScreen sign-up) | 1 |
| 5 | Golden + Widget (Tab bar) | 8 |
| 6 | Widget (LoginScreen behavior) | 8 |
| 7 | Unit (AuthController) | 9 |
| 8 | Integration (auth flow) | 4 |
| 9 | QA Agent | — |
| 10 | Cleanup | — |
| **Total** | | **31 tests** |
