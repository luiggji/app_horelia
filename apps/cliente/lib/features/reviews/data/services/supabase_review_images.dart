import 'package:flutter/widgets.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/reviews/data/services/reviews_service.dart';
import 'package:horelia_cliente/features/reviews/ui/review_images.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [ReviewImages] of the Supabase Storage. The bucket `review-media` is
/// private: a file at `<storage>/object/authenticated/review-media/...`
/// opens with the publishable key and, with an account on the app, her
/// session; a guest reads with the key alone, which is enough for a public
/// photo. Its read policy decides who sees each file. Never a signed
/// address (contracts/app.md). Any other address goes without headers, and
/// the demonstration photos are assets.
class SupabaseReviewImages implements ReviewImages {
  /// [storageUrl] is the storage of the project (`.../storage/v1`);
  /// [accessToken] gives the token of the session now (it changes), null
  /// for a guest.
  SupabaseReviewImages({
    required String storageUrl,
    required String publishableKey,
    required this.accessToken,
  }) : _prefix = objectPrefix(storageUrl),
       publishableKey = publishableKey.trim();

  /// From the client of the app and the key of the build, as
  /// `SupabaseConfig` reads it.
  factory SupabaseReviewImages.supabase(
    SupabaseClient client, {
    required String publishableKey,
  }) => SupabaseReviewImages(
    storageUrl: client.storage.url,
    publishableKey: publishableKey,
    accessToken: () => client.auth.currentSession?.accessToken,
  );

  final String _prefix;

  /// The key of the build; never a secret one.
  final String publishableKey;

  /// The token of the session now; null for a guest.
  final String? Function() accessToken;

  /// Where the files of the bucket are read, with the session.
  static String objectPrefix(String storageUrl) {
    final base = storageUrl.endsWith('/')
        ? storageUrl.substring(0, storageUrl.length - 1)
        : storageUrl;
    return '$base/object/authenticated/${ReviewsService.bucket}/';
  }

  /// The address of the file [path] the database gave, or empty (a calm
  /// surface) for one that is not a plain name at the root of the bucket:
  /// the files are `<uuid>.jpg`, so a folder, a way up or an absolute path
  /// is never asked for, and the name is encoded.
  static String objectUrl(String storageUrl, String path) {
    if (path.isEmpty ||
        path == '.' ||
        path.contains('/') ||
        path.contains(r'\') ||
        path.contains('..')) {
      return '';
    }
    return '${objectPrefix(storageUrl)}${Uri.encodeComponent(path)}';
  }

  /// The headers that open [url] now; empty for an address that is not a
  /// photo of a review.
  Map<String, String> headersFor(String url) {
    if (publishableKey.isEmpty || !url.startsWith(_prefix)) return const {};
    return {
      'apikey': publishableKey,
      'Authorization': 'Bearer ${accessToken() ?? publishableKey}',
    };
  }

  @override
  ImageProvider of(String url) {
    if (!url.startsWith('http')) return imageFromRef(url);
    final headers = headersFor(url);
    return headers.isEmpty
        ? NetworkImage(url)
        : NetworkImage(url, headers: headers);
  }
}
