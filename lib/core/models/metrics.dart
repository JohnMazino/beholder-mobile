import 'json.dart';

class Alert {
  const Alert({
    required this.level,
    required this.metric,
    required this.message,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      level: asString(json['level']),
      metric: asString(json['metric']),
      message: asString(json['message']),
    );
  }

  final String level;
  final String metric;
  final String message;
}

class CollectorStatus {
  const CollectorStatus({
    this.host = '',
    this.cpu = '',
    this.memory = '',
    this.disk = '',
    this.diskIo = '',
    this.network = '',
    this.gpu = '',
    this.docker = '',
    this.processes = '',
    this.services = '',
    this.sensors = '',
    this.raid = '',
    this.zfs = '',
    this.smart = '',
  });

  factory CollectorStatus.fromJson(Map<String, dynamic> json) {
    return CollectorStatus(
      host: asString(json['host']),
      cpu: asString(json['cpu']),
      memory: asString(json['memory']),
      disk: asString(json['disk']),
      diskIo: asString(json['disk_io']),
      network: asString(json['network']),
      gpu: asString(json['gpu']),
      docker: asString(json['docker']),
      processes: asString(json['processes']),
      services: asString(json['services']),
      sensors: asString(json['sensors']),
      raid: asString(json['raid']),
      zfs: asString(json['zfs']),
      smart: asString(json['smart']),
    );
  }

  final String host;
  final String cpu;
  final String memory;
  final String disk;
  final String diskIo;
  final String network;
  final String gpu;
  final String docker;
  final String processes;
  final String services;
  final String sensors;
  final String raid;
  final String zfs;
  final String smart;

  Map<String, String> get values => {
    'host': host,
    'cpu': cpu,
    'memory': memory,
    'disk': disk,
    'disk_io': diskIo,
    'network': network,
    'gpu': gpu,
    'docker': docker,
    'processes': processes,
    'services': services,
    'sensors': sensors,
    'raid': raid,
    'zfs': zfs,
    'smart': smart,
  };

  bool get coreHealthy {
    for (final value in [host, cpu, memory, disk, network]) {
      if (value != 'ok' && value != 'disabled') {
        return false;
      }
    }
    return true;
  }

  static bool isOk(String value) => value == 'ok' || value == 'disabled';
}

class HostInfo {
  const HostInfo({
    this.hostname = '',
    this.os = '',
    this.kernel = '',
    this.arch = '',
    this.uptimeSec = 0,
  });

  factory HostInfo.fromJson(Map<String, dynamic> json) {
    return HostInfo(
      hostname: asString(json['hostname']),
      os: asString(json['os']),
      kernel: asString(json['kernel']),
      arch: asString(json['arch']),
      uptimeSec: asInt(json['uptime_sec']),
    );
  }

  final String hostname;
  final String os;
  final String kernel;
  final String arch;
  final int uptimeSec;
}

class CpuInfo {
  const CpuInfo({
    this.model = '',
    this.usagePercent = 0,
    this.perCore = const [],
    this.load = const [],
    this.tempC,
  });

  factory CpuInfo.fromJson(Map<String, dynamic> json) {
    return CpuInfo(
      model: asString(json['model']),
      usagePercent: asDouble(json['usage_percent']),
      perCore: asList(json['per_core']).map(asDouble).toList(growable: false),
      load: asList(json['load']).map(asDouble).toList(growable: false),
      tempC: asDoubleOrNull(json['temp_c']),
    );
  }

  final String model;
  final double usagePercent;
  final List<double> perCore;
  final List<double> load;
  final double? tempC;
}

class MemoryInfo {
  const MemoryInfo({
    this.total = 0,
    this.used = 0,
    this.available = 0,
    this.usedPercent = 0,
    this.swapTotal = 0,
    this.swapUsed = 0,
    this.swapPercent = 0,
  });

