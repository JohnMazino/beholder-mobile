import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/app/connection_controller.dart';

void main() {
  test('decodes a saved fingerprint', () {
    final bytes = fingerprintFromHex('00112233445566778899aabbccddeeff');

    expect(bytes, hasLength(16));
    expect(bytes.first, 0x00);
    expect(bytes.last, 0xff);
  });

  test('normalizes colons', () {
    final bytes = fingerprintFromHex(
      '00:11:22:33:44:55:66:77:88:99:aa:bb:cc:dd:ee:ff',
    );

    expect(bytes, hasLength(16));
    expect(bytes[1], 0x11);
  });

  test('rejects malformed fingerprints', () {
    expect(() => fingerprintFromHex('abc'), throwsFormatException);
    expect(() => fingerprintFromHex('zz' * 16), throwsFormatException);
  });
}
