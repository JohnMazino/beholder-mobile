import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Thrown when the server certificate does not match the fingerprint from QR.
class CertificateMismatchException implements Exception {
  const CertificateMismatchException([
    this.message = 'Сертификат сервера не совпадает с fingerprint из QR',
  ]);

  final String message;

  @override
  String toString() => message;
}

/// An [HttpClient] that pins the server certificate to a 16-byte SHA-256
/// fingerprint.
///
/// Trusted roots are disabled intentionally: the fingerprint from the pairing
/// payload is the only trust anchor, so a valid public certificate with a
/// different key is rejected too.
class PinnedHttpClient {
  PinnedHttpClient(Uint8List fingerprint)
    : _fingerprint = Uint8List.fromList(fingerprint) {
    final context = SecurityContext(withTrustedRoots: false);
    _httpClient = HttpClient(context: context)
      ..connectionTimeout = const Duration(seconds: 8)
      ..idleTimeout = const Duration(seconds: 15);

    _httpClient.badCertificateCallback = (cert, host, port) {
      final digest = sha256.convert(cert.der).bytes;
      final matches = _constantTimeEquals(digest, _fingerprint);
      if (!matches) {
        _certificateRejected = true;
      }
      return matches;
    };

    rest = IOClient(_httpClient);
  }

  final Uint8List _fingerprint;
  late final HttpClient _httpClient;
  late final http.Client rest;
  bool _certificateRejected = false;
  bool _closed = false;

  bool get certificateRejected => _certificateRejected;
  HttpClient get ioClient => _httpClient;

  /// Runs an action and converts TLS failures caused by pinning into
  /// [CertificateMismatchException].
  Future<T> guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on HandshakeException {
      throw const CertificateMismatchException();
    } on TlsException {
      if (_certificateRejected) {
        throw const CertificateMismatchException();
      }
      rethrow;
    } on http.ClientException {
      if (_certificateRejected) {
        throw const CertificateMismatchException();
      }
      rethrow;
    } on WebSocketException {
      if (_certificateRejected) {
        throw const CertificateMismatchException();
      }
      rethrow;
    } on SocketException {
      if (_certificateRejected) {
        throw const CertificateMismatchException();
      }
      rethrow;
    }
  }

  void close() {
    if (_closed) return;
    _closed = true;
    try {
      rest.close();
    } catch (_) {
      // Ignore cleanup errors.
    }
    _httpClient.close(force: true);
  }

  static bool _constantTimeEquals(List<int> actual, List<int> expected) {
    if (actual.length < expected.length) return false;
    var diff = 0;
    for (var index = 0; index < expected.length; index++) {
      diff |= actual[index] ^ expected[index];
    }
    return diff == 0;
  }
}
