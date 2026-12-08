import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/agent_info.dart';
import '../core/models/server_profile.dart';
import '../core/models/snapshot.dart';
import '../core/network/agent_client.dart';
import '../core/network/pinned_http_client.dart';
import '../core/pairing/pairing_payload.dart';
import 'providers.dart';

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
  });

  final ServerProfile server;
  final AgentInfo info;
  final Snapshot snapshot;
  final String host;
  final int port;
}

final class ConnectionError extends ConnectionState {
  const ConnectionError({required this.message, this.cause});

  final String message;
  final Object? cause;
}

class ConnectionController extends Notifier<ConnectionState> {
  AgentClient? _client;
  PairingPayload? _lastPayload;

  @override
  ConnectionState build() {
    ref.onDispose(() {
      _client?.close();
      _client = null;
    });
    return const ConnectionIdle();
  }

  Future<void> connect(PairingPayload payload) async {
    _lastPayload = payload;
    _client?.close();
    _client = null;

    var host = payload.host;
    var port = payload.port;
    state = ConnectionConnecting(host: host, port: port);

    try {
      if (payload.serverId.isNotEmpty) {
        final endpoint = await ref
            .read(mdnsDiscoveryProvider)
            .discover(payload.serverId);
        if (endpoint != null) {
          host = endpoint.host;
          port = endpoint.port;
          state = ConnectionConnecting(host: host, port: port);
        }
      }

      final pinned = PinnedHttpClient(payload.fingerprint);
      final client = AgentClient(
        pinned: pinned,
        host: host,
        port: port,
        token: payload.tokenBase64Url,
      );
      _client = client;

      final info = await client.info();
      if (payload.serverId.isNotEmpty &&
          info.server.id.isNotEmpty &&
          info.server.id != payload.serverId) {
        throw const AgentProtocolException(
          'Сервер вернул другой server ID — возможно, QR устарел',
        );
      }

      final snapshot = await client.metrics();
      final serverId = payload.serverId.isNotEmpty
          ? payload.serverId
          : info.server.id;
      if (serverId.isEmpty) {
        throw const AgentProtocolException('Сервер не сообщил server ID');
      }

      final repository = ref.read(serverRepositoryProvider);
      await repository.saveServer(
        id: serverId,
        name: info.server.name.isEmpty ? host : info.server.name,
        host: host,
        port: port,
        fingerprintHex: payload.fingerprintHex,
        serverVersion: info.server.version,
        token: payload.tokenBase64Url,
      );
      await repository.selectServer(serverId);
      await repository.saveSample(snapshot);

      final profile = await repository.selectedServer();
      if (profile == null) {
        throw const AgentProtocolException('Не удалось сохранить сервер');
      }

      state = ConnectionConnected(
        server: profile,
        info: info,
        snapshot: snapshot,
        host: host,
        port: port,
      );
    } catch (error) {
      _client?.close();
      _client = null;
      state = ConnectionError(message: _messageFor(error), cause: error);
    }
  }

  Future<void> retry() async {
    final payload = _lastPayload;
    if (payload == null) return;
    await connect(payload);
  }

  Future<void> refresh() async {
    final client = _client;
    final current = state;
    if (client == null || current is! ConnectionConnected) return;

    try {
      final snapshot = await client.metrics();
      final repository = ref.read(serverRepositoryProvider);
      await repository.saveSample(snapshot);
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

  void disconnect() {
    _client?.close();
    _client = null;
    state = const ConnectionIdle();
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
      return 'Не удалось подключиться: ${error.message}';
    }
    return 'Ошибка подключения: $error';
  }
}

/// Converts a saved fingerprint hex string to bytes for a future
/// "reconnect without QR" flow.
List<int> fingerprintFromHex(String hex) {
  final normalized = hex.replaceAll(':', '').toLowerCase();
  if (normalized.length % 2 != 0) {
    throw const FormatException(
      'Fingerprint должен содержать чётное число hex-символов',
    );
  }
  return [
    for (var index = 0; index < normalized.length; index += 2)
      int.parse(normalized.substring(index, index + 2), radix: 16),
  ];
}
