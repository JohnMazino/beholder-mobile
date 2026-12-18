import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/core/security/pin_hasher.dart';

String _hex(List<int> bytes) =>
    bytes.map((value) => value.toRadixString(16).padLeft(2, '0')).join();

void main() {
  test('PBKDF2-HMAC-SHA256 matches known vectors', () {
    final first = pbkdf2(utf8.encode('password'), utf8.encode('salt'), 1, 32);
    expect(
      _hex(first),
      '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
    );

    final second = pbkdf2(utf8.encode('password'), utf8.encode('salt'), 2, 32);
    expect(
      _hex(second),
      'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
    );
  });

  test('validates exactly six digits', () {
    expect(isValidPin('123456'), isTrue);
    expect(isValidPin('000000'), isTrue);
    expect(isValidPin('12345'), isFalse);
    expect(isValidPin('1234567'), isFalse);
    expect(isValidPin('12345a'), isFalse);
  });

  test('hashes with a random salt and verifies', () {
    const hasher = PinHasher(iterations: 100);
    final salt = hasher.generateSalt();
    final hash = hasher.derive('123456', salt);

    expect(salt, hasLength(16));
    expect(hash, hasLength(32));
    expect(hasher.verify('123456', salt, hash), isTrue);
    expect(hasher.verify('654321', salt, hash), isFalse);
    expect(hasher.generateSalt(), isNot(equals(salt)));
  });

  test('constant-time comparison', () {
    expect(constantTimeEquals([1, 2, 3], [1, 2, 3]), isTrue);
    expect(constantTimeEquals([1, 2, 3], [1, 2, 4]), isFalse);
    expect(constantTimeEquals([1, 2], [1, 2, 3]), isFalse);
  });
}
