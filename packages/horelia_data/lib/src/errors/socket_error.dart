/// Whether an error is a socket error of the device's network.
///
/// `dart:io` does not exist on the web (the Negócios app runs in the browser,
/// ADR-0013), so the check is picked per platform. On the web, network errors
/// arrive as `ClientException` from the `http` package.
library;

export 'socket_error_stub.dart' if (dart.library.io) 'socket_error_io.dart';
