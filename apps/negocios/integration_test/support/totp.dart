import 'dart:typed_data';

/// The six digits an authenticator app shows for [base32Secret] at [at]
/// (RFC 6238: HMAC-SHA1, 30 seconds). Written here, in plain Dart, so the
/// end-to-end tests need no new package (the panel itself never computes
/// one: Supabase checks the code).
String totp(String base32Secret, {DateTime? at}) {
  final key = _base32(base32Secret);
  final step = (at ?? DateTime.now()).millisecondsSinceEpoch ~/ 30000;
  // Eight bytes, big-endian; the web has no 64-bit ByteData.
  final message = Uint8List(8);
  final high = step ~/ 0x100000000;
  final low = step % 0x100000000;
  for (var i = 0; i < 4; i++) {
    message[3 - i] = (high >> (8 * i)) & 0xff;
    message[7 - i] = (low >> (8 * i)) & 0xff;
  }
  final mac = _hmacSha1(key, message);
  final offset = mac[19] & 0x0f;
  final binary =
      ((mac[offset] & 0x7f) << 24) |
      (mac[offset + 1] << 16) |
      (mac[offset + 2] << 8) |
      mac[offset + 3];
  return (binary % 1000000).toString().padLeft(6, '0');
}

Uint8List _base32(String text) {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  final clean = text.toUpperCase().replaceAll(RegExp('[^A-Z2-7]'), '');
  final bytes = <int>[];
  var buffer = 0;
  var bits = 0;
  for (final char in clean.split('')) {
    buffer = ((buffer << 5) | alphabet.indexOf(char)) & 0xffff;
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      bytes.add((buffer >> bits) & 0xff);
    }
  }
  return Uint8List.fromList(bytes);
}

Uint8List _hmacSha1(Uint8List key, Uint8List message) {
  var k = key.length > 64 ? _sha1(key) : key;
  k = Uint8List(64)..setRange(0, k.length, k);
  final inner = Uint8List(64 + message.length);
  final outer = Uint8List(64 + 20);
  for (var i = 0; i < 64; i++) {
    inner[i] = k[i] ^ 0x36;
    outer[i] = k[i] ^ 0x5c;
  }
  inner.setRange(64, inner.length, message);
  outer.setRange(64, outer.length, _sha1(inner));
  return _sha1(outer);
}

int _rotl(int x, int n) => ((x << n) | (x >> (32 - n))) & 0xffffffff;

Uint8List _sha1(Uint8List data) {
  final length = data.length;
  final padded = Uint8List(((length + 8) ~/ 64 + 1) * 64)
    ..setRange(0, length, data);
  padded[length] = 0x80;
  final bits = length * 8;
  for (var i = 0; i < 4; i++) {
    padded[padded.length - 1 - i] = (bits >> (8 * i)) & 0xff;
  }
  var h0 = 0x67452301;
  var h1 = 0xefcdab89;
  var h2 = 0x98badcfe;
  var h3 = 0x10325476;
  var h4 = 0xc3d2e1f0;
  final w = List<int>.filled(80, 0);
  for (var chunk = 0; chunk < padded.length; chunk += 64) {
    for (var i = 0; i < 16; i++) {
      final j = chunk + i * 4;
      w[i] =
          ((padded[j] << 24) |
              (padded[j + 1] << 16) |
              (padded[j + 2] << 8) |
              padded[j + 3]) &
          0xffffffff;
    }
    for (var i = 16; i < 80; i++) {
      w[i] = _rotl(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1);
    }
    var a = h0;
    var b = h1;
    var c = h2;
    var d = h3;
    var e = h4;
    for (var i = 0; i < 80; i++) {
      final int f;
      final int k;
      if (i < 20) {
        f = (b & c) | ((~b & 0xffffffff) & d);
        k = 0x5a827999;
      } else if (i < 40) {
        f = b ^ c ^ d;
        k = 0x6ed9eba1;
      } else if (i < 60) {
        f = (b & c) | (b & d) | (c & d);
        k = 0x8f1bbcdc;
      } else {
        f = b ^ c ^ d;
        k = 0xca62c1d6;
      }
      final t = (_rotl(a, 5) + f + e + k + w[i]) & 0xffffffff;
      e = d;
      d = c;
      c = _rotl(b, 30);
      b = a;
      a = t;
    }
    h0 = (h0 + a) & 0xffffffff;
    h1 = (h1 + b) & 0xffffffff;
    h2 = (h2 + c) & 0xffffffff;
    h3 = (h3 + d) & 0xffffffff;
    h4 = (h4 + e) & 0xffffffff;
  }
  final out = Uint8List(20);
  for (final (index, h) in [h0, h1, h2, h3, h4].indexed) {
    for (var i = 0; i < 4; i++) {
      out[index * 4 + i] = (h >> (24 - 8 * i)) & 0xff;
    }
  }
  return out;
}
