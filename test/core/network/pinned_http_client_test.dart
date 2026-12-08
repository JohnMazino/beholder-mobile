import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/core/network/pinned_http_client.dart';

void main() {
  test('accepts a certificate matching the fingerprint', () async {
    final fixture = await _TlsFixture.create();
    addTearDown(fixture.dispose);

    final client = PinnedHttpClient(fixture.fingerprint);
    addTearDown(client.close);

    final response = await client.guard(() => client.rest.get(fixture.uri));

    expect(response.statusCode, 200);
    expect(response.body, 'ok');
  });

  test('rejects a certificate with a different fingerprint', () async {
    final fixture = await _TlsFixture.create();
    addTearDown(fixture.dispose);

    final client = PinnedHttpClient(Uint8List(16));
    addTearDown(client.close);

    await expectLater(
      client.guard(() => client.rest.get(fixture.uri)),
      throwsA(isA<CertificateMismatchException>()),
    );
  });
}

class _TlsFixture {
  _TlsFixture._({
    required this.directory,
    required this.server,
    required this.fingerprint,
    required this.uri,
  });

  final Directory directory;
  final HttpServer server;
  final Uint8List fingerprint;
  final Uri uri;

  static Future<_TlsFixture> create() async {
    final directory = await Directory.systemTemp.createTemp('beholder-tls-');
    final certPath = '${directory.path}/cert.pem';
    final keyPath = '${directory.path}/key.pem';

    final result = await Process.run('openssl', [
      'req',
      '-x509',
      '-newkey',
      'rsa:2048',
      '-nodes',
      '-keyout',
      keyPath,
      '-out',
      certPath,
      '-days',
      '1',
      '-subj',
      '/CN=127.0.0.1',
    ]);
    if (result.exitCode != 0) {
      throw StateError('openssl failed: ${result.stderr}');
    }

    final pem = File(certPath).readAsStringSync();
    final der = base64.decode(
      pem.split('\n').where((line) => !line.startsWith('-----')).join().trim(),
    );
    final fingerprint = Uint8List.fromList(
      sha256.convert(der).bytes.sublist(0, 16),
    );

    final context = SecurityContext()
      ..useCertificateChain(certPath)
      ..usePrivateKey(keyPath);
    final server = await HttpServer.bindSecure(
      InternetAddress.loopbackIPv4,
      0,
      context,
    );
    server.listen((request) {
      request.response
        ..write('ok')
        ..close();
    });

    return _TlsFixture._(
      directory: directory,
      server: server,
      fingerprint: fingerprint,
      uri: Uri.parse('https://127.0.0.1:${server.port}/'),
    );
  }

  Future<void> dispose() async {
    await server.close(force: true);
    await directory.delete(recursive: true);
  }
}
