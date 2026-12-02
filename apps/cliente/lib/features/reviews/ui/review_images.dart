import 'package:flutter/widgets.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';

/// Opens the photos of the reviews (spec 007) on CLI-44 and on the
/// "Avaliações" tab of a place. The screens take it from the page that
/// builds them, which gets it from the DI: on the database the photos live
/// in a private bucket, and only its implementation in `data/` knows how
/// they open.
abstract interface class ReviewImages {
  /// Only assets and plain addresses: the demonstration, and the tests.
  static const ReviewImages plain = _PlainReviewImages();

  /// The image at [url]: a calm surface when there is none.
  ImageProvider of(String url);
}

class _PlainReviewImages implements ReviewImages {
  const _PlainReviewImages();

  @override
  ImageProvider of(String url) => imageFromRef(url);
}
