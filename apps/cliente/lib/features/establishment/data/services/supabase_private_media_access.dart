import 'package:horelia_cliente/features/establishment/domain/repositories/private_media_access.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [PrivateMediaAccess] of the Supabase Storage: a file at
/// `<storage>/object/authenticated/...` opens with the publishable key and,
/// with an account on the app, her session; a guest reads with the key
/// alone, which is enough for a public photo (spec 007, `review-media`).
/// Any other address gets nothing.
class SupabasePrivateMediaAccess implements PrivateMediaAccess {
  SupabasePrivateMediaAccess({
    required String storageUrl,
    required this.publishableKey,
    required this.accessToken,
  }) : _prefix = '$storageUrl/object/authenticated/';

  /// From the client of the app.
  factory SupabasePrivateMediaAccess.client(
    SupabaseClient client, {
    required String publishableKey,
  }) => SupabasePrivateMediaAccess(
    storageUrl: client.storage.url,
    publishableKey: publishableKey,
    accessToken: () => client.auth.currentSession?.accessToken,
  );

  final String _prefix;

  /// The key of the build (`SUPABASE_PUBLISHABLE_KEY`); never a secret one.
  final String publishableKey;

  /// The token of the session now; null for a guest.
  final String? Function() accessToken;

  @override
  Map<String, String> headersFor(String url) {
    if (publishableKey.isEmpty || !url.startsWith(_prefix)) return const {};
    return {
      'apikey': publishableKey,
      'Authorization': 'Bearer ${accessToken() ?? publishableKey}',
    };
  }
}
