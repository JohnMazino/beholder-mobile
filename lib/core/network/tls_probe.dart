import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class TlsProbeResult {
  const TlsProbeResult({
    required this.fingerprintHex,
    required this.matches,
    this.subject = '',
  });

  final String fingerprintHex;
  final bool matches;
  final String subject;
}

/// Opens a TLS connection, accepts any certificate and returns the first
/// 16 bytes of SHA-256(cert.der) in hex, matching the agent's pinning format.
Future<TlsProbeResult> probeTlsCertificate({
  required String host,
  required int port,
  required Uint8List expectedFingerprint,
  Duration timeout = const Duration(seconds: 5),
}) async {
  final socket = await SecureSocket.connect(
    host,
    port,
    timeout: timeout,
    onBadCertificate: (_) => true,
  );
  try {
    final certificate = socket.peerCertificate;
    if (certificate == null) {
      throw const TlsException('Сервер не предъявил сертификат');
    }
    final digest = sha256.convert(certificate.der).bytes;
    final observed = Uint8List.fromList(digest.sublist(0, 16));
    final matches = _constantTimeEquals(observed, expectedFingerprint);
    return TlsProbeResult(
      fingerprintHex: observed
          .map((value) => value.toRadixString(16).padLeft(2, '0'))
          .join(),
      matches: matches,
      subject: certificate.subject,
    );
  } finally {
    await socket.close();
  }
}

bool _constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var index = 0; index < a.length; index++) {
    diff |= a[index] ^ b[index];
  }
  return diff == 0;
}