  factory MemoryInfo.fromJson(Map<String, dynamic> json) {
    return MemoryInfo(
      total: asInt(json['total']),
      used: asInt(json['used']),
      available: asInt(json['available']),
      usedPercent: asDouble(json['used_percent']),
      swapTotal: asInt(json['swap_total']),
      swapUsed: asInt(json['swap_used']),
      swapPercent: asDouble(json['swap_percent']),
    );
  }

  final int total;
  final int used;
  final int available;
  final double usedPercent;
  final int swapTotal;
  final int swapUsed;
  final double swapPercent;
}

class DiskInfo {
  const DiskInfo({
    this.device = '',
    this.mount = '',
    this.fsType = '',
    this.total = 0,
    this.used = 0,
    this.free = 0,
    this.usedPercent = 0,
    this.inodesTotal = 0,
    this.inodesUsed = 0,
    this.inodesUsedPercent = 0,
  });

  factory DiskInfo.fromJson(Map<String, dynamic> json) {
    return DiskInfo(
      device: asString(json['device']),
      mount: asString(json['mount']),
      fsType: asString(json['fstype']),
      total: asInt(json['total']),
      used: asInt(json['used']),
      free: asInt(json['free']),
      usedPercent: asDouble(json['used_percent']),
      inodesTotal: asInt(json['inodes_total']),
      inodesUsed: asInt(json['inodes_used']),
      inodesUsedPercent: asDouble(json['inodes_used_percent']),
    );
  }

  final String device;
  final String mount;
  final String fsType;
  final int total;
  final int used;
  final int free;
  final double usedPercent;
  final int inodesTotal;
  final int inodesUsed;
  final double inodesUsedPercent;
}

class DiskIoInfo {
  const DiskIoInfo({
    this.device = '',
    this.readBytes = 0,
    this.writeBytes = 0,
    this.readOps = 0,
    this.writeOps = 0,
    this.readTimeMs = 0,
    this.writeTimeMs = 0,
  });

  factory DiskIoInfo.fromJson(Map<String, dynamic> json) {
    return DiskIoInfo(
      device: asString(json['device']),
      readBytes: asInt(json['read_bytes']),
      writeBytes: asInt(json['write_bytes']),
      readOps: asInt(json['read_ops']),
      writeOps: asInt(json['write_ops']),
      readTimeMs: asInt(json['read_time_ms']),
      writeTimeMs: asInt(json['write_time_ms']),
    );
  }

  final String device;
  final int readBytes;
  final int writeBytes;
  final int readOps;
  final int writeOps;
  final int readTimeMs;
  final int writeTimeMs;
}

class NetworkInfo {
  const NetworkInfo({
    this.iface = '',
    this.up = false,
    this.mtu = 0,
    this.mac = '',
    this.rxBytesPerSec = 0,
    this.txBytesPerSec = 0,
    this.rxTotalBytes = 0,
    this.txTotalBytes = 0,
    this.errin = 0,
    this.errout = 0,
    this.dropin = 0,
    this.dropout = 0,
  });

  factory NetworkInfo.fromJson(Map<String, dynamic> json) {
    return NetworkInfo(
      iface: asString(json['iface']),
      up: asBool(json['up']),
      mtu: asInt(json['mtu']),
      mac: asString(json['mac']),
      rxBytesPerSec: asInt(json['rx_bytes_per_sec']),
      txBytesPerSec: asInt(json['tx_bytes_per_sec']),
      rxTotalBytes: asInt(json['rx_total_bytes']),
      txTotalBytes: asInt(json['tx_total_bytes']),
      errin: asInt(json['errin']),
      errout: asInt(json['errout']),
      dropin: asInt(json['dropin']),
      dropout: asInt(json['dropout']),
    );
  }

  final String iface;
  final bool up;
  final int mtu;
  final String mac;
  final int rxBytesPerSec;
  final int txBytesPerSec;
  final int rxTotalBytes;
  final int txTotalBytes;
  final int errin;
  final int errout;
  final int dropin;
  final int dropout;
}

