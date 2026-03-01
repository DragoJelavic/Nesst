import 'package:supabase_flutter/supabase_flutter.dart';

/// Initialize in main.dart before runApp.
/// Replace with your real Supabase URL and anon key.
class SupabaseConfig {
  SupabaseConfig._();

  // TODO: Replace with your Supabase project credentials
  static const supabaseUrl = 'YOUR_SUPABASE_URL';
  static const supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
