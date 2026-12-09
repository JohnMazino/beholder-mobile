import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/core/models/agent_info.dart';

void main() {
  test('parses info response with network status', () {
    final info = AgentInfo.fromJson({
      'server': {'id': 'srv_test', 'name': 'host', 'version': '0.3.0'},
      'schema': 2,
      'listen': '0.0.0.0:8787',
      'tls': true,
      'health': {
        'uptime_sec': 42,
        'clients': 1,
        'max_clients': 100,
        'collectors_ok': true,
      },
      'collector_status': {'cpu': 'ok', 'docker': 'unavailable: no socket'},
      'network': {
        'public_ip': '203.0.113.10',
        'ddns_enabled': true,
        'ddns_verified': true,
        'mdns_enabled': true,
        'mdns_name': 'beholder-test.local',
        'local_ips': ['192.168.1.10'],
      },
    });

    expect(info.server.id, 'srv_test');
    expect(info.schema, 2);
    expect(info.tls, isTrue);
    expect(info.health.uptimeSec, 42);
    expect(info.health.collectorsOk, isTrue);
    expect(info.network.publicIp, '203.0.113.10');
    expect(info.network.ddnsVerified, isTrue);
    expect(info.network.mdnsName, 'beholder-test.local');
    expect(info.network.localIps, ['192.168.1.10']);
  });

  test('parses token metadata', () {
    final info = AgentInfo.fromJson({
      'server': {'id': 'srv_test'},
      'token': {
        'id': 'tok_1',
        'device': 'phone',
        'expires_at': '2027-01-01T00:00:00Z',
      },
    });

    expect(info.token, isNotNull);
    expect(info.token!.device, 'phone');
    expect(info.token!.id, 'tok_1');
    expect(info.token!.expiresAt, DateTime.utc(2027, 1, 1));
  });

  test('parses missing info fields safely', () {
    final info = AgentInfo.fromJson({});
    expect(info.server.id, isEmpty);
    expect(info.health.uptimeSec, 0);
    expect(info.network.localIps, isEmpty);
    expect(info.token, isNull);
  });
}
