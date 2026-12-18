import 'dart:convert' show utf8;
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// PBKDF2-HMAC-SHA256 helpers for the application PIN.
///
/// The PIN itself is never stored: only a random salt and the derived key.
class PinHasher {
  const PinHasher({
    this.iterations = 60000,
    this.saltLength = 16,
    this.keyLength = 32,
  });

  final int iterations;
  final int saltLength;
  final int keyLength;

  Uint8List generateSalt() {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(saltLength, (_) => random.nextInt(256)),
    );
  }

  Uint8List derive(String pin, Uint8List salt) {
    return derivePinKey(pin, salt, iterations, keyLength);
  }

  bool verify(String pin, Uint8List salt, Uint8List expected) {
    return constantTimeEquals(derive(pin, salt), expected);
  }
}

/// Top-level function so it can run inside an isolate.
Uint8List derivePinKey(
  String pin,
  Uint8List salt,
  int iterations, [
  int keyLength = 32,
]) {
  return pbkdf2(utf8Bytes(pin), salt, iterations, keyLength);
}

bool isValidPin(String pin) => RegExp(r'^\d{6}$').hasMatch(pin);

Uint8List utf8Bytes(String value) {
  return Uint8List.fromList(utf8.encode(value));
}

/// PBKDF2-HMAC-SHA256 as defined in RFC 8018.
Uint8List pbkdf2(
  List<int> password,
  List<int> salt,
  int iterations,
  int length,
) {
  if (iterations < 1) {
    throw ArgumentError.value(iterations, 'iterations', 'must be positive');
  }
  if (length < 1) {
    throw ArgumentError.value(length, 'length', 'must be positive');
  }

  const hashLength = 32;
  final blockCount = (length + hashLength - 1) ~/ hashLength;
  final hmac = Hmac(sha256, password);
  final output = BytesBuilder(copy: false);

  for (var block = 1; block <= blockCount; block++) {
    final blockIndex = Uint8List(4);
    ByteData.sublistView(blockIndex).setUint32(0, block, Endian.big);

    var u = Uint8List.fromList(hmac.convert([...salt, ...blockIndex]).bytes);
    final accumulated = Uint8List.fromList(u);
    for (var iteration = 1; iteration < iterations; iteration++) {
      u = Uint8List.fromList(hmac.convert(u).bytes);
      for (var index = 0; index < accumulated.length; index++) {
        accumulated[index] ^= u[index];
      }
    }
    output.add(accumulated);
  }

  return Uint8List.fromList(output.toBytes().sublist(0, length));
}

bool constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var difference = 0;
  for (var index = 0; index < a.length; index++) {
    difference |= a[index] ^ b[index];
  }
  return difference == 0;
}
