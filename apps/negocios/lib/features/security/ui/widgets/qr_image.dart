/// The QR of the authenticator app, the `data:image/svg+xml` the Auth
/// answers, in an `<img>` of the page on the web (contracts/app.md); off
/// the web (tests) a plain box.
library;

export 'qr_image_stub.dart' if (dart.library.js_interop) 'qr_image_web.dart';
