// Manual on-device check: verifies that the phone can reach a Beholder agent
// on the LAN with TLS pinning, and that an invalid token is reported as such.
//
// Run with a connected device when the agent is reachable at LAN_HOST:
//   flutter test integration_test/lan_connection_test.dart -d <device-id>
//
// This test is intentionally not part of the default `flutter test` suite
// because it depends on the local network.

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:beholder_mobile/app/connection_controller.dart';
import 'package:beholder_mobile/core/network/agent_client.dart';
import 'package:beholder_mobile/core/network/pinned_http_client.dart';

const _host = String.fromEnvironment(
  'BEHOLDER_HOST',
  defaultValue: '10.69.73.100',
);
const _port = int.fromEnvironment('BEHOLDER_PORT', defaultValue: 8787);

// First 16 bytes of SHA-256 of the agent certificate DER, as advertised in
// the mDNS TXT record (`fp`).
const _fingerprintHex = String.fromEnvironment(
  'BEHOLDER_FP',
  defaultValue: '2c7702c85e74d76d2bde268226962c9e',
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('reaches the LAN agent and rejects a dummy token', (
    tester,
  ) async {
    final pinned = PinnedHttpClient(fingerprintFromHex(_fingerprintHex));
    final client = AgentClient(
      pinned: pinned,
      host: _host,
      port: _port,
      token: 'dummy-token',
    );

    try {
      await client.info();
      fail('Expected the agent to reject a dummy token');
    } on AgentUnauthorizedException {
      // Expected: TCP + TLS + certificate pinning all worked.
    } on CertificateMismatchException catch (error) {
      fail('Certificate pin mismatch: $error');
    } finally {
      pinned.close();
    }
  });
}
