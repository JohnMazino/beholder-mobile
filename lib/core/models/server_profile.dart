import '../storage/app_database.dart';

class ServerProfile {
  const ServerProfile({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.serverVersion,
    required this.fingerprintHex,
    required this.createdAt,
    this.lastSeen,
    this.selected = false,
  });

  factory ServerProfile.fromRecord(ServerRecord record) {
    return ServerProfile(
      id: record.id,
      name: record.name,
      host: record.host,
      port: record.port,
      serverVersion: record.serverVersion,
      fingerprintHex: record.fingerprintHex,
      createdAt: record.createdAt,
      lastSeen: record.lastSeen,
      selected: record.selected,
    );
  }

  final String id;
  final String name;
  final String host;
  final int port;
  final String serverVersion;
  final String fingerprintHex;
  final DateTime createdAt;
  final DateTime? lastSeen;
  final bool selected;

  String get address => '$host:$port';
}
