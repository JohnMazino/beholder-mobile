// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ServerRecordsTable extends ServerRecords
    with TableInfo<$ServerRecordsTable, ServerRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServerRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customNameMeta = const VerificationMeta(
    'customName',
  );
  @override
  late final GeneratedColumn<String> customName = GeneratedColumn<String>(
    'custom_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _hostMeta = const VerificationMeta('host');
  @override
  late final GeneratedColumn<String> host = GeneratedColumn<String>(
    'host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portMeta = const VerificationMeta('port');
  @override
  late final GeneratedColumn<int> port = GeneratedColumn<int>(
    'port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicHostMeta = const VerificationMeta(
    'publicHost',
  );
  @override
  late final GeneratedColumn<String> publicHost = GeneratedColumn<String>(
    'public_host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _mdnsNameMeta = const VerificationMeta(
    'mdnsName',
  );
  @override
  late final GeneratedColumn<String> mdnsName = GeneratedColumn<String>(
    'mdns_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<String> serverVersion = GeneratedColumn<String>(
    'server_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fingerprintHexMeta = const VerificationMeta(
    'fingerprintHex',
  );
  @override
  late final GeneratedColumn<String> fingerprintHex = GeneratedColumn<String>(
    'fingerprint_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenMeta = const VerificationMeta(
    'lastSeen',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeen = GeneratedColumn<DateTime>(
    'last_seen',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _selectedMeta = const VerificationMeta(
    'selected',
  );
  @override
  late final GeneratedColumn<bool> selected = GeneratedColumn<bool>(
    'selected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("selected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    customName,
    host,
    port,
    publicHost,
    mdnsName,
    serverVersion,
    fingerprintHex,
    createdAt,
    lastSeen,
    selected,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'server_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServerRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('custom_name')) {
      context.handle(
        _customNameMeta,
        customName.isAcceptableOrUnknown(data['custom_name']!, _customNameMeta),
      );
    }
    if (data.containsKey('host')) {
      context.handle(
        _hostMeta,
        host.isAcceptableOrUnknown(data['host']!, _hostMeta),
      );
    } else if (isInserting) {
      context.missing(_hostMeta);
    }
    if (data.containsKey('port')) {
      context.handle(
        _portMeta,
        port.isAcceptableOrUnknown(data['port']!, _portMeta),
      );
    } else if (isInserting) {
      context.missing(_portMeta);
    }
    if (data.containsKey('public_host')) {
      context.handle(
        _publicHostMeta,
        publicHost.isAcceptableOrUnknown(data['public_host']!, _publicHostMeta),
      );
    }
    if (data.containsKey('mdns_name')) {
      context.handle(
        _mdnsNameMeta,
        mdnsName.isAcceptableOrUnknown(data['mdns_name']!, _mdnsNameMeta),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('fingerprint_hex')) {
      context.handle(
        _fingerprintHexMeta,
        fingerprintHex.isAcceptableOrUnknown(
          data['fingerprint_hex']!,
          _fingerprintHexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintHexMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_seen')) {
      context.handle(
        _lastSeenMeta,
        lastSeen.isAcceptableOrUnknown(data['last_seen']!, _lastSeenMeta),
      );
    }
    if (data.containsKey('selected')) {
      context.handle(
        _selectedMeta,
        selected.isAcceptableOrUnknown(data['selected']!, _selectedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServerRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServerRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      customName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_name'],
      )!,
      host: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host'],
      )!,
      port: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}port'],
      )!,
      publicHost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_host'],
      )!,
      mdnsName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mdns_name'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_version'],
      )!,
      fingerprintHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint_hex'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen'],
      ),
      selected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}selected'],
      )!,
    );
  }

  @override
  $ServerRecordsTable createAlias(String alias) {
    return $ServerRecordsTable(attachedDatabase, alias);
  }
}

class ServerRecord extends DataClass implements Insertable<ServerRecord> {
  final String id;
  final String name;
  final String customName;
  final String host;
  final int port;
  final String publicHost;
  final String mdnsName;
  final String serverVersion;
  final String fingerprintHex;
  final DateTime createdAt;
  final DateTime? lastSeen;
  final bool selected;
  const ServerRecord({
    required this.id,
    required this.name,
    required this.customName,
    required this.host,
    required this.port,
    required this.publicHost,
    required this.mdnsName,
    required this.serverVersion,
    required this.fingerprintHex,
    required this.createdAt,
    this.lastSeen,
    required this.selected,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['custom_name'] = Variable<String>(customName);
    map['host'] = Variable<String>(host);
    map['port'] = Variable<int>(port);
    map['public_host'] = Variable<String>(publicHost);
    map['mdns_name'] = Variable<String>(mdnsName);
    map['server_version'] = Variable<String>(serverVersion);
    map['fingerprint_hex'] = Variable<String>(fingerprintHex);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastSeen != null) {
      map['last_seen'] = Variable<DateTime>(lastSeen);
    }
    map['selected'] = Variable<bool>(selected);
    return map;
  }

