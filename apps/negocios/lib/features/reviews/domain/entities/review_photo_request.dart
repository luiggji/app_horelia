import 'package:meta/meta.dart';

/// Where a photo of a review is read and the headers that open it: the
/// publishable key and the session of who is signed in, never a signed
/// address nor a secret key (rpc-salao-e-admin.md; the bucket is private).
@immutable
class ReviewPhotoRequest {
  const ReviewPhotoRequest({required this.url, required this.headers});

  final Uri url;
  final Map<String, String> headers;

  @override
  bool operator ==(Object other) =>
      other is ReviewPhotoRequest &&
      other.url == url &&
      _sameHeaders(other.headers, headers);

  @override
  int get hashCode => Object.hash(
    url,
    Object.hashAllUnordered(headers.entries.map((e) => '${e.key}=${e.value}')),
  );

  static bool _sameHeaders(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
}
