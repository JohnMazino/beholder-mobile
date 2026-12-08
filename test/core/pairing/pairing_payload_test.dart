import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/core/pairing/pairing_payload.dart';

void main() {
  group('PairingPayload.decode', () {
    test('parses a v2 IPv4 payload', () {
      final payload = PairingPayload.decode(
        'bh1:AgB_AAABIlMMc3J2X2RmZDdhODc4EJnMYo__CfqioGb90-qWzlOu9uRLanVggqf-Nnwsfcnx',
      );

      expect(payload.version, 2);
      expect(payload.hostType, 0);
      expect(payload.host, '127.0.0.1');
      expect(payload.port, 8787);
      expect(payload.serverId, 'srv_dfd7a878');
      expect(payload.token, hasLength(16));
      expect(payload.fingerprint, hasLength(16));
      expect(payload.fingerprintHex, hasLength(32));
      expect(payload.address, '127.0.0.1:8787');
    });

    test('parses a v2 mDNS payload into a stable host', () {
      final payload = PairingPayload.decode(
        'bh1:AgNJawxzcnZfMmE4NWUxYTIQI9ZLI88YvmFHtnHwlaa7myFzXV2BCizXfoCZMMvIeLs',
      );

      expect(payload.version, 2);
      expect(payload.hostType, 3);
      expect(payload.host, 'beholder-2a85e1a2.local');
      expect(payload.port, 18795);
      expect(payload.serverId, 'srv_2a85e1a2');
    });

    test('parses a v1 payload without a server ID', () {
      final token = List<int>.generate(16, (index) => 0xA5);
      final fingerprint = List<int>.generate(16, (index) => 0x5A);
      final raw = <int>[
        1,
        0,
        203,
        0,
        113,
        10,
        0x22,
        0x53,
        16,
        ...token,
        ...fingerprint,
      ];
      final encoded = base64Url.encode(raw).replaceAll('=', '');

      final payload = PairingPayload.decode('bh1:$encoded');

      expect(payload.version, 1);
      expect(payload.host, '203.0.113.10');
      expect(payload.port, 8787);
      expect(payload.serverId, isEmpty);
    });

    test('accepts surrounding text and finds the payload', () {
      final payload = PairingPayload.decode(
        'scan result: bh1:AgNJawxzcnZfMmE4NWUxYTIQI9ZLI88YvmFHtnHwlaa7myFzXV2BCizXfoCZMMvIeLs',
      );

      expect(payload.serverId, 'srv_2a85e1a2');
    });

    test('rejects malformed payloads', () {
      expect(
        () => PairingPayload.decode('not a payload'),
        throwsFormatException,
      );
      expect(() => PairingPayload.decode('bh1:!!!'), throwsFormatException);
      expect(() => PairingPayload.decode('bh1:AgA='), throwsFormatException);
    });
  });

  group('mdnsHostForServerId', () {
    test('normalizes server IDs', () {
      expect(mdnsHostForServerId('srv_ABCDEF12'), 'beholder-abcdef12.local');
      expect(mdnsHostForServerId('srv_a_b'), 'beholder-a-b.local');
      expect(mdnsHostForServerId(''), 'beholder-server.local');
    });
  });
}
