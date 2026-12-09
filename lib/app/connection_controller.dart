import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/agent_info.dart';
import '../core/models/server_profile.dart';
import '../core/models/snapshot.dart';
import '../core/network/agent_client.dart';
import '../core/network/pinned_http_client.dart';
import '../core/pairing/pairing_payload.dart';
import 'providers.dart';

class _Endpoint {
  const _Endpoint(this.host, this.port);

  final String host;
  final int port;
}

sealed class ConnectionState {
  const ConnectionState();
}

final class ConnectionIdle extends ConnectionState {
  const ConnectionIdle();
}

final class ConnectionConnecting extends ConnectionState {
  const ConnectionConnecting({required this.host, required this.port});

  final String host;
  final int port;
}

final class ConnectionConnected extends ConnectionState {
  const ConnectionConnected({
    required this.server,
    required this.info,
    required this.snapshot,
    required this.host,
    required this.port,
    this.reconnecting = false,
  });

  final ServerProfile server;
  final AgentInfo info;
  final Snapshot snapshot;
  final String host;
  final int port;
  final bool reconnecting;
}

final class ConnectionOffline extends ConnectionState {
  const ConnectionOffline({
    required this.server,
    required this.snapshot,
    required this.host,
    required this.port,
    required this.savedAt,
    this.cause,
  });

  final ServerProfile server;
  final Snapshot snapshot;
  final String host;
  final int port;
  final DateTime savedAt;
  final Object? cause;
}

final class ConnectionError extends ConnectionState {
  const ConnectionError({
    required this.message,
    this.cause,
    this.host,
    this.port,
  });

  final String message;
  final Object? cause;
  final String? host;
  final int? port;
}

class ConnectionController extends Notifier<ConnectionState> {
  AgentClient? _client;
  PairingPayload? _lastPayload;
  ServerProfile? _lastServer;
  StreamSubscription<Snapshot>? _subscription;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  bool _manualDisconnect = false;
  bool _paused = false;
  DateTime? _lastSampleAt;
  DateTime? _lastPruneAt;
  DateTime? _lastCacheAt;

  @override
  ConnectionState build() {
    ref.onDispose(() {
      _cancelStream();
      _client?.close();
      _client = null;
    });
    return const ConnectionIdle();
  }

  Future<void> connect(PairingPayload payload) async {
    _lastPayload = payload;
    _lastServer = null;
    _manualDisconnect = false;
    _paused = false;
    _resetConnection();

    state = ConnectionConnecting(host: payload.host, port: payload.port);
    final candidates = <_Endpoint>[];

    if (payload.serverId.isNotEmpty) {
      final endpoint = await ref
          .read(mdnsDiscoveryProvider)
          .discover(payload.serverId);
      if (endpoint != null) {
        candidates.add(_Endpoint(endpoint.host, endpoint.port));
      }
    }
    candidates.add(_Endpoint(payload.host, payload.port));

    final publicHost = payload.hostType == 0 || payload.hostType == 1
        ? payload.host
        : '';
    final mdnsName = payload.hostType == 3 ? payload.host : '';
    await _connectCandidates(
      serverId: payload.serverId,
      candidates: _dedupe(candidates),
      token: payload.tokenBase64Url,
      fingerprint: Uint8List.fromList(payload.fingerprint),
      fingerprintHex: payload.fingerprintHex,
      publicHost: publicHost,
      mdnsName: mdnsName,
      fallbackName: payload.host,
    );
  }