  ServerRecordsCompanion toCompanion(bool nullToAbsent) {
    return ServerRecordsCompanion(
      id: Value(id),
      name: Value(name),
      customName: Value(customName),
      host: Value(host),
      port: Value(port),
      publicHost: Value(publicHost),
      mdnsName: Value(mdnsName),
      serverVersion: Value(serverVersion),
      fingerprintHex: Value(fingerprintHex),
      createdAt: Value(createdAt),
      lastSeen: lastSeen == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeen),
      selected: Value(selected),
    );
  }

  factory ServerRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServerRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      customName: serializer.fromJson<String>(json['customName']),
      host: serializer.fromJson<String>(json['host']),
      port: serializer.fromJson<int>(json['port']),
      publicHost: serializer.fromJson<String>(json['publicHost']),
      mdnsName: serializer.fromJson<String>(json['mdnsName']),
      serverVersion: serializer.fromJson<String>(json['serverVersion']),
      fingerprintHex: serializer.fromJson<String>(json['fingerprintHex']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastSeen: serializer.fromJson<DateTime?>(json['lastSeen']),
      selected: serializer.fromJson<bool>(json['selected']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'customName': serializer.toJson<String>(customName),
      'host': serializer.toJson<String>(host),
      'port': serializer.toJson<int>(port),
      'publicHost': serializer.toJson<String>(publicHost),
      'mdnsName': serializer.toJson<String>(mdnsName),
      'serverVersion': serializer.toJson<String>(serverVersion),
      'fingerprintHex': serializer.toJson<String>(fingerprintHex),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastSeen': serializer.toJson<DateTime?>(lastSeen),
      'selected': serializer.toJson<bool>(selected),
    };
  }

  ServerRecord copyWith({
    String? id,
    String? name,
    String? customName,
    String? host,
    int? port,
    String? publicHost,
    String? mdnsName,
    String? serverVersion,
    String? fingerprintHex,
    DateTime? createdAt,
    Value<DateTime?> lastSeen = const Value.absent(),
    bool? selected,
  }) => ServerRecord(
    id: id ?? this.id,
    name: name ?? this.name,
    customName: customName ?? this.customName,
    host: host ?? this.host,
    port: port ?? this.port,
    publicHost: publicHost ?? this.publicHost,
    mdnsName: mdnsName ?? this.mdnsName,
    serverVersion: serverVersion ?? this.serverVersion,
    fingerprintHex: fingerprintHex ?? this.fingerprintHex,
    createdAt: createdAt ?? this.createdAt,
    lastSeen: lastSeen.present ? lastSeen.value : this.lastSeen,
    selected: selected ?? this.selected,
  );
  ServerRecord copyWithCompanion(ServerRecordsCompanion data) {
    return ServerRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      customName: data.customName.present
          ? data.customName.value
          : this.customName,
      host: data.host.present ? data.host.value : this.host,
      port: data.port.present ? data.port.value : this.port,
      publicHost: data.publicHost.present
          ? data.publicHost.value
          : this.publicHost,
      mdnsName: data.mdnsName.present ? data.mdnsName.value : this.mdnsName,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      fingerprintHex: data.fingerprintHex.present
          ? data.fingerprintHex.value
          : this.fingerprintHex,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastSeen: data.lastSeen.present ? data.lastSeen.value : this.lastSeen,
      selected: data.selected.present ? data.selected.value : this.selected,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServerRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('customName: $customName, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('publicHost: $publicHost, ')
          ..write('mdnsName: $mdnsName, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('fingerprintHex: $fingerprintHex, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('selected: $selected')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    customName,
    host,
    port,
    publicHost,
    mdnsName,
    serverVersion,
    fingerprintHex,
    createdAt,
    lastSeen,
    selected,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServerRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.customName == this.customName &&
          other.host == this.host &&
          other.port == this.port &&
          other.publicHost == this.publicHost &&
          other.mdnsName == this.mdnsName &&
          other.serverVersion == this.serverVersion &&
          other.fingerprintHex == this.fingerprintHex &&
          other.createdAt == this.createdAt &&
          other.lastSeen == this.lastSeen &&
          other.selected == this.selected);
}

class ServerRecordsCompanion extends UpdateCompanion<ServerRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> customName;
  final Value<String> host;
  final Value<int> port;
  final Value<String> publicHost;
  final Value<String> mdnsName;
  final Value<String> serverVersion;
  final Value<String> fingerprintHex;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastSeen;
  final Value<bool> selected;
  final Value<int> rowid;
  const ServerRecordsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.customName = const Value.absent(),
    this.host = const Value.absent(),
    this.port = const Value.absent(),
    this.publicHost = const Value.absent(),
    this.mdnsName = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.fingerprintHex = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.selected = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServerRecordsCompanion.insert({
    required String id,
    required String name,
    this.customName = const Value.absent(),
    required String host,
    required int port,
    this.publicHost = const Value.absent(),
    this.mdnsName = const Value.absent(),
    this.serverVersion = const Value.absent(),
    required String fingerprintHex,
    required DateTime createdAt,
    this.lastSeen = const Value.absent(),
    this.selected = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       host = Value(host),
       port = Value(port),
       fingerprintHex = Value(fingerprintHex),
       createdAt = Value(createdAt);
  static Insertable<ServerRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? customName,
    Expression<String>? host,
    Expression<int>? port,
    Expression<String>? publicHost,
    Expression<String>? mdnsName,
    Expression<String>? serverVersion,
    Expression<String>? fingerprintHex,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastSeen,
    Expression<bool>? selected,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (customName != null) 'custom_name': customName,
      if (host != null) 'host': host,
      if (port != null) 'port': port,
      if (publicHost != null) 'public_host': publicHost,
      if (mdnsName != null) 'mdns_name': mdnsName,
      if (serverVersion != null) 'server_version': serverVersion,
      if (fingerprintHex != null) 'fingerprint_hex': fingerprintHex,
      if (createdAt != null) 'created_at': createdAt,
      if (lastSeen != null) 'last_seen': lastSeen,
      if (selected != null) 'selected': selected,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServerRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? customName,
    Value<String>? host,
    Value<int>? port,
    Value<String>? publicHost,
    Value<String>? mdnsName,
    Value<String>? serverVersion,
    Value<String>? fingerprintHex,
    Value<DateTime>? createdAt,
    Value<DateTime?>? lastSeen,
    Value<bool>? selected,
    Value<int>? rowid,
  }) {
    return ServerRecordsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      customName: customName ?? this.customName,
      host: host ?? this.host,
      port: port ?? this.port,
      publicHost: publicHost ?? this.publicHost,
      mdnsName: mdnsName ?? this.mdnsName,
      serverVersion: serverVersion ?? this.serverVersion,
      fingerprintHex: fingerprintHex ?? this.fingerprintHex,
      createdAt: createdAt ?? this.createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
      selected: selected ?? this.selected,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (customName.present) {
      map['custom_name'] = Variable<String>(customName.value);
    }
    if (host.present) {
      map['host'] = Variable<String>(host.value);
    }
    if (port.present) {
      map['port'] = Variable<int>(port.value);
    }
    if (publicHost.present) {
      map['public_host'] = Variable<String>(publicHost.value);
    }
    if (mdnsName.present) {
      map['mdns_name'] = Variable<String>(mdnsName.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<String>(serverVersion.value);
    }
    if (fingerprintHex.present) {
      map['fingerprint_hex'] = Variable<String>(fingerprintHex.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastSeen.present) {
      map['last_seen'] = Variable<DateTime>(lastSeen.value);
    }
    if (selected.present) {
      map['selected'] = Variable<bool>(selected.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServerRecordsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('customName: $customName, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('publicHost: $publicHost, ')
          ..write('mdnsName: $mdnsName, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('fingerprintHex: $fingerprintHex, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('selected: $selected, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SampleRecordsTable extends SampleRecords
    with TableInfo<$SampleRecordsTable, SampleRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SampleRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES server_records (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cpuPercentMeta = const VerificationMeta(
    'cpuPercent',
  );
  @override
  late final GeneratedColumn<double> cpuPercent = GeneratedColumn<double>(
    'cpu_percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memPercentMeta = const VerificationMeta(
    'memPercent',
  );
  @override
  late final GeneratedColumn<double> memPercent = GeneratedColumn<double>(
    'mem_percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _swapPercentMeta = const VerificationMeta(
    'swapPercent',
  );
  @override
  late final GeneratedColumn<double> swapPercent = GeneratedColumn<double>(
    'swap_percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _diskPercentMeta = const VerificationMeta(
    'diskPercent',
  );
  @override
  late final GeneratedColumn<double> diskPercent = GeneratedColumn<double>(
    'disk_percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _netRxPerSecMeta = const VerificationMeta(
    'netRxPerSec',
  );
  @override
  late final GeneratedColumn<double> netRxPerSec = GeneratedColumn<double>(
    'net_rx_per_sec',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _netTxPerSecMeta = const VerificationMeta(
    'netTxPerSec',
  );
  @override
  late final GeneratedColumn<double> netTxPerSec = GeneratedColumn<double>(
    'net_tx_per_sec',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gpuPercentMeta = const VerificationMeta(
    'gpuPercent',
  );
  @override
  late final GeneratedColumn<double> gpuPercent = GeneratedColumn<double>(
    'gpu_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gpuTempCMeta = const VerificationMeta(
    'gpuTempC',
  );
  @override
  late final GeneratedColumn<double> gpuTempC = GeneratedColumn<double>(
    'gpu_temp_c',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverId,
    timestamp,
    cpuPercent,
    memPercent,
    swapPercent,
    diskPercent,
    netRxPerSec,
    netTxPerSec,
    gpuPercent,
    gpuTempC,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sample_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SampleRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('cpu_percent')) {
      context.handle(
        _cpuPercentMeta,
        cpuPercent.isAcceptableOrUnknown(data['cpu_percent']!, _cpuPercentMeta),
      );
    } else if (isInserting) {
      context.missing(_cpuPercentMeta);
    }
    if (data.containsKey('mem_percent')) {
      context.handle(
        _memPercentMeta,
        memPercent.isAcceptableOrUnknown(data['mem_percent']!, _memPercentMeta),
      );
    } else if (isInserting) {
      context.missing(_memPercentMeta);
    }
    if (data.containsKey('swap_percent')) {
      context.handle(
        _swapPercentMeta,
        swapPercent.isAcceptableOrUnknown(
          data['swap_percent']!,
          _swapPercentMeta,
        ),
      );
    }
    if (data.containsKey('disk_percent')) {
      context.handle(
        _diskPercentMeta,
        diskPercent.isAcceptableOrUnknown(
          data['disk_percent']!,
          _diskPercentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_diskPercentMeta);
    }
    if (data.containsKey('net_rx_per_sec')) {
      context.handle(
        _netRxPerSecMeta,
        netRxPerSec.isAcceptableOrUnknown(
          data['net_rx_per_sec']!,
          _netRxPerSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_netRxPerSecMeta);
    }
    if (data.containsKey('net_tx_per_sec')) {
      context.handle(
        _netTxPerSecMeta,
        netTxPerSec.isAcceptableOrUnknown(
          data['net_tx_per_sec']!,
          _netTxPerSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_netTxPerSecMeta);
    }
    if (data.containsKey('gpu_percent')) {
      context.handle(
        _gpuPercentMeta,
        gpuPercent.isAcceptableOrUnknown(data['gpu_percent']!, _gpuPercentMeta),
      );
    }
    if (data.containsKey('gpu_temp_c')) {
      context.handle(
        _gpuTempCMeta,
        gpuTempC.isAcceptableOrUnknown(data['gpu_temp_c']!, _gpuTempCMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SampleRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SampleRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      cpuPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cpu_percent'],
      )!,
      memPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mem_percent'],
      )!,
      swapPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}swap_percent'],
      )!,
      diskPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}disk_percent'],
      )!,
      netRxPerSec: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}net_rx_per_sec'],
      )!,
      netTxPerSec: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}net_tx_per_sec'],
      )!,
      gpuPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gpu_percent'],
      ),
      gpuTempC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gpu_temp_c'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $SampleRecordsTable createAlias(String alias) {
    return $SampleRecordsTable(attachedDatabase, alias);
  }
}

class SampleRecord extends DataClass implements Insertable<SampleRecord> {
  final int id;
  final String serverId;
  final DateTime timestamp;
  final double cpuPercent;
  final double memPercent;
  final double swapPercent;
  final double diskPercent;
  final double netRxPerSec;
  final double netTxPerSec;
  final double? gpuPercent;
  final double? gpuTempC;
  final String status;
  const SampleRecord({
    required this.id,
    required this.serverId,
    required this.timestamp,
    required this.cpuPercent,
    required this.memPercent,
    required this.swapPercent,
    required this.diskPercent,
    required this.netRxPerSec,
    required this.netTxPerSec,
    this.gpuPercent,
    this.gpuTempC,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['server_id'] = Variable<String>(serverId);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['cpu_percent'] = Variable<double>(cpuPercent);
    map['mem_percent'] = Variable<double>(memPercent);
    map['swap_percent'] = Variable<double>(swapPercent);
    map['disk_percent'] = Variable<double>(diskPercent);
    map['net_rx_per_sec'] = Variable<double>(netRxPerSec);
    map['net_tx_per_sec'] = Variable<double>(netTxPerSec);
    if (!nullToAbsent || gpuPercent != null) {
      map['gpu_percent'] = Variable<double>(gpuPercent);
    }
    if (!nullToAbsent || gpuTempC != null) {
      map['gpu_temp_c'] = Variable<double>(gpuTempC);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  SampleRecordsCompanion toCompanion(bool nullToAbsent) {
    return SampleRecordsCompanion(
      id: Value(id),
      serverId: Value(serverId),
      timestamp: Value(timestamp),
      cpuPercent: Value(cpuPercent),
      memPercent: Value(memPercent),
      swapPercent: Value(swapPercent),
      diskPercent: Value(diskPercent),
      netRxPerSec: Value(netRxPerSec),
      netTxPerSec: Value(netTxPerSec),
      gpuPercent: gpuPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(gpuPercent),
      gpuTempC: gpuTempC == null && nullToAbsent
          ? const Value.absent()
          : Value(gpuTempC),
      status: Value(status),
    );
  }

  factory SampleRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SampleRecord(
      id: serializer.fromJson<int>(json['id']),
      serverId: serializer.fromJson<String>(json['serverId']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      cpuPercent: serializer.fromJson<double>(json['cpuPercent']),
      memPercent: serializer.fromJson<double>(json['memPercent']),
      swapPercent: serializer.fromJson<double>(json['swapPercent']),
      diskPercent: serializer.fromJson<double>(json['diskPercent']),
      netRxPerSec: serializer.fromJson<double>(json['netRxPerSec']),
      netTxPerSec: serializer.fromJson<double>(json['netTxPerSec']),
      gpuPercent: serializer.fromJson<double?>(json['gpuPercent']),
      gpuTempC: serializer.fromJson<double?>(json['gpuTempC']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'serverId': serializer.toJson<String>(serverId),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'cpuPercent': serializer.toJson<double>(cpuPercent),
      'memPercent': serializer.toJson<double>(memPercent),
      'swapPercent': serializer.toJson<double>(swapPercent),
      'diskPercent': serializer.toJson<double>(diskPercent),
      'netRxPerSec': serializer.toJson<double>(netRxPerSec),
      'netTxPerSec': serializer.toJson<double>(netTxPerSec),
      'gpuPercent': serializer.toJson<double?>(gpuPercent),
      'gpuTempC': serializer.toJson<double?>(gpuTempC),
      'status': serializer.toJson<String>(status),
    };
  }

  SampleRecord copyWith({
    int? id,
    String? serverId,
    DateTime? timestamp,
    double? cpuPercent,
    double? memPercent,
    double? swapPercent,
    double? diskPercent,
    double? netRxPerSec,
    double? netTxPerSec,
    Value<double?> gpuPercent = const Value.absent(),
    Value<double?> gpuTempC = const Value.absent(),
    String? status,
  }) => SampleRecord(
    id: id ?? this.id,
    serverId: serverId ?? this.serverId,
    timestamp: timestamp ?? this.timestamp,
    cpuPercent: cpuPercent ?? this.cpuPercent,
    memPercent: memPercent ?? this.memPercent,
    swapPercent: swapPercent ?? this.swapPercent,
    diskPercent: diskPercent ?? this.diskPercent,
    netRxPerSec: netRxPerSec ?? this.netRxPerSec,
    netTxPerSec: netTxPerSec ?? this.netTxPerSec,
    gpuPercent: gpuPercent.present ? gpuPercent.value : this.gpuPercent,
    gpuTempC: gpuTempC.present ? gpuTempC.value : this.gpuTempC,
    status: status ?? this.status,
  );
  SampleRecord copyWithCompanion(SampleRecordsCompanion data) {
    return SampleRecord(
      id: data.id.present ? data.id.value : this.id,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      cpuPercent: data.cpuPercent.present
          ? data.cpuPercent.value
          : this.cpuPercent,
      memPercent: data.memPercent.present
          ? data.memPercent.value
          : this.memPercent,
      swapPercent: data.swapPercent.present
          ? data.swapPercent.value
          : this.swapPercent,
      diskPercent: data.diskPercent.present
          ? data.diskPercent.value
          : this.diskPercent,
      netRxPerSec: data.netRxPerSec.present
          ? data.netRxPerSec.value
          : this.netRxPerSec,
      netTxPerSec: data.netTxPerSec.present
          ? data.netTxPerSec.value
          : this.netTxPerSec,
      gpuPercent: data.gpuPercent.present
          ? data.gpuPercent.value
          : this.gpuPercent,
      gpuTempC: data.gpuTempC.present ? data.gpuTempC.value : this.gpuTempC,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SampleRecord(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('timestamp: $timestamp, ')
          ..write('cpuPercent: $cpuPercent, ')
          ..write('memPercent: $memPercent, ')
          ..write('swapPercent: $swapPercent, ')
          ..write('diskPercent: $diskPercent, ')
          ..write('netRxPerSec: $netRxPerSec, ')
          ..write('netTxPerSec: $netTxPerSec, ')
          ..write('gpuPercent: $gpuPercent, ')
          ..write('gpuTempC: $gpuTempC, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverId,
    timestamp,
    cpuPercent,
    memPercent,
    swapPercent,
    diskPercent,
    netRxPerSec,
    netTxPerSec,
    gpuPercent,
    gpuTempC,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SampleRecord &&
          other.id == this.id &&
          other.serverId == this.serverId &&
          other.timestamp == this.timestamp &&
          other.cpuPercent == this.cpuPercent &&
          other.memPercent == this.memPercent &&
          other.swapPercent == this.swapPercent &&
          other.diskPercent == this.diskPercent &&
          other.netRxPerSec == this.netRxPerSec &&
          other.netTxPerSec == this.netTxPerSec &&
          other.gpuPercent == this.gpuPercent &&
          other.gpuTempC == this.gpuTempC &&
          other.status == this.status);
}

class SampleRecordsCompanion extends UpdateCompanion<SampleRecord> {
  final Value<int> id;
  final Value<String> serverId;
  final Value<DateTime> timestamp;
  final Value<double> cpuPercent;
  final Value<double> memPercent;
  final Value<double> swapPercent;
  final Value<double> diskPercent;
  final Value<double> netRxPerSec;
  final Value<double> netTxPerSec;
  final Value<double?> gpuPercent;
  final Value<double?> gpuTempC;
  final Value<String> status;
  const SampleRecordsCompanion({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.cpuPercent = const Value.absent(),
    this.memPercent = const Value.absent(),
    this.swapPercent = const Value.absent(),
    this.diskPercent = const Value.absent(),
    this.netRxPerSec = const Value.absent(),
    this.netTxPerSec = const Value.absent(),
    this.gpuPercent = const Value.absent(),
    this.gpuTempC = const Value.absent(),
    this.status = const Value.absent(),
  });
  SampleRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String serverId,
    required DateTime timestamp,
    required double cpuPercent,
    required double memPercent,
    this.swapPercent = const Value.absent(),
    required double diskPercent,
    required double netRxPerSec,
    required double netTxPerSec,
    this.gpuPercent = const Value.absent(),
    this.gpuTempC = const Value.absent(),
    required String status,
  }) : serverId = Value(serverId),
       timestamp = Value(timestamp),
       cpuPercent = Value(cpuPercent),
       memPercent = Value(memPercent),
       diskPercent = Value(diskPercent),
       netRxPerSec = Value(netRxPerSec),
       netTxPerSec = Value(netTxPerSec),
       status = Value(status);
  static Insertable<SampleRecord> custom({
    Expression<int>? id,
    Expression<String>? serverId,
    Expression<DateTime>? timestamp,
    Expression<double>? cpuPercent,
    Expression<double>? memPercent,
    Expression<double>? swapPercent,
    Expression<double>? diskPercent,
    Expression<double>? netRxPerSec,
    Expression<double>? netTxPerSec,
    Expression<double>? gpuPercent,
    Expression<double>? gpuTempC,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverId != null) 'server_id': serverId,
      if (timestamp != null) 'timestamp': timestamp,
      if (cpuPercent != null) 'cpu_percent': cpuPercent,
      if (memPercent != null) 'mem_percent': memPercent,
      if (swapPercent != null) 'swap_percent': swapPercent,
      if (diskPercent != null) 'disk_percent': diskPercent,
      if (netRxPerSec != null) 'net_rx_per_sec': netRxPerSec,
      if (netTxPerSec != null) 'net_tx_per_sec': netTxPerSec,
      if (gpuPercent != null) 'gpu_percent': gpuPercent,
      if (gpuTempC != null) 'gpu_temp_c': gpuTempC,
      if (status != null) 'status': status,
    });
  }

  SampleRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? serverId,
    Value<DateTime>? timestamp,
    Value<double>? cpuPercent,
    Value<double>? memPercent,
    Value<double>? swapPercent,
    Value<double>? diskPercent,
    Value<double>? netRxPerSec,
    Value<double>? netTxPerSec,
    Value<double?>? gpuPercent,
    Value<double?>? gpuTempC,
    Value<String>? status,
  }) {
    return SampleRecordsCompanion(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      timestamp: timestamp ?? this.timestamp,
      cpuPercent: cpuPercent ?? this.cpuPercent,
      memPercent: memPercent ?? this.memPercent,
      swapPercent: swapPercent ?? this.swapPercent,
      diskPercent: diskPercent ?? this.diskPercent,
      netRxPerSec: netRxPerSec ?? this.netRxPerSec,
      netTxPerSec: netTxPerSec ?? this.netTxPerSec,
      gpuPercent: gpuPercent ?? this.gpuPercent,
      gpuTempC: gpuTempC ?? this.gpuTempC,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (cpuPercent.present) {
      map['cpu_percent'] = Variable<double>(cpuPercent.value);
    }
    if (memPercent.present) {
      map['mem_percent'] = Variable<double>(memPercent.value);
    }
    if (swapPercent.present) {
      map['swap_percent'] = Variable<double>(swapPercent.value);
    }
    if (diskPercent.present) {
      map['disk_percent'] = Variable<double>(diskPercent.value);
    }
    if (netRxPerSec.present) {
      map['net_rx_per_sec'] = Variable<double>(netRxPerSec.value);
    }
    if (netTxPerSec.present) {
      map['net_tx_per_sec'] = Variable<double>(netTxPerSec.value);
    }
    if (gpuPercent.present) {
      map['gpu_percent'] = Variable<double>(gpuPercent.value);
    }
    if (gpuTempC.present) {
      map['gpu_temp_c'] = Variable<double>(gpuTempC.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SampleRecordsCompanion(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('timestamp: $timestamp, ')
          ..write('cpuPercent: $cpuPercent, ')
          ..write('memPercent: $memPercent, ')
          ..write('swapPercent: $swapPercent, ')
          ..write('diskPercent: $diskPercent, ')
          ..write('netRxPerSec: $netRxPerSec, ')
          ..write('netTxPerSec: $netTxPerSec, ')
          ..write('gpuPercent: $gpuPercent, ')
          ..write('gpuTempC: $gpuTempC, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $SettingsRecordsTable extends SettingsRecords
    with TableInfo<$SettingsRecordsTable, SettingsRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingsRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRecord(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsRecordsTable createAlias(String alias) {
    return $SettingsRecordsTable(attachedDatabase, alias);
  }
}

class SettingsRecord extends DataClass implements Insertable<SettingsRecord> {
  final String key;
  final String value;
  const SettingsRecord({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsRecordsCompanion toCompanion(bool nullToAbsent) {
    return SettingsRecordsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingsRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRecord(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingsRecord copyWith({String? key, String? value}) =>
      SettingsRecord(key: key ?? this.key, value: value ?? this.value);
  SettingsRecord copyWithCompanion(SettingsRecordsCompanion data) {
    return SettingsRecord(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRecord(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRecord &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsRecordsCompanion extends UpdateCompanion<SettingsRecord> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsRecordsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsRecordsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingsRecord> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsRecordsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsRecordsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRecordsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SnapshotCacheRecordsTable extends SnapshotCacheRecords
    with TableInfo<$SnapshotCacheRecordsTable, SnapshotCacheRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SnapshotCacheRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES server_records (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [serverId, json, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'snapshot_cache_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SnapshotCacheRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {serverId};
  @override
  SnapshotCacheRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SnapshotCacheRecord(
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $SnapshotCacheRecordsTable createAlias(String alias) {
    return $SnapshotCacheRecordsTable(attachedDatabase, alias);
  }
}

class SnapshotCacheRecord extends DataClass
    implements Insertable<SnapshotCacheRecord> {
  final String serverId;
  final String json;
  final DateTime savedAt;
  const SnapshotCacheRecord({
    required this.serverId,
    required this.json,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['server_id'] = Variable<String>(serverId);
    map['json'] = Variable<String>(json);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  SnapshotCacheRecordsCompanion toCompanion(bool nullToAbsent) {
    return SnapshotCacheRecordsCompanion(
      serverId: Value(serverId),
      json: Value(json),
      savedAt: Value(savedAt),
    );
  }

  factory SnapshotCacheRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SnapshotCacheRecord(
      serverId: serializer.fromJson<String>(json['serverId']),
      json: serializer.fromJson<String>(json['json']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'serverId': serializer.toJson<String>(serverId),
      'json': serializer.toJson<String>(json),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  SnapshotCacheRecord copyWith({
    String? serverId,
    String? json,
    DateTime? savedAt,
  }) => SnapshotCacheRecord(
    serverId: serverId ?? this.serverId,
    json: json ?? this.json,
    savedAt: savedAt ?? this.savedAt,
  );
  SnapshotCacheRecord copyWithCompanion(SnapshotCacheRecordsCompanion data) {
    return SnapshotCacheRecord(
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      json: data.json.present ? data.json.value : this.json,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SnapshotCacheRecord(')
          ..write('serverId: $serverId, ')
          ..write('json: $json, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(serverId, json, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SnapshotCacheRecord &&
          other.serverId == this.serverId &&
          other.json == this.json &&
          other.savedAt == this.savedAt);
}

class SnapshotCacheRecordsCompanion
    extends UpdateCompanion<SnapshotCacheRecord> {
  final Value<String> serverId;
  final Value<String> json;
  final Value<DateTime> savedAt;
  final Value<int> rowid;
  const SnapshotCacheRecordsCompanion({
    this.serverId = const Value.absent(),
    this.json = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SnapshotCacheRecordsCompanion.insert({
    required String serverId,
    required String json,
    required DateTime savedAt,
    this.rowid = const Value.absent(),
  }) : serverId = Value(serverId),
       json = Value(json),
       savedAt = Value(savedAt);
  static Insertable<SnapshotCacheRecord> custom({
    Expression<String>? serverId,
    Expression<String>? json,
    Expression<DateTime>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (serverId != null) 'server_id': serverId,
      if (json != null) 'json': json,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SnapshotCacheRecordsCompanion copyWith({
    Value<String>? serverId,
    Value<String>? json,
    Value<DateTime>? savedAt,
    Value<int>? rowid,
  }) {
    return SnapshotCacheRecordsCompanion(
      serverId: serverId ?? this.serverId,
      json: json ?? this.json,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SnapshotCacheRecordsCompanion(')
          ..write('serverId: $serverId, ')
          ..write('json: $json, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlertRecordsTable extends AlertRecords
    with TableInfo<$AlertRecordsTable, AlertRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES server_records (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metricMeta = const VerificationMeta('metric');
  @override
  late final GeneratedColumn<String> metric = GeneratedColumn<String>(
    'metric',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolvedAtMeta = const VerificationMeta(
    'resolvedAt',
  );
  @override
  late final GeneratedColumn<DateTime> resolvedAt = GeneratedColumn<DateTime>(
    'resolved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverId,
    timestamp,
    level,
    metric,
    message,
    resolvedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alert_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlertRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('metric')) {
      context.handle(
        _metricMeta,
        metric.isAcceptableOrUnknown(data['metric']!, _metricMeta),
      );
    } else if (isInserting) {
      context.missing(_metricMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
        _resolvedAtMeta,
        resolvedAt.isAcceptableOrUnknown(data['resolved_at']!, _resolvedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlertRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlertRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      metric: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      resolvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}resolved_at'],
      ),
    );
  }

  @override
  $AlertRecordsTable createAlias(String alias) {
    return $AlertRecordsTable(attachedDatabase, alias);
  }
}

class AlertRecord extends DataClass implements Insertable<AlertRecord> {
  final int id;
  final String serverId;
  final DateTime timestamp;
  final String level;
  final String metric;
  final String message;
  final DateTime? resolvedAt;
  const AlertRecord({
    required this.id,
    required this.serverId,
    required this.timestamp,
    required this.level,
    required this.metric,
    required this.message,
    this.resolvedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['server_id'] = Variable<String>(serverId);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['level'] = Variable<String>(level);
    map['metric'] = Variable<String>(metric);
    map['message'] = Variable<String>(message);
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt);
    }
    return map;
  }

  AlertRecordsCompanion toCompanion(bool nullToAbsent) {
    return AlertRecordsCompanion(
      id: Value(id),
      serverId: Value(serverId),
      timestamp: Value(timestamp),
      level: Value(level),
      metric: Value(metric),
      message: Value(message),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
    );
  }

  factory AlertRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlertRecord(
      id: serializer.fromJson<int>(json['id']),
      serverId: serializer.fromJson<String>(json['serverId']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      level: serializer.fromJson<String>(json['level']),
      metric: serializer.fromJson<String>(json['metric']),
      message: serializer.fromJson<String>(json['message']),
      resolvedAt: serializer.fromJson<DateTime?>(json['resolvedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'serverId': serializer.toJson<String>(serverId),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'level': serializer.toJson<String>(level),
      'metric': serializer.toJson<String>(metric),
      'message': serializer.toJson<String>(message),
      'resolvedAt': serializer.toJson<DateTime?>(resolvedAt),
    };
  }

  AlertRecord copyWith({
    int? id,
    String? serverId,
    DateTime? timestamp,
    String? level,
    String? metric,
    String? message,
    Value<DateTime?> resolvedAt = const Value.absent(),
  }) => AlertRecord(
    id: id ?? this.id,
    serverId: serverId ?? this.serverId,
    timestamp: timestamp ?? this.timestamp,
    level: level ?? this.level,
    metric: metric ?? this.metric,
    message: message ?? this.message,
    resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
  );
  AlertRecord copyWithCompanion(AlertRecordsCompanion data) {
    return AlertRecord(
      id: data.id.present ? data.id.value : this.id,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      level: data.level.present ? data.level.value : this.level,
      metric: data.metric.present ? data.metric.value : this.metric,
      message: data.message.present ? data.message.value : this.message,
      resolvedAt: data.resolvedAt.present
          ? data.resolvedAt.value
          : this.resolvedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlertRecord(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('timestamp: $timestamp, ')
          ..write('level: $level, ')
          ..write('metric: $metric, ')
          ..write('message: $message, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, serverId, timestamp, level, metric, message, resolvedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlertRecord &&
          other.id == this.id &&
          other.serverId == this.serverId &&
          other.timestamp == this.timestamp &&
          other.level == this.level &&
          other.metric == this.metric &&
          other.message == this.message &&
          other.resolvedAt == this.resolvedAt);
}

class AlertRecordsCompanion extends UpdateCompanion<AlertRecord> {
  final Value<int> id;
  final Value<String> serverId;
  final Value<DateTime> timestamp;
  final Value<String> level;
  final Value<String> metric;
  final Value<String> message;
  final Value<DateTime?> resolvedAt;
  const AlertRecordsCompanion({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.level = const Value.absent(),
    this.metric = const Value.absent(),
    this.message = const Value.absent(),
    this.resolvedAt = const Value.absent(),
  });
  AlertRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String serverId,
    required DateTime timestamp,
    required String level,
    required String metric,
    required String message,
    this.resolvedAt = const Value.absent(),
  }) : serverId = Value(serverId),
       timestamp = Value(timestamp),
       level = Value(level),
       metric = Value(metric),
       message = Value(message);
  static Insertable<AlertRecord> custom({
    Expression<int>? id,
    Expression<String>? serverId,
    Expression<DateTime>? timestamp,
    Expression<String>? level,
    Expression<String>? metric,
    Expression<String>? message,
    Expression<DateTime>? resolvedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverId != null) 'server_id': serverId,
      if (timestamp != null) 'timestamp': timestamp,
      if (level != null) 'level': level,
      if (metric != null) 'metric': metric,
      if (message != null) 'message': message,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
    });
  }

  AlertRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? serverId,
    Value<DateTime>? timestamp,
    Value<String>? level,
    Value<String>? metric,
    Value<String>? message,
    Value<DateTime?>? resolvedAt,
  }) {
    return AlertRecordsCompanion(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      timestamp: timestamp ?? this.timestamp,
      level: level ?? this.level,
      metric: metric ?? this.metric,
      message: message ?? this.message,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (metric.present) {
      map['metric'] = Variable<String>(metric.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertRecordsCompanion(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('timestamp: $timestamp, ')
          ..write('level: $level, ')
          ..write('metric: $metric, ')
          ..write('message: $message, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ServerRecordsTable serverRecords = $ServerRecordsTable(this);
  late final $SampleRecordsTable sampleRecords = $SampleRecordsTable(this);
  late final $SettingsRecordsTable settingsRecords = $SettingsRecordsTable(
    this,
  );
  late final $SnapshotCacheRecordsTable snapshotCacheRecords =
      $SnapshotCacheRecordsTable(this);
  late final $AlertRecordsTable alertRecords = $AlertRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    serverRecords,
    sampleRecords,
    settingsRecords,
    snapshotCacheRecords,
    alertRecords,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'server_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sample_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'server_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('snapshot_cache_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'server_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('alert_records', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ServerRecordsTableCreateCompanionBuilder =
    ServerRecordsCompanion Function({
      required String id,
      required String name,
      Value<String> customName,
      required String host,
      required int port,
      Value<String> publicHost,
      Value<String> mdnsName,
      Value<String> serverVersion,
      required String fingerprintHex,
      required DateTime createdAt,
      Value<DateTime?> lastSeen,
      Value<bool> selected,
      Value<int> rowid,
    });
typedef $$ServerRecordsTableUpdateCompanionBuilder =
    ServerRecordsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> customName,
      Value<String> host,
      Value<int> port,
      Value<String> publicHost,
      Value<String> mdnsName,
      Value<String> serverVersion,
      Value<String> fingerprintHex,
      Value<DateTime> createdAt,
      Value<DateTime?> lastSeen,
      Value<bool> selected,
      Value<int> rowid,
    });

final class $$ServerRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $ServerRecordsTable, ServerRecord> {
  $$ServerRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$SampleRecordsTable, List<SampleRecord>>
  _sampleRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sampleRecords,
    aliasName: 'server_records__id__sample_records__server_id',
  );

  $$SampleRecordsTableProcessedTableManager get sampleRecordsRefs {
    final manager = $$SampleRecordsTableTableManager(
      $_db,
      $_db.sampleRecords,
    ).filter((f) => f.serverId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sampleRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $SnapshotCacheRecordsTable,
    List<SnapshotCacheRecord>
  >
  _snapshotCacheRecordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.snapshotCacheRecords,
        aliasName: 'server_records__id__snapshot_cache_records__server_id',
      );

  $$SnapshotCacheRecordsTableProcessedTableManager
  get snapshotCacheRecordsRefs {
    final manager = $$SnapshotCacheRecordsTableTableManager(
      $_db,
      $_db.snapshotCacheRecords,
    ).filter((f) => f.serverId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _snapshotCacheRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlertRecordsTable, List<AlertRecord>>
  _alertRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.alertRecords,
    aliasName: 'server_records__id__alert_records__server_id',
  );

  $$AlertRecordsTableProcessedTableManager get alertRecordsRefs {
    final manager = $$AlertRecordsTableTableManager(
      $_db,
      $_db.alertRecords,
    ).filter((f) => f.serverId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_alertRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ServerRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ServerRecordsTable> {
  $$ServerRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicHost => $composableBuilder(
    column: $table.publicHost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mdnsName => $composableBuilder(
    column: $table.mdnsName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprintHex => $composableBuilder(
    column: $table.fingerprintHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get selected => $composableBuilder(
    column: $table.selected,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sampleRecordsRefs(
    Expression<bool> Function($$SampleRecordsTableFilterComposer f) f,
  ) {
    final $$SampleRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sampleRecords,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SampleRecordsTableFilterComposer(
            $db: $db,
            $table: $db.sampleRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> snapshotCacheRecordsRefs(
    Expression<bool> Function($$SnapshotCacheRecordsTableFilterComposer f) f,
  ) {
    final $$SnapshotCacheRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.snapshotCacheRecords,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SnapshotCacheRecordsTableFilterComposer(
            $db: $db,
            $table: $db.snapshotCacheRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alertRecordsRefs(
    Expression<bool> Function($$AlertRecordsTableFilterComposer f) f,
  ) {
    final $$AlertRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertRecords,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertRecordsTableFilterComposer(
            $db: $db,
            $table: $db.alertRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServerRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ServerRecordsTable> {
  $$ServerRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicHost => $composableBuilder(
    column: $table.publicHost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mdnsName => $composableBuilder(
    column: $table.mdnsName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprintHex => $composableBuilder(
    column: $table.fingerprintHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get selected => $composableBuilder(
    column: $table.selected,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServerRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServerRecordsTable> {
  $$ServerRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get host =>
      $composableBuilder(column: $table.host, builder: (column) => column);

  GeneratedColumn<int> get port =>
      $composableBuilder(column: $table.port, builder: (column) => column);

  GeneratedColumn<String> get publicHost => $composableBuilder(
    column: $table.publicHost,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mdnsName =>
      $composableBuilder(column: $table.mdnsName, builder: (column) => column);

  GeneratedColumn<String> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fingerprintHex => $composableBuilder(
    column: $table.fingerprintHex,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSeen =>
      $composableBuilder(column: $table.lastSeen, builder: (column) => column);

  GeneratedColumn<bool> get selected =>
      $composableBuilder(column: $table.selected, builder: (column) => column);

  Expression<T> sampleRecordsRefs<T extends Object>(
    Expression<T> Function($$SampleRecordsTableAnnotationComposer a) f,
  ) {
    final $$SampleRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sampleRecords,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SampleRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.sampleRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> snapshotCacheRecordsRefs<T extends Object>(
    Expression<T> Function($$SnapshotCacheRecordsTableAnnotationComposer a) f,
  ) {
    final $$SnapshotCacheRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.snapshotCacheRecords,
          getReferencedColumn: (t) => t.serverId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SnapshotCacheRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.snapshotCacheRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> alertRecordsRefs<T extends Object>(
    Expression<T> Function($$AlertRecordsTableAnnotationComposer a) f,
  ) {
    final $$AlertRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertRecords,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.alertRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServerRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServerRecordsTable,
          ServerRecord,
          $$ServerRecordsTableFilterComposer,
          $$ServerRecordsTableOrderingComposer,
          $$ServerRecordsTableAnnotationComposer,
          $$ServerRecordsTableCreateCompanionBuilder,
          $$ServerRecordsTableUpdateCompanionBuilder,
          (ServerRecord, $$ServerRecordsTableReferences),
          ServerRecord,
          PrefetchHooks Function({
            bool sampleRecordsRefs,
            bool snapshotCacheRecordsRefs,
            bool alertRecordsRefs,
          })
        > {
  $$ServerRecordsTableTableManager(_$AppDatabase db, $ServerRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServerRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServerRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServerRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> customName = const Value.absent(),
                Value<String> host = const Value.absent(),
                Value<int> port = const Value.absent(),
                Value<String> publicHost = const Value.absent(),
                Value<String> mdnsName = const Value.absent(),
                Value<String> serverVersion = const Value.absent(),
                Value<String> fingerprintHex = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastSeen = const Value.absent(),
                Value<bool> selected = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServerRecordsCompanion(
                id: id,
                name: name,
                customName: customName,
                host: host,
                port: port,
                publicHost: publicHost,
                mdnsName: mdnsName,
                serverVersion: serverVersion,
                fingerprintHex: fingerprintHex,
                createdAt: createdAt,
                lastSeen: lastSeen,
                selected: selected,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> customName = const Value.absent(),
                required String host,
                required int port,
                Value<String> publicHost = const Value.absent(),
                Value<String> mdnsName = const Value.absent(),
                Value<String> serverVersion = const Value.absent(),
                required String fingerprintHex,
                required DateTime createdAt,
                Value<DateTime?> lastSeen = const Value.absent(),
                Value<bool> selected = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServerRecordsCompanion.insert(
                id: id,
                name: name,
                customName: customName,
                host: host,
                port: port,
                publicHost: publicHost,
                mdnsName: mdnsName,
                serverVersion: serverVersion,
                fingerprintHex: fingerprintHex,
                createdAt: createdAt,
                lastSeen: lastSeen,
                selected: selected,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServerRecordsTable, ServerRecord>(table),
                  $$ServerRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sampleRecordsRefs = false,
                snapshotCacheRecordsRefs = false,
                alertRecordsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sampleRecordsRefs) db.sampleRecords,
                    if (snapshotCacheRecordsRefs) db.snapshotCacheRecords,
                    if (alertRecordsRefs) db.alertRecords,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sampleRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          ServerRecord,
                          $ServerRecordsTable,
                          SampleRecord,
                          $SampleRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServerRecordsTableReferences
                              ._sampleRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServerRecordsTableReferences(
                                db,
                                table,
                                p0,
                              ).sampleRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'server_id',
                          typedResults: items,
                        ),
                      if (snapshotCacheRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          ServerRecord,
                          $ServerRecordsTable,
                          SnapshotCacheRecord,
                          $SnapshotCacheRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServerRecordsTableReferences
                              ._snapshotCacheRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServerRecordsTableReferences(
                                db,
                                table,
                                p0,
                              ).snapshotCacheRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'server_id',
                          typedResults: items,
                        ),
                      if (alertRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          ServerRecord,
                          $ServerRecordsTable,
                          AlertRecord,
                          $AlertRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServerRecordsTableReferences
                              ._alertRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServerRecordsTableReferences(
                                db,
                                table,
                                p0,
                              ).alertRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'server_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ServerRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServerRecordsTable,
      ServerRecord,
      $$ServerRecordsTableFilterComposer,
      $$ServerRecordsTableOrderingComposer,
      $$ServerRecordsTableAnnotationComposer,
      $$ServerRecordsTableCreateCompanionBuilder,
      $$ServerRecordsTableUpdateCompanionBuilder,
      (ServerRecord, $$ServerRecordsTableReferences),
      ServerRecord,
      PrefetchHooks Function({
        bool sampleRecordsRefs,
        bool snapshotCacheRecordsRefs,
        bool alertRecordsRefs,
      })
    >;
typedef $$SampleRecordsTableCreateCompanionBuilder =
    SampleRecordsCompanion Function({
      Value<int> id,
      required String serverId,
      required DateTime timestamp,
      required double cpuPercent,
      required double memPercent,
      Value<double> swapPercent,
      required double diskPercent,
      required double netRxPerSec,
      required double netTxPerSec,
      Value<double?> gpuPercent,
      Value<double?> gpuTempC,
      required String status,
    });
typedef $$SampleRecordsTableUpdateCompanionBuilder =
    SampleRecordsCompanion Function({
      Value<int> id,
      Value<String> serverId,
      Value<DateTime> timestamp,
      Value<double> cpuPercent,
      Value<double> memPercent,
      Value<double> swapPercent,
      Value<double> diskPercent,
      Value<double> netRxPerSec,
      Value<double> netTxPerSec,
      Value<double?> gpuPercent,
      Value<double?> gpuTempC,
      Value<String> status,
    });

final class $$SampleRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $SampleRecordsTable, SampleRecord> {
  $$SampleRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ServerRecordsTable _serverIdTable(_$AppDatabase db) => db
      .serverRecords
      .createAlias('sample_records__server_id__server_records__id');

  $$ServerRecordsTableProcessedTableManager get serverId {
    final $_column = $_itemColumn<String>('server_id')!;

    final manager = $$ServerRecordsTableTableManager(
      $_db,
      $_db.serverRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SampleRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SampleRecordsTable> {
  $$SampleRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cpuPercent => $composableBuilder(
    column: $table.cpuPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get memPercent => $composableBuilder(
    column: $table.memPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get swapPercent => $composableBuilder(
    column: $table.swapPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get diskPercent => $composableBuilder(
    column: $table.diskPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get netRxPerSec => $composableBuilder(
    column: $table.netRxPerSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get netTxPerSec => $composableBuilder(
    column: $table.netTxPerSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpuPercent => $composableBuilder(
    column: $table.gpuPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpuTempC => $composableBuilder(
    column: $table.gpuTempC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  $$ServerRecordsTableFilterComposer get serverId {
    final $$ServerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.serverRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.serverRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SampleRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SampleRecordsTable> {
  $$SampleRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cpuPercent => $composableBuilder(
    column: $table.cpuPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get memPercent => $composableBuilder(
    column: $table.memPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get swapPercent => $composableBuilder(
    column: $table.swapPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get diskPercent => $composableBuilder(
    column: $table.diskPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get netRxPerSec => $composableBuilder(
    column: $table.netRxPerSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get netTxPerSec => $composableBuilder(
    column: $table.netTxPerSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpuPercent => $composableBuilder(
    column: $table.gpuPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpuTempC => $composableBuilder(
    column: $table.gpuTempC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServerRecordsTableOrderingComposer get serverId {
    final $$ServerRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.serverRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServerRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.serverRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SampleRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SampleRecordsTable> {
  $$SampleRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<double> get cpuPercent => $composableBuilder(
    column: $table.cpuPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get memPercent => $composableBuilder(
    column: $table.memPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get swapPercent => $composableBuilder(
    column: $table.swapPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get diskPercent => $composableBuilder(
    column: $table.diskPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get netRxPerSec => $composableBuilder(
    column: $table.netRxPerSec,
    builder: (column) => column,
  );

  GeneratedColumn<double> get netTxPerSec => $composableBuilder(
    column: $table.netTxPerSec,
    builder: (column) => column,
  );

  GeneratedColumn<double> get gpuPercent => $composableBuilder(
    column: $table.gpuPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get gpuTempC =>
      $composableBuilder(column: $table.gpuTempC, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  $$ServerRecordsTableAnnotationComposer get serverId {
    final $$ServerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.serverRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.serverRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SampleRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SampleRecordsTable,
          SampleRecord,
          $$SampleRecordsTableFilterComposer,
          $$SampleRecordsTableOrderingComposer,
          $$SampleRecordsTableAnnotationComposer,
          $$SampleRecordsTableCreateCompanionBuilder,
          $$SampleRecordsTableUpdateCompanionBuilder,
          (SampleRecord, $$SampleRecordsTableReferences),
          SampleRecord,
          PrefetchHooks Function({bool serverId})
        > {
  $$SampleRecordsTableTableManager(_$AppDatabase db, $SampleRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SampleRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SampleRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SampleRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> serverId = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<double> cpuPercent = const Value.absent(),
                Value<double> memPercent = const Value.absent(),
                Value<double> swapPercent = const Value.absent(),
                Value<double> diskPercent = const Value.absent(),
                Value<double> netRxPerSec = const Value.absent(),
                Value<double> netTxPerSec = const Value.absent(),
                Value<double?> gpuPercent = const Value.absent(),
                Value<double?> gpuTempC = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => SampleRecordsCompanion(
                id: id,
                serverId: serverId,
                timestamp: timestamp,
                cpuPercent: cpuPercent,
                memPercent: memPercent,
                swapPercent: swapPercent,
                diskPercent: diskPercent,
                netRxPerSec: netRxPerSec,
                netTxPerSec: netTxPerSec,
                gpuPercent: gpuPercent,
                gpuTempC: gpuTempC,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String serverId,
                required DateTime timestamp,
                required double cpuPercent,
                required double memPercent,
                Value<double> swapPercent = const Value.absent(),
                required double diskPercent,
                required double netRxPerSec,
                required double netTxPerSec,
                Value<double?> gpuPercent = const Value.absent(),
                Value<double?> gpuTempC = const Value.absent(),
                required String status,
              }) => SampleRecordsCompanion.insert(
                id: id,
                serverId: serverId,
                timestamp: timestamp,
                cpuPercent: cpuPercent,
                memPercent: memPercent,
                swapPercent: swapPercent,
                diskPercent: diskPercent,
                netRxPerSec: netRxPerSec,
                netTxPerSec: netTxPerSec,
                gpuPercent: gpuPercent,
                gpuTempC: gpuTempC,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SampleRecordsTable, SampleRecord>(table),
                  $$SampleRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({serverId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (serverId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.serverId,
                        referencedTable: $$SampleRecordsTableReferences
                            ._serverIdTable(db),
                        referencedColumn: $$SampleRecordsTableReferences
                            ._serverIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SampleRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SampleRecordsTable,
      SampleRecord,
      $$SampleRecordsTableFilterComposer,
      $$SampleRecordsTableOrderingComposer,
      $$SampleRecordsTableAnnotationComposer,
      $$SampleRecordsTableCreateCompanionBuilder,
      $$SampleRecordsTableUpdateCompanionBuilder,
      (SampleRecord, $$SampleRecordsTableReferences),
      SampleRecord,
      PrefetchHooks Function({bool serverId})
    >;
typedef $$SettingsRecordsTableCreateCompanionBuilder =
    SettingsRecordsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsRecordsTableUpdateCompanionBuilder =
    SettingsRecordsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsRecordsTable> {
  $$SettingsRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsRecordsTable> {
  $$SettingsRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsRecordsTable> {
  $$SettingsRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsRecordsTable,
          SettingsRecord,
          $$SettingsRecordsTableFilterComposer,
          $$SettingsRecordsTableOrderingComposer,
          $$SettingsRecordsTableAnnotationComposer,
          $$SettingsRecordsTableCreateCompanionBuilder,
          $$SettingsRecordsTableUpdateCompanionBuilder,
          (
            SettingsRecord,
            BaseReferences<
              _$AppDatabase,
              $SettingsRecordsTable,
              SettingsRecord
            >,
          ),
          SettingsRecord,
          PrefetchHooks Function()
        > {
  $$SettingsRecordsTableTableManager(
    _$AppDatabase db,
    $SettingsRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsRecordsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsRecordsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsRecordsTable, SettingsRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SettingsRecordsTable,
                    SettingsRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsRecordsTable,
      SettingsRecord,
      $$SettingsRecordsTableFilterComposer,
      $$SettingsRecordsTableOrderingComposer,
      $$SettingsRecordsTableAnnotationComposer,
      $$SettingsRecordsTableCreateCompanionBuilder,
      $$SettingsRecordsTableUpdateCompanionBuilder,
      (
        SettingsRecord,
        BaseReferences<_$AppDatabase, $SettingsRecordsTable, SettingsRecord>,
      ),
      SettingsRecord,
      PrefetchHooks Function()
    >;
typedef $$SnapshotCacheRecordsTableCreateCompanionBuilder =
    SnapshotCacheRecordsCompanion Function({
      required String serverId,
      required String json,
      required DateTime savedAt,
      Value<int> rowid,
    });
typedef $$SnapshotCacheRecordsTableUpdateCompanionBuilder =
    SnapshotCacheRecordsCompanion Function({
      Value<String> serverId,
      Value<String> json,
      Value<DateTime> savedAt,
      Value<int> rowid,
    });

final class $$SnapshotCacheRecordsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SnapshotCacheRecordsTable,
          SnapshotCacheRecord
        > {
  $$SnapshotCacheRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ServerRecordsTable _serverIdTable(_$AppDatabase db) => db
      .serverRecords
      .createAlias('snapshot_cache_records__server_id__server_records__id');

  $$ServerRecordsTableProcessedTableManager get serverId {
    final $_column = $_itemColumn<String>('server_id')!;

    final manager = $$ServerRecordsTableTableManager(
      $_db,
      $_db.serverRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SnapshotCacheRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SnapshotCacheRecordsTable> {
  $$SnapshotCacheRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ServerRecordsTableFilterComposer get serverId {
    final $$ServerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.serverRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.serverRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SnapshotCacheRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SnapshotCacheRecordsTable> {
  $$SnapshotCacheRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServerRecordsTableOrderingComposer get serverId {
    final $$ServerRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.serverRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServerRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.serverRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SnapshotCacheRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SnapshotCacheRecordsTable> {
  $$SnapshotCacheRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  $$ServerRecordsTableAnnotationComposer get serverId {
    final $$ServerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.serverRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.serverRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SnapshotCacheRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SnapshotCacheRecordsTable,
          SnapshotCacheRecord,
          $$SnapshotCacheRecordsTableFilterComposer,
          $$SnapshotCacheRecordsTableOrderingComposer,
          $$SnapshotCacheRecordsTableAnnotationComposer,
          $$SnapshotCacheRecordsTableCreateCompanionBuilder,
          $$SnapshotCacheRecordsTableUpdateCompanionBuilder,
          (SnapshotCacheRecord, $$SnapshotCacheRecordsTableReferences),
          SnapshotCacheRecord,
          PrefetchHooks Function({bool serverId})
        > {
  $$SnapshotCacheRecordsTableTableManager(
    _$AppDatabase db,
    $SnapshotCacheRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SnapshotCacheRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SnapshotCacheRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SnapshotCacheRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> serverId = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SnapshotCacheRecordsCompanion(
                serverId: serverId,
                json: json,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String serverId,
                required String json,
                required DateTime savedAt,
                Value<int> rowid = const Value.absent(),
              }) => SnapshotCacheRecordsCompanion.insert(
                serverId: serverId,
                json: json,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SnapshotCacheRecordsTable, SnapshotCacheRecord>(
                    table,
                  ),
                  $$SnapshotCacheRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({serverId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (serverId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.serverId,
                        referencedTable: $$SnapshotCacheRecordsTableReferences
                            ._serverIdTable(db),
                        referencedColumn: $$SnapshotCacheRecordsTableReferences
                            ._serverIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SnapshotCacheRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SnapshotCacheRecordsTable,
      SnapshotCacheRecord,
      $$SnapshotCacheRecordsTableFilterComposer,
      $$SnapshotCacheRecordsTableOrderingComposer,
      $$SnapshotCacheRecordsTableAnnotationComposer,
      $$SnapshotCacheRecordsTableCreateCompanionBuilder,
      $$SnapshotCacheRecordsTableUpdateCompanionBuilder,
      (SnapshotCacheRecord, $$SnapshotCacheRecordsTableReferences),
      SnapshotCacheRecord,
      PrefetchHooks Function({bool serverId})
    >;
typedef $$AlertRecordsTableCreateCompanionBuilder =
    AlertRecordsCompanion Function({
      Value<int> id,
      required String serverId,
      required DateTime timestamp,
      required String level,
      required String metric,
      required String message,
      Value<DateTime?> resolvedAt,
    });
typedef $$AlertRecordsTableUpdateCompanionBuilder =
    AlertRecordsCompanion Function({
      Value<int> id,
      Value<String> serverId,
      Value<DateTime> timestamp,
      Value<String> level,
      Value<String> metric,
      Value<String> message,
      Value<DateTime?> resolvedAt,
    });

final class $$AlertRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $AlertRecordsTable, AlertRecord> {
  $$AlertRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ServerRecordsTable _serverIdTable(_$AppDatabase db) => db
      .serverRecords
      .createAlias('alert_records__server_id__server_records__id');

  $$ServerRecordsTableProcessedTableManager get serverId {
    final $_column = $_itemColumn<String>('server_id')!;

    final manager = $$ServerRecordsTableTableManager(
      $_db,
      $_db.serverRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlertRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AlertRecordsTable> {
  $$AlertRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ServerRecordsTableFilterComposer get serverId {
    final $$ServerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.serverRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.serverRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertRecordsTable> {
  $$AlertRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServerRecordsTableOrderingComposer get serverId {
    final $$ServerRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.serverRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServerRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.serverRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertRecordsTable> {
  $$AlertRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get metric =>
      $composableBuilder(column: $table.metric, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => column,
  );

  $$ServerRecordsTableAnnotationComposer get serverId {
    final $$ServerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.serverRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.serverRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertRecordsTable,
          AlertRecord,
          $$AlertRecordsTableFilterComposer,
          $$AlertRecordsTableOrderingComposer,
          $$AlertRecordsTableAnnotationComposer,
          $$AlertRecordsTableCreateCompanionBuilder,
          $$AlertRecordsTableUpdateCompanionBuilder,
          (AlertRecord, $$AlertRecordsTableReferences),
          AlertRecord,
          PrefetchHooks Function({bool serverId})
        > {
  $$AlertRecordsTableTableManager(_$AppDatabase db, $AlertRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlertRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> serverId = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> metric = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
              }) => AlertRecordsCompanion(
                id: id,
                serverId: serverId,
                timestamp: timestamp,
                level: level,
                metric: metric,
                message: message,
                resolvedAt: resolvedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String serverId,
                required DateTime timestamp,
                required String level,
                required String metric,
                required String message,
                Value<DateTime?> resolvedAt = const Value.absent(),
              }) => AlertRecordsCompanion.insert(
                id: id,
                serverId: serverId,
                timestamp: timestamp,
                level: level,
                metric: metric,
                message: message,
                resolvedAt: resolvedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlertRecordsTable, AlertRecord>(table),
                  $$AlertRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({serverId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (serverId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.serverId,
                        referencedTable: $$AlertRecordsTableReferences
                            ._serverIdTable(db),
                        referencedColumn: $$AlertRecordsTableReferences
                            ._serverIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AlertRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertRecordsTable,
      AlertRecord,
      $$AlertRecordsTableFilterComposer,
      $$AlertRecordsTableOrderingComposer,
      $$AlertRecordsTableAnnotationComposer,
      $$AlertRecordsTableCreateCompanionBuilder,
      $$AlertRecordsTableUpdateCompanionBuilder,
      (AlertRecord, $$AlertRecordsTableReferences),
      AlertRecord,
      PrefetchHooks Function({bool serverId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ServerRecordsTableTableManager get serverRecords =>
      $$ServerRecordsTableTableManager(_db, _db.serverRecords);
  $$SampleRecordsTableTableManager get sampleRecords =>
      $$SampleRecordsTableTableManager(_db, _db.sampleRecords);
  $$SettingsRecordsTableTableManager get settingsRecords =>
      $$SettingsRecordsTableTableManager(_db, _db.settingsRecords);
  $$SnapshotCacheRecordsTableTableManager get snapshotCacheRecords =>
      $$SnapshotCacheRecordsTableTableManager(_db, _db.snapshotCacheRecords);
  $$AlertRecordsTableTableManager get alertRecords =>
      $$AlertRecordsTableTableManager(_db, _db.alertRecords);
}
