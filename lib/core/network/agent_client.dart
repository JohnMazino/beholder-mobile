import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/agent_info.dart';
import '../models/snapshot.dart';
import 'pinned_http_client.dart';

class AgentException implements Exception {
  const AgentException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AgentUnauthorizedException extends AgentException {
  const AgentUnauthorizedException()
    : super('Токен не принят сервером. Спарьте устройство заново.');
}

class AgentProtocolException extends AgentException {
  const AgentProtocolException(super.message);
}

class AgentHttpException extends AgentException {
  const AgentHttpException(this.statusCode, super.message);

  final int statusCode;
}

/// REST + WebSocket client for a single Beholder agent.
class AgentClient {
  AgentClient({
    required PinnedHttpClient pinned,
    required this.host,
    required this.port,
    required this.token,
    http.Client? client,
  }) : _pinned = pinned,
       _client = client ?? pinned.rest;

  final PinnedHttpClient _pinned;
  final http.Client _client;
  final String host;
  final int port;
  final String token;

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  };

  Uri _uri(String path, [Map<String, String>? query]) {
    return Uri(
      scheme: 'https',
      host: host,
      port: port,
      path: path,
      queryParameters: query,
    );
  }

  Uri get _streamUri =>
      Uri(scheme: 'wss', host: host, port: port, path: '/api/v1/stream');

  Future<AgentInfo> info() async {
    final body = await _getJson('/api/v1/info');
    return AgentInfo.fromJson(body);
  }

  Future<Snapshot> metrics() async {
    final body = await _getJson('/api/v1/metrics');
    return Snapshot.fromJson(body);
  }

  Future<String> dockerLogs(String containerId, {int tail = 100}) async {
    final body = await _getJson(
      '/api/v1/docker/${Uri.encodeComponent(containerId)}/logs',
      query: {'tail': '$tail'},
    );
    return body['logs'] is String ? body['logs'] as String : '';
  }

  Future<void> dockerAction(String containerId, String action) async {
    final response = await _pinned.guard(
      () => _client
          .post(
            _uri('/api/v1/docker/${Uri.encodeComponent(containerId)}/$action'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 30)),
    );
    _ensureOk(response);
  }

  Future<void> serviceAction(String name, String action) async {
    final response = await _pinned.guard(
      () => _client
          .post(
            _uri('/api/v1/services/${Uri.encodeComponent(name)}/$action'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 30)),
    );
    _ensureOk(response);
  }

  Future<String> serviceLogs(String name, {int lines = 200}) async {
    final body = await _getJson(
      '/api/v1/services/${Uri.encodeComponent(name)}/logs',
      query: {'lines': '$lines'},
    );
    return body['logs'] is String ? body['logs'] as String : '';
  }

  void _ensureOk(http.Response response) {
    if (response.statusCode == HttpStatus.unauthorized) {
      throw const AgentUnauthorizedException();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AgentHttpException(
        response.statusCode,
        'Сервер вернул HTTP ${response.statusCode}',
      );
    }
  }

  /// Live snapshots from `/api/v1/stream`.
  ///
  /// The server sends a `hello` message first, then snapshots. Ping/pong is
  /// handled by the WebSocket implementation.
  Stream<Snapshot> stream() async* {
    final socket = await _pinned.guard(
      () => WebSocket.connect(
        _streamUri.toString(),
        headers: {'Authorization': 'Bearer $token'},
        customClient: _pinned.ioClient,
      ).timeout(const Duration(seconds: 10)),
    );
    socket.pingInterval = const Duration(seconds: 20);

    try {
      await for (final message in socket) {
        if (message is! String) continue;
        final dynamic decoded;
        try {
          decoded = jsonDecode(message);
        } on FormatException {
          continue;
        }
        if (decoded is! Map<String, dynamic>) continue;
        if (decoded['type'] == 'hello') continue;
        yield Snapshot.fromJson(decoded);
      }
    } finally {
      await socket.close();
    }
  }

  void close() {
    _pinned.close();
  }

  Future<Map<String, dynamic>> _getJson(
    String path, {
    Map<String, String>? query,
  }) async {
    final response = await _pinned.guard(
      () => _client
          .get(_uri(path, query), headers: _headers)
          .timeout(const Duration(seconds: 10)),
    );

    if (response.statusCode == HttpStatus.unauthorized) {
      throw const AgentUnauthorizedException();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AgentHttpException(
        response.statusCode,
        'Сервер вернул HTTP ${response.statusCode}',
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // Fall through to the protocol error below.
    }
    throw const AgentProtocolException('Некорректный JSON от сервера');
  }
}
