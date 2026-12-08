import 'json.dart';
import 'metrics.dart';
import 'snapshot.dart';

class AgentInfo {
  const AgentInfo({
    this.server = const ServerInfo(),
    this.schema = 2,
    this.listen = '',
    this.tls = false,
    this.health = const HealthInfo(),
    this.collectorStatus = const CollectorStatus(),
    this.network = const NetworkStatus(),
  });

  factory AgentInfo.fromJson(Map<String, dynamic> json) {
    return AgentInfo(
      server: ServerInfo.fromJson(asMap(json['server'])),
      schema: asInt(json['schema']),
      listen: asString(json['listen']),
      tls: asBool(json['tls']),
      health: HealthInfo.fromJson(asMap(json['health'])),
      collectorStatus: CollectorStatus.fromJson(
        asMap(json['collector_status']),
      ),
      network: NetworkStatus.fromJson(asMap(json['network'])),
    );
  }

  final ServerInfo server;
  final int schema;
  final String listen;
  final bool tls;
  final HealthInfo health;
  final CollectorStatus collectorStatus;
  final NetworkStatus network;
}

class HealthInfo {
  const HealthInfo({
    this.uptimeSec = 0,
    this.clients = 0,
    this.maxClients = 0,
    this.collectorsOk = false,
  });

  factory HealthInfo.fromJson(Map<String, dynamic> json) {
    return HealthInfo(
      uptimeSec: asInt(json['uptime_sec']),
      clients: asInt(json['clients']),
      maxClients: asInt(json['max_clients']),
      collectorsOk: asBool(json['collectors_ok']),
    );
  }

  final int uptimeSec;
  final int clients;
  final int maxClients;
  final bool collectorsOk;
}

class NetworkStatus {
  const NetworkStatus({
    this.publicIp = '',
    this.publicIpError = '',
    this.ddnsEnabled = false,
    this.ddnsLastIp = '',
    this.ddnsLastUpdate,
    this.ddnsError = '',
    this.ddnsVerified = false,
    this.mdnsEnabled = false,
    this.mdnsName = '',
    this.localIps = const [],
  });

  factory NetworkStatus.fromJson(Map<String, dynamic> json) {
    final lastUpdate = asStringOrNull(json['ddns_last_update']);
    final parsedUpdate = lastUpdate == null ? null : parseTimestamp(lastUpdate);
    return NetworkStatus(
      publicIp: asString(json['public_ip']),
      publicIpError: asString(json['public_ip_error']),
      ddnsEnabled: asBool(json['ddns_enabled']),
      ddnsLastIp: asString(json['ddns_last_ip']),
      ddnsLastUpdate: parsedUpdate != null && parsedUpdate.year > 1
          ? parsedUpdate
          : null,
      ddnsError: asString(json['ddns_error']),
      ddnsVerified: asBool(json['ddns_verified']),
      mdnsEnabled: asBool(json['mdns_enabled']),
      mdnsName: asString(json['mdns_name']),
      localIps: asList(json['local_ips'])
          .whereType<String>()
          .toList(growable: false),
    );
  }

  final String publicIp;
  final String publicIpError;
  final bool ddnsEnabled;
  final String ddnsLastIp;
  final DateTime? ddnsLastUpdate;
  final String ddnsError;
  final bool ddnsVerified;
  final bool mdnsEnabled;
  final String mdnsName;
  final List<String> localIps;
}
