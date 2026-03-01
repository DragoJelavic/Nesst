import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/core/strings.dart';
import 'package:nesst/features/auth/providers/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late ProviderContainer container;
  late AuthController controller;

  setUp(() {
    // Override authStateProvider to avoid Supabase dependency.
    // AuthState is from supabase_flutter (gotrue); an empty stream suffices
    // since we only test the pure errorMessage() method.
    container = ProviderContainer(overrides: [
      authStateProvider.overrideWith(
        (ref) => const Stream<AuthState>.empty(),
      ),
    ]);
    controller = container.read(authControllerProvider.notifier);
  });

  tearDown(() => container.dispose());

  group('AuthController.errorMessage', () {
    test('maps "Invalid login credentials" to S.authInvalidCredentials', () {
      final error = AuthException('Invalid login credentials');
      expect(controller.errorMessage(error), S.authInvalidCredentials);
    });

    test('maps "invalid_credentials" variant to S.authInvalidCredentials', () {
      final error = AuthException('invalid_credentials');
      expect(controller.errorMessage(error), S.authInvalidCredentials);
    });

    test('maps "Email not confirmed" to S.authEmailNotConfirmed', () {
      final error = AuthException('Email not confirmed');
      expect(controller.errorMessage(error), S.authEmailNotConfirmed);
    });

    test('maps "User already registered" to S.authUserAlreadyExists', () {
      final error = AuthException('User already registered');
      expect(controller.errorMessage(error), S.authUserAlreadyExists);
    });

    test('maps "weak password" to S.authWeakPassword', () {
      final error = AuthException('weak password');
      expect(controller.errorMessage(error), S.authWeakPassword);
    });

    test('maps "Password should be at least 6 characters" to S.authWeakPassword',
        () {
      final error =
          AuthException('Password should be at least 6 characters');
      expect(controller.errorMessage(error), S.authWeakPassword);
    });

    test('maps "rate limit" to S.authTooManyRequests', () {
      final error = AuthException('rate limit exceeded');
      expect(controller.errorMessage(error), S.authTooManyRequests);
    });

    test('maps "Too many requests" to S.authTooManyRequests', () {
      final error = AuthException('Too many requests');
      expect(controller.errorMessage(error), S.authTooManyRequests);
    });

    test('maps unknown AuthException to S.authError', () {
      final error = AuthException('Something unexpected happened');
      expect(controller.errorMessage(error), S.authError);
    });

    test('maps error containing "network" to S.networkError', () {
      final error = Exception('network timeout');
      expect(controller.errorMessage(error), S.networkError);
    });

    test('maps error containing "SocketException" to S.networkError', () {
      final error = Exception('SocketException: connection refused');
      expect(controller.errorMessage(error), S.networkError);
    });

    test('maps generic unknown error to S.authError', () {
      final error = Exception('random error');
      expect(controller.errorMessage(error), S.authError);
    });

    test('maps a non-Exception object to S.authError', () {
      const error = 'some string error';
      expect(controller.errorMessage(error), S.authError);
    });
  });
}
