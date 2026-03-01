import 'package:nesst/features/auth/providers/auth_provider.dart';

/// A fake AuthController that does nothing — for widget/golden tests
/// that only need to render the screen without calling Supabase.
class FakeAuthController extends AuthController {
  FakeAuthController(super.ref);

  @override
  Future<void> signInWithApple() async {}

  @override
  Future<void> signInWithEmail(String email, String password) async {}

  @override
  Future<void> signUpWithEmail(
      String email, String password, String name) async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<void> resetPassword(String email) async {}
}

/// Provider override that swaps the real AuthController with the fake.
final fakeAuthControllerOverride = authControllerProvider.overrideWith(
  (ref) => FakeAuthController(ref),
);
