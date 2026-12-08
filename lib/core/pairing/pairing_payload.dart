import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Parsed Beholder pairing payload (`bh1:...`).
///
/// See `PROTOCOL.md` in beholder-core for the wire format.
class PairingPayload {
  const PairingPayload({
    required this.version,
    required this.hostType,
    required this.host,
    required this.port,
    required this.serverId,
    required this.token,
    required this.fingerprint,
  });

  final int version;
  final int hostType;
  final String host;
  final int port;
  final String serverId;
  final Uint8List token;
  final Uint8List fingerprint;

  String get address => '$host:$port';

  String get hostTypeLabel => switch (hostType) {
    0 => 'IPv4',
    1 => 'hostname',
    2 => 'IPv6',
    3 => 'mDNS',
    _ => 'unknown',
  };

  String get tokenBase64Url => base64Url.encode(token).replaceAll('=', '');

  String get fingerprintHex => fingerprint
      .map((value) => value.toRadixString(16).padLeft(2, '0'))
      .join();

  static PairingPayload decode(String input) {
    final text = input.trim();
    final start = text.indexOf('bh1:');
    if (start == -1) {
      throw const FormatException('Ожидается payload Beholder вида bh1:...');
    }

    final encoded = text.substring(start + 4);
    final Uint8List raw;
    try {
      raw = base64Url.decode(base64Url.normalize(encoded));
    } on FormatException {
      throw const FormatException('Некорректная base64url-строка');
    }

    if (raw.length < 2) {
      throw const FormatException('Payload слишком короткий');
    }

    final version = raw[0];
    if (version != 1 && version != 2) {
      throw FormatException('Неподдерживаемая версия payload: $version');
    }

    final hostType = raw[1];
    var index = 2;
    var host = '';

    switch (hostType) {
      case 0:
        _require(raw, index, 4, 'IPv4-адрес');
        host = InternetAddress.fromRawAddress(
          Uint8List.fromList(raw.sublist(index, index + 4)),
          type: InternetAddressType.IPv4,
        ).address;
        index += 4;
        break;
      case 1:
        _require(raw, index, 1, 'длина hostname');
        final length = raw[index];
        index += 1;
        _require(raw, index, length, 'hostname');
        try {
          host = utf8.decode(raw.sublist(index, index + length));
        } on FormatException {
          throw const FormatException('Некорректный hostname в payload');
        }
        index += length;
        break;
      case 2:
        _require(raw, index, 16, 'IPv6-адрес');
        host = InternetAddress.fromRawAddress(
          Uint8List.fromList(raw.sublist(index, index + 16)),
          type: InternetAddressType.IPv6,
        ).address;
        index += 16;
        break;
      case 3:
        // Host is derived from the server ID below.
        break;
      default:
        throw FormatException('Неизвестный тип хоста: $hostType');
    }

    _require(raw, index, 2, 'порт');
    final port = (raw[index] << 8) | raw[index + 1];
    index += 2;
    if (port == 0) {
      throw const FormatException('Некорректный порт в payload');
    }

    var serverId = '';
    if (version == 2) {
      _require(raw, index, 1, 'длина server ID');
      final length = raw[index];
      index += 1;
      _require(raw, index, length, 'server ID');
      try {
        serverId = utf8.decode(raw.sublist(index, index + length));
      } on FormatException {
        throw const FormatException('Некорректный server ID в payload');
      }
      index += length;
      if (serverId.isEmpty) {
        throw const FormatException('Пустой server ID в payload');
      }
    }

    _require(raw, index, 1, 'длина токена');
    final tokenLength = raw[index];
    index += 1;
    if (tokenLength == 0) {
      throw const FormatException('Пустой токен в payload');
    }
    _require(raw, index, tokenLength + 16, 'токен и fingerprint');

    final token = Uint8List.fromList(raw.sublist(index, index + tokenLength));
    index += tokenLength;
    final fingerprint = Uint8List.fromList(raw.sublist(index, index + 16));
    index += 16;

    if (index != raw.length) {
      throw const FormatException('Лишние данные в payload');
    }

    if (hostType == 3) {
      if (serverId.isEmpty) {
        throw const FormatException('mDNS-хост требует server ID (payload v2)');
      }
      host = mdnsHostForServerId(serverId);
    }

    return PairingPayload(
      version: version,
      hostType: hostType,
      host: host,
      port: port,
      serverId: serverId,
      token: token,
      fingerprint: fingerprint,
    );
  }

  static void _require(Uint8List data, int offset, int length, String field) {
    if (offset < 0 || length < 0 || offset + length > data.length) {
      throw FormatException('Payload обрезан: не хватает поля "$field"');
    }
  }
}

/// Derives the stable mDNS host from a server ID.
///
/// Matches beholder-core: `srv_ab12cd34` -> `beholder-ab12cd34.local`.
String mdnsHostForServerId(String serverId) {
  var label = serverId.startsWith('srv_') ? serverId.substring(4) : serverId;
  label = label.toLowerCase().replaceAll(RegExp('[^a-z0-9-]'), '-');
  label = label.replaceAll(RegExp('^-+|-+\$'), '');
  if (label.isEmpty) {
    label = 'server';
  }
  return 'beholder-$label.local';
}
