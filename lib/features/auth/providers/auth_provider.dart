import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/strings.dart';
import '../../../core/supabase_client.dart';
import '../models/app_user.dart';

/// Streams Supabase auth state changes.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return SupabaseConfig.client.auth.onAuthStateChange;
});

/// Fetches the current user's profile from the profiles table.
final currentUserProvider = FutureProvider<AppUser?>((ref) async {
  final authState = ref.watch(authStateProvider);
  final session = authState.valueOrNull?.session;
  if (session == null) return null;

  final userId = session.user.id;

  final response = await SupabaseConfig.client
      .from('profiles')
      .select()
      .eq('id', userId)
      .single();

  return AppUser.fromSupabase(session.user, response);
});

/// Auth controller for sign-in, sign-up, sign-out, and password reset.
final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref);
});

class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._ref) : super(const AsyncData(null));

  final Ref _ref;
  SupabaseClient get _client => SupabaseConfig.client;

  Future<void> signInWithApple() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final rawNonce = generateNonce();
      final hashedNonce =
          sha256.convert(utf8.encode(rawNonce)).toString();

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      final idToken = credential.identityToken;
      if (idToken == null) {
        throw AuthException(S.authAppleSignInFailed);
      }

      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.apple,
        idToken: idToken,
        nonce: rawNonce,
      );
    });
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    });
  }

  Future<void> signUpWithEmail(
      String email, String password, String name) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );
    });
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _client.auth.signOut();
      _ref.invalidate(currentUserProvider);
    });
  }

  Future<void> resetPassword(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _client.auth.resetPasswordForEmail(email);
    });
  }

  /// Maps Supabase auth errors to Croatian user-facing messages.
  String errorMessage(Object error) {
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials') ||
          msg.contains('invalid_credentials')) {
        return S.authInvalidCredentials;
      }
      if (msg.contains('email not confirmed')) {
        return S.authEmailNotConfirmed;
      }
      if (msg.contains('user already registered')) {
        return S.authUserAlreadyExists;
      }
      if (msg.contains('weak password') ||
          msg.contains('password should be')) {
        return S.authWeakPassword;
      }
      if (msg.contains('rate limit') || msg.contains('too many requests')) {
        return S.authTooManyRequests;
      }
      return S.authError;
    }
    if (error.toString().contains('network') ||
        error.toString().contains('SocketException')) {
      return S.networkError;
    }
    return S.authError;
  }
}
