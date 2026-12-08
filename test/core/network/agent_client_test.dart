import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:beholder_mobile/core/network/agent_client.dart';
import 'package:beholder_mobile/core/network/pinned_http_client.dart';

void main() {
  late PinnedHttpClient pinned;

  setUp(() {
    pinned = PinnedHttpClient(Uint8List(16));
  });

  tearDown(() {
    pinned.close();
  });

  test('parses info and sends the bearer token', () async {
    final mock = MockClient((request) async {
      expect(request.url.path, '/api/v1/info');
      expect(request.headers['Authorization'], 'Bearer test-token');
      return http.Response(
        '{"server":{"id":"srv_test","name":"host","version":"0.3.0"},'
        '"schema":2,"tls":true,"health":{"uptime_sec":7,"collectors_ok":true}}',
        200,
      );
    });

    final client = AgentClient(
      pinned: pinned,
      host: 'example.com',
      port: 8787,
      token: 'test-token',
      client: mock,
    );

    final info = await client.info();
    expect(info.server.id, 'srv_test');
    expect(info.server.name, 'host');
    expect(info.health.uptimeSec, 7);
  });

  test('parses a metrics snapshot', () async {
    final mock = MockClient((request) async {
      expect(request.url.path, '/api/v1/metrics');
      return http.Response(
        '{"schema":2,"timestamp":"2026-12-08T00:00:00.123456789Z",'
        '"server":{"id":"srv_test"},'
        '"cpu":{"usage_percent":12.5},'
        '"memory":{"used_percent":50.0},'
        '"collector_status":{"cpu":"ok"}}',
        200,
      );
    });

    final client = AgentClient(
      pinned: pinned,
      host: 'example.com',
      port: 8787,
      token: 'test-token',
      client: mock,
    );

    final snapshot = await client.metrics();
    expect(snapshot.schema, 2);
    expect(snapshot.cpu.usagePercent, 12.5);
    expect(snapshot.memory.usedPercent, 50);
    expect(snapshot.server.id, 'srv_test');
  });

  test('throws unauthorized for 401', () async {
    final mock = MockClient((request) async {
      return http.Response('{"error":"unauthorized"}', 401);
    });

    final client = AgentClient(
      pinned: pinned,
      host: 'example.com',
      port: 8787,
      token: 'bad',
      client: mock,
    );

    await expectLater(
      client.info(),
      throwsA(isA<AgentUnauthorizedException>()),
    );
  });

  test('returns docker logs', () async {
    final mock = MockClient((request) async {
      expect(request.url.path, '/api/v1/docker/abc/logs');
      expect(request.url.queryParameters['tail'], '50');
      return http.Response('{"logs":"line 1\\nline 2"}', 200);
    });

    final client = AgentClient(
      pinned: pinned,
      host: 'example.com',
      port: 8787,
      token: 'test-token',
      client: mock,
    );

    final logs = await client.dockerLogs('abc', tail: 50);
    expect(logs, 'line 1\nline 2');
  });
}
