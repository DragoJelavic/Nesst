import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase_client.dart';
import 'auth_provider.dart';

/// Generates a 6-char alphanumeric invite code.
String _generateInviteCode() {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final rng = Random.secure();
  return List.generate(6, (_) => chars[rng.nextInt(chars.length)]).join();
}

/// Creates a couple row with an invite code, sets current user's couple_id.
/// Returns the invite code string.
final createCoupleProvider = Provider<Future<String> Function()>((ref) {
  return () async {
    final client = SupabaseConfig.client;
    final userId = client.auth.currentUser!.id;
    final code = _generateInviteCode();

    // Insert couple with invite code
    final coupleRow = await client.from('couples').insert({
      'invite_code': code,
      'user1_id': userId,
    }).select().single();

    final coupleId = coupleRow['id'] as String;

    // Update current user's profile with couple_id
    await client.from('profiles').update({
      'couple_id': coupleId,
    }).eq('id', userId);

    // Invalidate user provider to refresh
    ref.invalidate(currentUserProvider);

    return code;
  };
});

/// Joins an existing couple using an invite code.
/// Calls the join_couple RPC function.
final joinCoupleProvider =
    Provider<Future<void> Function(String code)>((ref) {
  return (code) async {
    final client = SupabaseConfig.client;
    final userId = client.auth.currentUser!.id;

    await client.rpc('join_couple', params: {
      'p_invite_code': code,
      'p_user_id': userId,
    });

    ref.invalidate(currentUserProvider);
  };
});

/// Updates profile name and gender.
final updateProfileProvider =
    Provider<Future<void> Function({required String name, required String gender})>(
        (ref) {
  return ({required String name, required String gender}) async {
    final client = SupabaseConfig.client;
    final userId = client.auth.currentUser!.id;

    await client.from('profiles').update({
      'name': name,
      'gender': gender,
    }).eq('id', userId);

    ref.invalidate(currentUserProvider);
  };
});

/// Realtime stream that watches for partner joining the couple.
/// Emits true once user2_id is populated on the couple row.
final partnerJoinedProvider =
    StreamProvider.family<bool, String>((ref, coupleId) {
  return SupabaseConfig.client
      .from('couples')
      .stream(primaryKey: ['id'])
      .eq('id', coupleId)
      .map((rows) {
        if (rows.isEmpty) return false;
        return rows.first['user2_id'] != null;
      });
});
