import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:beholder_mobile/core/network/agent_client.dart';
import 'package:beholder_mobile/core/network/pinned_http_client.dart';

void main() {
  late List<http.Request> requests;
  late PinnedHttpClient pinned;

  AgentClient clientWith(Future<http.Response> Function(http.Request) handler) {
    requests = [];
    pinned = PinnedHttpClient(Uint8List(16));
    return AgentClient(
      pinned: pinned,
      host: 'example.test',
      port: 8787,
      token: 'tok',
      client: MockClient((request) {
        requests.add(request);
        return handler(request);
      }),
    );
  }

  tearDown(() => pinned.close());

  test('sends docker actions with bearer auth', () async {
    final client = clientWith((_) async => http.Response('{"ok":true}', 200));

    await client.dockerAction('abc', 'restart');

    expect(requests, hasLength(1));
    expect(requests.single.method, 'POST');
    expect(requests.single.url.path, '/api/v1/docker/abc/restart');
    expect(requests.single.headers['Authorization'], 'Bearer tok');
  });

  test('sends service actions and reads logs', () async {
    final client = clientWith((request) async {
      if (request.url.path.endsWith('/logs')) {
        return http.Response('{"logs":"line1\\nline2"}', 200);
      }
      return http.Response('{"ok":true}', 200);
    });

    await client.serviceAction('nginx.service', 'restart');
    final logs = await client.serviceLogs('nginx.service', lines: 50);

    expect(requests, hasLength(2));
    expect(requests.first.url.path, '/api/v1/services/nginx.service/restart');
    expect(requests.last.url.queryParameters['lines'], '50');
    expect(logs, 'line1\nline2');
  });

  test('maps HTTP errors and unauthorized responses', () async {
    final forbidden = clientWith((_) async => http.Response('no', 403));
    await expectLater(
      forbidden.dockerAction('abc', 'stop'),
      throwsA(isA<AgentHttpException>()),
    );

    final unauthorized = clientWith((_) async => http.Response('no', 401));
    await expectLater(
      unauthorized.serviceAction('nginx.service', 'stop'),
      throwsA(isA<AgentUnauthorizedException>()),
    );
  });
}
