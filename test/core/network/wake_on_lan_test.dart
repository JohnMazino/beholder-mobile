import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/core/network/wake_on_lan.dart';

void main() {
  test('builds a magic packet', () {
    final packet = buildMagicPacket('aa:bb:cc:dd:ee:ff');

    expect(packet, hasLength(6 + 16 * 6));
    expect(packet.sublist(0, 6), everyElement(0xFF));
    for (var repeat = 0; repeat < 16; repeat++) {
      final offset = 6 + repeat * 6;
      expect(packet.sublist(offset, offset + 6), [
        0xAA,
        0xBB,
        0xCC,
        0xDD,
        0xEE,
        0xFF,
      ]);
    }
  });

  test('normalizes MAC separators', () {
    expect(buildMagicPacket('AA-BB-CC-DD-EE-FF'), hasLength(102));
    expect(() => buildMagicPacket('nope'), throwsFormatException);
  });

  test('derives a /24 broadcast address', () {
    expect(subnetBroadcast('192.168.1.42'), '192.168.1.255');
    expect(subnetBroadcast('10.69.73.100'), '10.69.73.255');
    expect(subnetBroadcast('not-an-ip'), isNull);
  });
}
