import 'package:flutter/widgets.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/reviews/data/services/reviews_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Opens the photos of the reviews (spec 007), on CLI-44 and on the
/// "Avaliações" tab of a place. The bucket `review-media` is private: a file
/// at `<storage>/object/authenticated/review-media/...` opens with the
/// publishable key and, with an account on the app, her session; a guest
/// reads with the key alone, which is enough for a public photo. Its read
/// policy decides who sees each file. Never a signed address
/// (contracts/app.md). Any other address goes without headers, and the
/// demonstration photos are assets.
class ReviewImages {
  /// [storageUrl] is the storage of the project (`.../storage/v1`);
  /// [accessToken] gives the token of the session now (it changes), null
  /// for a guest.
  ReviewImages({
    required String storageUrl,
    required this.publishableKey,
    required this.accessToken,
  }) : _prefix = '$storageUrl/object/authenticated/${ReviewsService.bucket}/';

  /// From the client of the app and the key of the build
  /// (`SUPABASE_PUBLISHABLE_KEY`).
  factory ReviewImages.supabase(
    SupabaseClient client, {
    required String publishableKey,
  }) => ReviewImages(
    storageUrl: client.storage.url,
    publishableKey: publishableKey,
    accessToken: () => client.auth.currentSession?.accessToken,
  );

  const ReviewImages._plain()
    : _prefix = null,
      publishableKey = '',
      accessToken = _noToken;

  /// Only assets and plain addresses: the demonstration.
  static const ReviewImages plain = ReviewImages._plain();

  static String? _noToken() => null;

  final String? _prefix;

  /// The key of the build; never a secret one.
  final String publishableKey;

  /// The token of the session now; null for a guest.
  final String? Function() accessToken;

  /// The headers that open [url] now; empty for an address that is not a
  /// photo of a review.
  Map<String, String> headersFor(String url) {
    final prefix = _prefix;
    if (prefix == null || publishableKey.isEmpty || !url.startsWith(prefix)) {
      return const {};
    }
    return {
      'apikey': publishableKey,
      'Authorization': 'Bearer ${accessToken() ?? publishableKey}',
    };
  }

  /// The image at [url]: a calm surface when there is none.
  ImageProvider of(String url) {
    if (!url.startsWith('http')) return imageFromRef(url);
    final headers = headersFor(url);
    return headers.isEmpty
        ? NetworkImage(url)
        : NetworkImage(url, headers: headers);
  }
}
