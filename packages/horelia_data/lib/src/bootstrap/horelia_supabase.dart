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
  /// - Never reads a session from a link: no sign-in of the apps uses one
  ///   (the code goes by e-mail without a link, Google and Apple use the
  ///   native window), so a link cannot sign anybody in (spec 003, R15, R23).
  ///
  /// [storage] exists for tests.
  static Future<SupabaseClient> initialize(
    SupabaseConfig config, {
    FlutterSecureStorage? storage,
  }) async {
    final supabase = await Supabase.initialize(
      url: config.url,
      publishableKey: config.publishableKey,
      authOptions: authOptions(storage: storage),
      debug: false,
    );
    return supabase.client;
  }

  /// The Auth options of [initialize].
  static FlutterAuthClientOptions authOptions({
    FlutterSecureStorage? storage,
  }) => FlutterAuthClientOptions(
    localStorage: SecureSessionStorage(storage),
    pkceAsyncStorage: SecurePkceStorage(storage),
    detectSessionInUri: false,
  );
}
