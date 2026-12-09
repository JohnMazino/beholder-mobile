import 'dart:convert';

import 'json.dart';
import 'metrics.dart';

class ServerInfo {
  const ServerInfo({this.id = '', this.name = '', this.version = ''});

  factory ServerInfo.fromJson(Map<String, dynamic> json) {
    return ServerInfo(
      id: asString(json['id']),
      name: asString(json['name']),
      version: asString(json['version']),
    );
  }

  final String id;
  final String name;
  final String version;
}

class Snapshot {
  const Snapshot({
    required this.timestamp,
    this.schema = 2,
    this.server = const ServerInfo(),
    this.host = const HostInfo(),
    this.cpu = const CpuInfo(),
    this.memory = const MemoryInfo(),
    this.disks = const [],
    this.diskIo = const [],
    this.network = const [],
    this.gpus = const [],
    this.docker = const DockerInfo(),
    this.processes = const [],
    this.services = const [],
    this.fans = const [],
    this.power = const [],
    this.raid = const [],
    this.zfs = const [],
    this.smart = const [],
    this.collectorStatus = const CollectorStatus(),
    this.status = 'ok',
    this.alerts = const [],
    this.rawJson,
  });

  factory Snapshot.fromJson(Map<String, dynamic> json) {
    return Snapshot(
      rawJson: jsonEncode(json),
      schema: asInt(json['schema']),
      timestamp: parseTimestamp(json['timestamp']),
      server: ServerInfo.fromJson(asMap(json['server'])),
      host: HostInfo.fromJson(asMap(json['host'])),
      cpu: CpuInfo.fromJson(asMap(json['cpu'])),
      memory: MemoryInfo.fromJson(asMap(json['memory'])),
      disks: asList(json['disks'])
          .map((item) => DiskInfo.fromJson(asMap(item)))
          .toList(growable: false),
      diskIo: asList(json['disk_io'])
          .map((item) => DiskIoInfo.fromJson(asMap(item)))
          .toList(growable: false),
      network: asList(json['network'])
          .map((item) => NetworkInfo.fromJson(asMap(item)))
          .toList(growable: false),
      gpus: asList(json['gpus'])
          .map((item) => GpuInfo.fromJson(asMap(item)))
          .toList(growable: false),
      docker: DockerInfo.fromJson(asMap(json['docker'])),
      processes: asList(json['processes'])
          .map((item) => ProcessInfo.fromJson(asMap(item)))
          .toList(growable: false),
      services: asList(json['services'])
          .map((item) => ServiceInfo.fromJson(asMap(item)))
          .toList(growable: false),
      fans: asList(json['fans'])
          .map((item) => FanInfo.fromJson(asMap(item)))
          .toList(growable: false),
      power: asList(json['power'])
          .map((item) => PowerInfo.fromJson(asMap(item)))
          .toList(growable: false),
      raid: asList(json['raid'])
          .map((item) => RaidInfo.fromJson(asMap(item)))
          .toList(growable: false),
      zfs: asList(json['zfs'])
          .map((item) => ZfsInfo.fromJson(asMap(item)))
          .toList(growable: false),
      smart: asList(json['smart'])
          .map((item) => SmartInfo.fromJson(asMap(item)))
          .toList(growable: false),
      collectorStatus: CollectorStatus.fromJson(
        asMap(json['collector_status']),
      ),
      status: asString(json['status'], 'ok'),
      alerts: asList(json['alerts'])
          .map((item) => Alert.fromJson(asMap(item)))
          .toList(growable: false),
    );
  }

  final int schema;
  final DateTime timestamp;
  final ServerInfo server;
  final HostInfo host;
  final CpuInfo cpu;
  final MemoryInfo memory;
  final List<DiskInfo> disks;
  final List<DiskIoInfo> diskIo;
  final List<NetworkInfo> network;
  final List<GpuInfo> gpus;
  final DockerInfo docker;
  final List<ProcessInfo> processes;
  final List<ServiceInfo> services;
  final List<FanInfo> fans;
  final List<PowerInfo> power;
  final List<RaidInfo> raid;
  final List<ZfsInfo> zfs;
  final List<SmartInfo> smart;
  final CollectorStatus collectorStatus;
  final String status;
  final List<Alert> alerts;

  /// Original JSON received from the agent, used for the offline cache.
  final String? rawJson;

  bool get isOk => status == 'ok';

  bool get hasAlerts => alerts.isNotEmpty;

  double get maxDiskUsedPercent {
    if (disks.isEmpty) return 0;
    return disks
        .map((disk) => disk.usedPercent)
        .reduce((a, b) => a > b ? a : b);
  }

  double get totalNetworkRxPerSec =>
      network.fold(0, (sum, interface) => sum + interface.rxBytesPerSec);

  double get totalNetworkTxPerSec =>
      network.fold(0, (sum, interface) => sum + interface.txBytesPerSec);

  GpuInfo? get primaryGpu => gpus.isEmpty ? null : gpus.first;
}
