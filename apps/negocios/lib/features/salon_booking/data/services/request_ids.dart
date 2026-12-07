import 'dart:math';

/// Makes the id of one booking request (`p_request_id`): the same
/// generator as the client app (spec 005, R6), a UUID of version 4.
typedef RequestIdFactory = String Function();

/// A random UUID (version 4) from the secure generator of the system.
String randomRequestId() => uuidV4(Random.secure());

/// A UUID of version 4 from [random].
String uuidV4(Random random) {
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')]
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
