import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:horelia_data/src/config/supabase_config.dart';
import 'package:horelia_data/src/session/browser_session_storage.dart';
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
  /// [sessionStorage] replaces where the session is kept, such as the
  /// [PanelSessionStorage] of Horélia Negócios (spec 010, FR-028); by
  /// default, the secure storage. With [build], every call carries the
  /// [buildHeader] with it, so the back end refuses a panel older than the
  /// minimum (`client_outdated`, ADR-0040); without it, nothing is added.
  ///
  /// [storage] exists for tests.
  static Future<SupabaseClient> initialize(
    SupabaseConfig config, {
    LocalStorage? sessionStorage,
    int? build,
    FlutterSecureStorage? storage,
  }) async {
    final supabase = await Supabase.initialize(
      url: config.url,
      publishableKey: config.publishableKey,
      headers: headers(build: build),
      authOptions: authOptions(
        sessionStorage: sessionStorage,
        storage: storage,
      ),
      debug: false,
    );
    return supabase.client;
  }

  /// The header with the build number of the app (spec 010, data-model,
  /// `private.client_build_ok`).
  static const String buildHeader = 'x-horelia-build';

  /// The headers [initialize] adds to every call: the [buildHeader] when
  /// [build] is given, nothing otherwise (the client app and the admin
  /// tool).
  static Map<String, String>? headers({int? build}) =>
      build == null ? null : {buildHeader: '$build'};

  /// The Auth options of [initialize].
  static FlutterAuthClientOptions authOptions({
    LocalStorage? sessionStorage,
    FlutterSecureStorage? storage,
  }) => FlutterAuthClientOptions(
    localStorage: sessionStorage ?? SecureSessionStorage(storage),
    pkceAsyncStorage: SecurePkceStorage(storage),
    detectSessionInUri: false,
  );
}
