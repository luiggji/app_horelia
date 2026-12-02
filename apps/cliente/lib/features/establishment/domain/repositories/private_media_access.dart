/// How the app opens a file of a private bucket, such as the photos of the
/// reviews (spec 007, `review-media`): the read policy of the bucket
/// decides, from the publishable key and the session of whoever is on the
/// app. Never a signed address (contracts/app.md).
abstract interface class PrivateMediaAccess {
  /// Nothing to add: the demonstration photos and any public address.
  static const PrivateMediaAccess none = _NoPrivateMediaAccess();

  /// The headers that open [url] now; empty for an address that is not of a
  /// private bucket.
  Map<String, String> headersFor(String url);
}

class _NoPrivateMediaAccess implements PrivateMediaAccess {
  const _NoPrivateMediaAccess();

  @override
  Map<String, String> headersFor(String url) => const {};
}