class GpuInfo {
  const GpuInfo({
    this.index = 0,
    this.vendor = '',
    this.name = '',
    this.busyPercent,
    this.tempC,
    this.memUsed = 0,
    this.memTotal = 0,
  });

  factory GpuInfo.fromJson(Map<String, dynamic> json) {
    return GpuInfo(
      index: asInt(json['index']),
      vendor: asString(json['vendor']),
      name: asString(json['name']),
      busyPercent: asDoubleOrNull(json['busy_percent']),
      tempC: asDoubleOrNull(json['temp_c']),
      memUsed: asInt(json['mem_used_bytes']),
      memTotal: asInt(json['mem_total_bytes']),
    );
  }

  final int index;
  final String vendor;
  final String name;
  final double? busyPercent;
  final double? tempC;
  final int memUsed;
  final int memTotal;
}

class ContainerInfo {
  const ContainerInfo({
    this.id = '',
    this.name = '',
    this.image = '',
    this.state = '',
    this.status = '',
    this.health = '',
    this.restartCount = 0,
    this.startedAt,
    this.uptimeSec = 0,
    this.cpuPercent = 0,
    this.memUsed = 0,
    this.memLimit = 0,
    this.memPercent = 0,
    this.netRxBytes = 0,
    this.netTxBytes = 0,
    this.pids = 0,
    this.blockRead = 0,
    this.blockWrite = 0,
  });

  factory ContainerInfo.fromJson(Map<String, dynamic> json) {
    final rawStartedAt = asStringOrNull(json['started_at']);
    final startedAt = rawStartedAt == null
        ? null
        : parseTimestamp(rawStartedAt);
    return ContainerInfo(
      id: asString(json['id']),
      name: asString(json['name']),
      image: asString(json['image']),
      state: asString(json['state']),
      status: asString(json['status']),
      health: asString(json['health']),
      restartCount: asInt(json['restart_count']),
      startedAt: startedAt != null && startedAt.year > 1 ? startedAt : null,
      uptimeSec: asInt(json['uptime_sec']),
      cpuPercent: asDouble(json['cpu_percent']),
      memUsed: asInt(json['mem_used_bytes']),
      memLimit: asInt(json['mem_limit_bytes']),
      memPercent: asDouble(json['mem_percent']),
      netRxBytes: asInt(json['net_rx_bytes']),
      netTxBytes: asInt(json['net_tx_bytes']),
      pids: asInt(json['pids']),
      blockRead: asInt(json['block_read_bytes']),
      blockWrite: asInt(json['block_write_bytes']),
    );
  }

  final String id;
  final String name;
  final String image;
  final String state;
  final String status;
  final String health;
  final int restartCount;
  final DateTime? startedAt;
  final int uptimeSec;
  final double cpuPercent;
  final int memUsed;
  final int memLimit;
  final double memPercent;
  final int netRxBytes;
  final int netTxBytes;
  final int pids;
  final int blockRead;
  final int blockWrite;

  bool get isRunning => state == 'running';
}

class DockerInfo {
  const DockerInfo({
    this.available = false,
    this.error = '',
    this.containers = const [],
  });

  factory DockerInfo.fromJson(Map<String, dynamic> json) {
    return DockerInfo(
      available: asBool(json['available']),
      error: asString(json['error']),
      containers: asList(json['containers'])
          .map((item) => ContainerInfo.fromJson(asMap(item)))
          .toList(growable: false),
    );
  }

  final bool available;
  final String error;
  final List<ContainerInfo> containers;

  int get runningCount => containers.where((c) => c.isRunning).length;
}

class ProcessInfo {
  const ProcessInfo({
    this.pid = 0,
    this.name = '',
    this.cpuPercent = 0,
    this.memoryPercent = 0,
    this.rssBytes = 0,
    this.commandLine = '',
  });

