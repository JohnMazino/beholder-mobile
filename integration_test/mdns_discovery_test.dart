// Manual on-device check: verifies that Android mDNS discovery works with the
// multicast lock and finds a running Beholder agent on the LAN.
//
// Run with a connected device (the agent must be reachable):
//   flutter test integration_test/mdns_discovery_test.dart -d <device-id>
//
// This test is intentionally not part of the default `flutter test` suite
// because it depends on the local network.

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:beholder_mobile/core/discovery/mdns_discovery.dart';

const _serverId = String.fromEnvironment(
  'BEHOLDER_SERVER_ID',
  defaultValue: 'srv_d14c0ce3',
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('discovers a local Beholder agent over mDNS', (tester) async {
    final endpoint = await MdnsDiscovery().discover(
      _serverId,
      timeout: const Duration(seconds: 6),
    );

    // ignore: avoid_print
    print('mDNS endpoint: ${endpoint?.host}:${endpoint?.port}');

    expect(
      endpoint,
      isNotNull,
      reason: 'Start the agent and keep the phone on the same LAN',
    );
  });
}
