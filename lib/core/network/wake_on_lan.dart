import 'dart:io';
import 'dart:typed_data';

/// Builds a Wake-on-LAN magic packet: 6×0xFF followed by the MAC 16 times.
Uint8List buildMagicPacket(String mac) {
  final normalized = mac.replaceAll(RegExp('[^0-9a-fA-F]'), '').toLowerCase();
  if (normalized.length != 12) {
    throw const FormatException('MAC должен содержать 12 hex-символов');
  }
  final macBytes = Uint8List(6);
  for (var index = 0; index < 6; index++) {
    macBytes[index] = int.parse(
      normalized.substring(index * 2, index * 2 + 2),
      radix: 16,
    );
  }

  final packet = Uint8List(6 + 16 * 6);
  for (var index = 0; index < 6; index++) {
    packet[index] = 0xFF;
  }
  for (var repeat = 0; repeat < 16; repeat++) {
    packet.setRange(6 + repeat * 6, 6 + repeat * 6 + 6, macBytes);
  }
  return packet;
}

/// Returns the /24 broadcast address for an IPv4 address, if possible.
String? subnetBroadcast(String host) {
  final parts = host.split('.');
  if (parts.length != 4) return null;
  final octets = <int>[];
  for (final part in parts) {
    final value = int.tryParse(part);
    if (value == null || value < 0 || value > 255) return null;
    octets.add(value);
  }
  return '${octets[0]}.${octets[1]}.${octets[2]}.255';
}

Future<void> sendWakeOnLan(
  String mac, {
  String? broadcast,
  int port = 9,
}) async {
  final packet = buildMagicPacket(mac);
  final targets = <InternetAddress>{
    InternetAddress('255.255.255.255', type: InternetAddressType.IPv4),
    if (broadcast != null && broadcast.isNotEmpty)
      InternetAddress(broadcast, type: InternetAddressType.IPv4),
  };

  final socket = await RawDatagramSocket.bind(
    InternetAddress.anyIPv4,
    0,
    reuseAddress: true,
  );
  try {
    socket.broadcastEnabled = true;
    for (final target in targets) {
      socket.send(packet, target, port);
    }
  } finally {
    socket.close();
  }
}
