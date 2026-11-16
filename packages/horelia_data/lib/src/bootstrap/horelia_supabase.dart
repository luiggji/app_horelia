import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:horelia_data/src/config/supabase_config.dart';
import 'package:horelia_data/src/session/secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Starts Supabase the way every Horélia app needs it.
abstract final class HoreliaSupabase {
  /// Initializes Supabase once and returns the client.
  ///
  /// - Uses the publishable key from [config] (never the secret one).
  /// - Signs in with the PKCE flow, which Google and Apple sign-in need on
  ///   mobile.
  /// - Keeps the session and the PKCE verifier in secure storage.
  ///
  /// [storage] and [detectSessionInUri] exist for tests.
  static Future<SupabaseClient> initialize(
    SupabaseConfig config, {
    FlutterSecureStorage? storage,
    bool detectSessionInUri = true,
  }) async {
    final supabase = await Supabase.initialize(
      url: config.url,
      publishableKey: config.publishableKey,
      authOptions: FlutterAuthClientOptions(
        localStorage: SecureSessionStorage(storage),
        pkceAsyncStorage: SecurePkceStorage(storage),
        detectSessionInUri: detectSessionInUri,
      ),
      debug: false,
    );
    return supabase.client;
  }
}