  Future<void> connectToServer(ServerProfile server) async {
    _lastPayload = null;
    _lastServer = server;
    _manualDisconnect = false;
    _paused = false;
    _resetConnection();

    state = ConnectionConnecting(host: server.host, port: server.port);
    final candidates = <_Endpoint>[];

    if (server.id.isNotEmpty) {
      final endpoint = await ref
          .read(mdnsDiscoveryProvider)
          .discover(server.id);
      if (endpoint != null) {
        candidates.add(_Endpoint(endpoint.host, endpoint.port));
      }
    }
    if (server.host.isNotEmpty) {
      candidates.add(_Endpoint(server.host, server.port));
    }
    if (server.publicHost.isNotEmpty) {
      candidates.add(_Endpoint(server.publicHost, server.port));
    }
    if (candidates.isEmpty) {
      state = const ConnectionError(
        message: 'У сервера не сохранён адрес. Спарьте устройство заново.',
      );
      return;
    }

    final token = await ref
        .read(serverRepositoryProvider)
        .tokenForServer(server.id);
    if (token == null || token.isEmpty) {
      state = const ConnectionError(
        message: 'Токен не найден. Спарьте устройство заново.',
      );
      return;
    }

    final Uint8List fingerprint;
    try {
      fingerprint = Uint8List.fromList(
        fingerprintFromHex(server.fingerprintHex),
      );
    } on FormatException catch (error) {
      state = ConnectionError(
        message: 'Некорректный fingerprint сервера',
        cause: error,
      );
      return;
    }

    await _connectCandidates(
      serverId: server.id,
      candidates: _dedupe(candidates),
      token: token,
      fingerprint: fingerprint,
      fingerprintHex: server.fingerprintHex,
      publicHost: server.publicHost,
      mdnsName: server.mdnsName,
      fallbackName: server.name,
    );
  }

  /// Reconnects to a manually entered address, reusing the token and pinned
  /// fingerprint from the last pairing attempt or saved server.
  Future<void> retryWithHost(String host, int port) async {
    final trimmed = host.trim();
    if (trimmed.isEmpty || port <= 0 || port > 65535) {
      state = const ConnectionError(message: 'Некорректный адрес сервера');
      return;
    }

    _manualDisconnect = false;
    _paused = false;
    _resetConnection();
    state = ConnectionConnecting(host: trimmed, port: port);

    final payload = _lastPayload;
    if (payload != null) {
      final publicHost = payload.hostType == 0 || payload.hostType == 1
          ? payload.host
          : '';
      final mdnsName = payload.hostType == 3 ? payload.host : '';
      await _connectCandidates(
        serverId: payload.serverId,
        candidates: [_Endpoint(trimmed, port)],
        token: payload.tokenBase64Url,
        fingerprint: Uint8List.fromList(payload.fingerprint),
        fingerprintHex: payload.fingerprintHex,
        publicHost: publicHost,
        mdnsName: mdnsName,
        fallbackName: payload.host,
      );
      return;
    }

    final server = _lastServer;
    if (server == null) {
      state = const ConnectionError(
        message: 'Нет данных для подключения. Спарьте устройство заново.',
      );
      return;
    }

    final token = await ref
        .read(serverRepositoryProvider)
        .tokenForServer(server.id);
    if (token == null || token.isEmpty) {
      state = const ConnectionError(
        message: 'Токен не найден. Спарьте устройство заново.',
      );
      return;
    }

    final Uint8List fingerprint;
    try {
      fingerprint = Uint8List.fromList(
        fingerprintFromHex(server.fingerprintHex),
      );
    } on FormatException catch (error) {
      state = ConnectionError(
        message: 'Некорректный fingerprint сервера',
        cause: error,
      );
      return;
    }

    await _connectCandidates(
      serverId: server.id,
      candidates: [_Endpoint(trimmed, port)],
      token: token,
      fingerprint: fingerprint,
      fingerprintHex: server.fingerprintHex,
      publicHost: server.publicHost,
      mdnsName: server.mdnsName,
      fallbackName: server.name,
    );
  }

  Future<void> _connectCandidates({
    required String serverId,
    required List<_Endpoint> candidates,
    required String token,
    required Uint8List fingerprint,
    required String fingerprintHex,
    required String publicHost,
    required String mdnsName,
    required String fallbackName,
  }) async {
    Object? lastError;
    _Endpoint? lastCandidate;
    for (final candidate in candidates) {
      lastCandidate = candidate;
      state = ConnectionConnecting(host: candidate.host, port: candidate.port);
      try {
        await _establish(
          serverId: serverId,
          host: candidate.host,
          port: candidate.port,
          token: token,
          fingerprint: fingerprint,
          fingerprintHex: fingerprintHex,
          publicHost: publicHost,
          mdnsName: mdnsName,
          fallbackName: fallbackName,
          throwOnError: true,
        );
        return;
      } catch (error) {
        lastError = error;
      }
    }

    final server = _lastServer;
    if (server != null) {
      final cached = await ref
          .read(serverRepositoryProvider)
          .cachedSnapshot(server.id);
      if (cached != null) {
        state = ConnectionOffline(
          server: server,
          snapshot: cached.snapshot,
          host: lastCandidate?.host ?? server.host,
          port: lastCandidate?.port ?? server.port,
          savedAt: cached.savedAt,
          cause: lastError,
        );
        return;
      }
    }

    state = ConnectionError(
      message: _messageFor(lastError ?? Exception('Нет доступных адресов')),
      cause: lastError,
      host: lastCandidate?.host,
      port: lastCandidate?.port,
    );
  }

