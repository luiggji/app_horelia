/// Reduces a photo to a JPEG no wider nor taller than a side, in the
/// browser's `canvas` (ADR-0037). Off the web it cannot reduce.
library;

export 'photo_reducer_stub.dart'
    if (dart.library.js_interop) 'photo_reducer_web.dart';
