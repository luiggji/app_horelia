import 'package:flutter/widgets.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Opens the photos of the reviews (spec 007). The bucket `review-media` is
/// private: its authenticated address takes the publishable key and, with
/// a session, her token, and its read policy decides who sees each file.
/// Demonstration photos are assets.
class ReviewImages {
  /// [_headers] gives the headers of the moment (the token changes).
  const ReviewImages(this._headers);

  /// Over the Supabase client: its key and the token of the session.
  factory ReviewImages.supabase(SupabaseClient client) => ReviewImages(() {
    final token = client.auth.currentSession?.accessToken;
    return {
      ...client.headers,
      'Authorization': ?(token == null ? null : 'Bearer $token'),
    };
  });

  /// Only assets and plain addresses: the demonstration.
  static const ReviewImages plain = ReviewImages(_none);

  static Map<String, String> _none() => const {};

  final Map<String, String> Function() _headers;

  /// The image at [url].
  ImageProvider of(String url) {
    if (!url.startsWith('http')) return imageFromRef(url);
    final headers = _headers();
    return headers.isEmpty
        ? NetworkImage(url)
        : NetworkImage(url, headers: headers);
  }
}