  factory ProcessInfo.fromJson(Map<String, dynamic> json) {
    return ProcessInfo(
      pid: asInt(json['pid']),
      name: asString(json['name']),
      cpuPercent: asDouble(json['cpu_percent']),
      memoryPercent: asDouble(json['memory_percent']),
      rssBytes: asInt(json['rss_bytes']),
      commandLine: asString(json['command_line']),
    );
  }

  final int pid;
  final String name;
  final double cpuPercent;
  final double memoryPercent;
  final int rssBytes;
  final String commandLine;
}

class ServiceInfo {
  const ServiceInfo({
    this.name = '',
    this.load = '',
    this.active = '',
    this.sub = '',
    this.description = '',
  });

  factory ServiceInfo.fromJson(Map<String, dynamic> json) {
    return ServiceInfo(
      name: asString(json['name']),
      load: asString(json['load']),
      active: asString(json['active']),
      sub: asString(json['sub']),
      description: asString(json['description']),
    );
  }

  final String name;
  final String load;
  final String active;
  final String sub;
  final String description;
}

class FanInfo {
  const FanInfo({this.name = '', this.rpm = 0});

  factory FanInfo.fromJson(Map<String, dynamic> json) {
    return FanInfo(name: asString(json['name']), rpm: asDouble(json['rpm']));
  }

  final String name;
  final double rpm;
}

class PowerInfo {
  const PowerInfo({
    this.name = '',
    this.type = '',
    this.status = '',
    this.online,
    this.capacityPercent = 0,
    this.energyNowWh = 0,
    this.powerNowW = 0,
    this.voltageNowV = 0,
  });

  factory PowerInfo.fromJson(Map<String, dynamic> json) {
    return PowerInfo(
      name: asString(json['name']),
      type: asString(json['type']),
      status: asString(json['status']),
      online: json['online'] is bool ? json['online'] as bool : null,
      capacityPercent: asDouble(json['capacity_percent']),
      energyNowWh: asDouble(json['energy_now_wh']),
      powerNowW: asDouble(json['power_now_w']),
      voltageNowV: asDouble(json['voltage_now_v']),
    );
  }

  final String name;
  final String type;
  final String status;
  final bool? online;
  final double capacityPercent;
  final double energyNowWh;
  final double powerNowW;
  final double voltageNowV;
}

class RaidInfo {
  const RaidInfo({
    this.name = '',
    this.level = '',
    this.state = '',
    this.devices = 0,
    this.failed = 0,
  });

  factory RaidInfo.fromJson(Map<String, dynamic> json) {
    return RaidInfo(
      name: asString(json['name']),
      level: asString(json['level']),
      state: asString(json['state']),
      devices: asInt(json['devices']),
      failed: asInt(json['failed']),
    );
  }

  final String name;
  final String level;
  final String state;
  final int devices;
  final int failed;
}

class ZfsInfo {
  const ZfsInfo({
    this.name = '',
    this.state = '',
    this.sizeBytes = 0,
    this.allocBytes = 0,
    this.freeBytes = 0,
  });

  factory ZfsInfo.fromJson(Map<String, dynamic> json) {
    return ZfsInfo(
      name: asString(json['name']),
      state: asString(json['state']),
      sizeBytes: asInt(json['size_bytes']),
      allocBytes: asInt(json['alloc_bytes']),
      freeBytes: asInt(json['free_bytes']),
    );
  }

  final String name;
  final String state;
  final int sizeBytes;
  final int allocBytes;
  final int freeBytes;
}

class SmartInfo {
  const SmartInfo({
    this.device = '',
    this.model = '',
    this.passed = false,
    this.tempC,
  });

  factory SmartInfo.fromJson(Map<String, dynamic> json) {
    return SmartInfo(
      device: asString(json['device']),
      model: asString(json['model']),
      passed: asBool(json['passed']),
      tempC: asDoubleOrNull(json['temp_c']),
    );
  }

  final String device;
  final String model;
  final bool passed;
  final double? tempC;
}