  List<_Endpoint> _dedupe(List<_Endpoint> candidates) {
    final seen = <String>{};
    final result = <_Endpoint>[];
    for (final candidate in candidates) {
      if (candidate.host.isEmpty) continue;
      final key = '${candidate.host}:${candidate.port}';
      if (seen.add(key)) result.add(candidate);
    }
    return result;
  }

  Future<void> _establish({
    required String serverId,
    required String host,
    required int port,
    required String token,
    required Uint8List fingerprint,
    required String fingerprintHex,
    required String publicHost,
    required String mdnsName,
    required String fallbackName,
    bool throwOnError = false,
  }) async {
    try {
      final pinned = PinnedHttpClient(fingerprint);
      final client = AgentClient(
        pinned: pinned,
        host: host,
        port: port,
        token: token,
      );
      _client = client;

      final info = await client.info();
      if (serverId.isNotEmpty &&
          info.server.id.isNotEmpty &&
          info.server.id != serverId) {
        throw const AgentProtocolException(
          'Сервер вернул другой server ID — возможно, QR устарел',
        );
      }

      final snapshot = await client.metrics();
      final id = serverId.isNotEmpty ? serverId : info.server.id;
      if (id.isEmpty) {
        throw const AgentProtocolException('Сервер не сообщил server ID');
      }

      final effectiveMdns = info.network.mdnsName.isNotEmpty
          ? info.network.mdnsName
          : mdnsName;

      final repository = ref.read(serverRepositoryProvider);
      await repository.saveServer(
        id: id,
        name: info.server.name.isEmpty ? fallbackName : info.server.name,
        host: host,
        port: port,
        publicHost: publicHost,
        mdnsName: effectiveMdns,
        fingerprintHex: fingerprintHex,
        serverVersion: info.server.version,
        token: token,
      );
      await repository.selectServer(id);
      await repository.saveSample(snapshot);
      await repository.saveSnapshotCache(id, snapshot);
      await repository.syncAlerts(id, snapshot.alerts, snapshot.timestamp);

      final profile = await repository.selectedServer();
      if (profile == null) {
        throw const AgentProtocolException('Не удалось сохранить сервер');
      }

      _lastServer = profile;
      _lastSampleAt = DateTime.now();
      _reconnectAttempt = 0;
      state = ConnectionConnected(
        server: profile,
        info: info,
        snapshot: snapshot,
        host: host,
        port: port,
      );
      _startStream();
    } catch (error) {
      _resetConnection();
      if (throwOnError) rethrow;
      state = ConnectionError(message: _messageFor(error), cause: error);
    }
  }

  void _startStream() {
    final client = _client;
    final current = state;
    if (client == null || current is! ConnectionConnected) return;
    if (_paused || _manualDisconnect) return;

    _subscription?.cancel();
    _subscription = client.stream().listen(
      (snapshot) {
        _reconnectAttempt = 0;
        _onSnapshot(snapshot);
      },
      onError: (Object error, StackTrace stack) {
        _scheduleReconnect(error);
      },
      onDone: () {
        _scheduleReconnect(null);
      },
      cancelOnError: true,
    );
  }

  void _onSnapshot(Snapshot snapshot) {
    final current = state;
    if (current is! ConnectionConnected) return;

    state = ConnectionConnected(
      server: current.server,
      info: current.info,
      snapshot: snapshot,
      host: current.host,
      port: current.port,
    );

    final now = DateTime.now();
    if (_lastSampleAt == null ||
        now.difference(_lastSampleAt!) >= const Duration(seconds: 10)) {
      _lastSampleAt = now;
      unawaited(_persistSample(snapshot));
    }
    unawaited(_cacheSnapshotThrottled(snapshot));
    unawaited(_persistAlerts(snapshot));
  }

  Future<void> _persistAlerts(Snapshot snapshot) async {
    final serverId = snapshot.server.id.isNotEmpty
        ? snapshot.server.id
        : _lastServer?.id;
    if (serverId == null || serverId.isEmpty) return;
    try {
      await ref
          .read(serverRepositoryProvider)
          .syncAlerts(serverId, snapshot.alerts, snapshot.timestamp);
    } catch (_) {
      // Alert history is best-effort.
    }
  }

  Future<void> _cacheSnapshotThrottled(Snapshot snapshot) async {
    final server = _lastServer;
    if (server == null) return;
    final now = DateTime.now();
    if (_lastCacheAt != null &&
        now.difference(_lastCacheAt!) < const Duration(seconds: 30)) {
      return;
    }
    _lastCacheAt = now;
    try {
      await ref
          .read(serverRepositoryProvider)
          .saveSnapshotCache(server.id, snapshot);
    } catch (_) {
      // Offline cache is best-effort.
    }
  }

  Future<void> _persistSample(Snapshot snapshot) async {
    try {
      final repository = ref.read(serverRepositoryProvider);
      await repository.saveSample(snapshot);

      final now = DateTime.now();
      if (_lastPruneAt == null ||
          now.difference(_lastPruneAt!) >= const Duration(hours: 6)) {
        _lastPruneAt = now;
        await repository.pruneSamplesBefore(
          now.toUtc().subtract(const Duration(days: 30)),
        );
      }
    } catch (_) {
      // History is best-effort; live UI must not fail because of storage.
    }
  }

  void _scheduleReconnect(Object? error) {
    if (_manualDisconnect || _paused) return;
    final current = state;
    if (current is! ConnectionConnected) return;
    if (_reconnectTimer?.isActive ?? false) return;

    _subscription = null;
    _reconnectTimer?.cancel();

    if (_reconnectAttempt >= 6) {
      unawaited(_goOffline(current, error));
      return;
    }

    const delays = [1, 2, 4, 8, 16, 30];
    final delay = delays[_reconnectAttempt.clamp(0, delays.length - 1).toInt()];
    _reconnectAttempt++;

    state = ConnectionConnected(
      server: current.server,
      info: current.info,
      snapshot: current.snapshot,
      host: current.host,
      port: current.port,
      reconnecting: true,
    );

    _reconnectTimer = Timer(Duration(seconds: delay), () {
      if (_manualDisconnect || _paused) return;
      _startStream();
    });
  }

  /// Accepts a new certificate fingerprint after the user explicitly confirms
  /// that the server was reinstalled or its certificate was rotated.
  Future<void> trustNewFingerprint(String fingerprintHex) async {
    final server = _lastServer;
    if (server == null) {
      state = const ConnectionError(
        message: 'Спарьте устройство заново, чтобы принять новый сертификат.',
      );
      return;
    }

    final repository = ref.read(serverRepositoryProvider);
    await repository.updateFingerprint(server.id, fingerprintHex);
    final servers = await repository.listServers();
    ServerProfile? updated;
    for (final item in servers) {
      if (item.id == server.id) {
        updated = item;
        break;
      }
    }
    if (updated == null) {
      state = const ConnectionError(
        message: 'Не удалось обновить сертификат сервера.',
      );
      return;
    }
    _lastServer = updated;
    await connectToServer(updated);
  }

  Future<void> _goOffline(ConnectionConnected current, Object? error) async {
    try {
      await ref
          .read(serverRepositoryProvider)
          .saveSnapshotCache(current.server.id, current.snapshot);
    } catch (_) {
      // Offline cache is best-effort.
    }
    if (state is! ConnectionConnected) return;
    _resetConnection();
    state = ConnectionOffline(
      server: current.server,
      snapshot: current.snapshot,
      host: current.host,
      port: current.port,
      savedAt: DateTime.now(),
      cause: error,
    );
  }

  Future<void> retry() async {
    final payload = _lastPayload;
    if (payload != null) {
      await connect(payload);
      return;
    }
    final server =
        _lastServer ??
        switch (state) {
          ConnectionOffline(:final server) => server,
          _ => null,
        };
    if (server != null) {
      await connectToServer(server);
    }
  }

  Future<String> dockerLogs(String containerId, {int tail = 200}) {
    final client = _client;
    if (client == null) {
      throw const AgentException('Нет активного подключения');
    }
    return client.dockerLogs(containerId, tail: tail);
  }

  Future<void> dockerAction(String containerId, String action) {
    final client = _client;
    if (client == null) {
      throw const AgentException('Нет активного подключения');
    }
    return client.dockerAction(containerId, action);
  }

  Future<void> serviceAction(String name, String action) {
    final client = _client;
    if (client == null) {
      throw const AgentException('Нет активного подключения');
    }
    return client.serviceAction(name, action);
  }

  Future<String> serviceLogs(String name, {int lines = 200}) {
    final client = _client;
    if (client == null) {
      throw const AgentException('Нет активного подключения');
    }
    return client.serviceLogs(name, lines: lines);
  }

  Future<void> refresh() async {
    final client = _client;
    final current = state;
    if (client == null || current is! ConnectionConnected) return;

    try {
      final snapshot = await client.metrics();
      final repository = ref.read(serverRepositoryProvider);
      await repository.saveSample(snapshot);
      await repository.saveSnapshotCache(current.server.id, snapshot);
      await repository.updateLastSeen(current.server.id, snapshot.timestamp);
      state = ConnectionConnected(
        server: current.server,
        info: current.info,
        snapshot: snapshot,
        host: current.host,
        port: current.port,
      );
    } catch (error) {
      state = ConnectionError(message: _messageFor(error), cause: error);
    }
  }

  void pause() {
    _paused = true;
    _cancelStream();
  }

  void resume() {
    if (!_paused) return;
    _paused = false;
    if (state is ConnectionConnected) {
      _reconnectAttempt = 0;
      _startStream();
    } else if (state is ConnectionOffline) {
      unawaited(retry());
    }
  }

  void disconnect() {
    _manualDisconnect = true;
    _paused = false;
    _lastPayload = null;
    _lastServer = null;
    _resetConnection();
    state = const ConnectionIdle();
  }

  void _resetConnection() {
    _cancelStream();
    _client?.close();
    _client = null;
  }

  void _cancelStream() {
    _subscription?.cancel();
    _subscription = null;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  String _messageFor(Object error) {
    if (error is CertificateMismatchException) {
      return error.message;
    }
    if (error is AgentUnauthorizedException) {
      return error.message;
    }
    if (error is AgentException) {
      return error.message;
    }
    if (error is TimeoutException) {
      return 'Сервер не ответил вовремя';
    }
    if (error is SocketException) {
      if (error.message.contains('Failed host lookup') ||
          error.message.contains('nodename nor servname')) {
        return 'Не удалось найти сервер по имени. '
            'Укажите IP-адрес вручную.';
      }
      return 'Не удалось подключиться: ${error.message}';
    }
    return 'Ошибка подключения: $error';
  }
}

/// Returns the snapshot from a live or offline connection state.
Snapshot? snapshotOf(ConnectionState state) {
  return switch (state) {
    ConnectionConnected(:final snapshot) => snapshot,
    ConnectionOffline(:final snapshot) => snapshot,
    _ => null,
  };
}

/// Converts a saved fingerprint hex string to bytes for reconnecting without
/// scanning the QR again.
Uint8List fingerprintFromHex(String hex) {
  final normalized = hex.replaceAll(':', '').toLowerCase();
  if (normalized.length != 32) {
    throw const FormatException('Fingerprint должен содержать 32 hex-символа');
  }
  final bytes = Uint8List(normalized.length ~/ 2);
  for (var index = 0; index < normalized.length; index += 2) {
    bytes[index ~/ 2] = int.parse(
      normalized.substring(index, index + 2),
      radix: 16,
    );
  }
  return bytes;
}
