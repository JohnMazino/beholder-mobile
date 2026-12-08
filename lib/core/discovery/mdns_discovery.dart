import 'dart:async';

import 'package:multicast_dns/multicast_dns.dart';

import 'multicast_lock.dart';

class DiscoveredEndpoint {
  const DiscoveredEndpoint({
    required this.host,
    required this.port,
    this.serverId,
    this.fingerprintHex,
  });

  final String host;
  final int port;
  final String? serverId;
  final String? fingerprintHex;
}

/// Discovers Beholder agents over mDNS.
class MdnsDiscovery {
  static const serviceType = '_beholder._tcp.local';

  Future<DiscoveredEndpoint?> discover(
    String serverId, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (serverId.isEmpty) return null;

    final client = MDnsClient();
    await MulticastLock.acquire();
    try {
      await client.start();
      final pointers = await client
          .lookup<PtrResourceRecord>(
            ResourceRecordQuery.serverPointer(serviceType),
            timeout: timeout,
          )
          .toList()
          .timeout(
            timeout + const Duration(seconds: 1),
            onTimeout: () => const <PtrResourceRecord>[],
          );

      for (final pointer in pointers) {
        final instance = pointer.domainName;

        final txt = await _first(
          client.lookup<TxtResourceRecord>(
            ResourceRecordQuery.text(instance),
            timeout: const Duration(seconds: 1),
          ),
        );
        if (txt == null) continue;
        final values = parseTxtRecords(txt.text);
        if (values['sid'] != serverId) continue;

        final srv = await _first(
          client.lookup<SrvResourceRecord>(
            ResourceRecordQuery.service(instance),
            timeout: const Duration(seconds: 1),
          ),
        );
        if (srv == null) continue;

        final address = await _resolveAddress(client, srv.target);
        if (address == null) continue;

        return DiscoveredEndpoint(
          host: address.address.address,
          port: srv.port,
          serverId: values['sid'],
          fingerprintHex: values['fp'],
        );
      }
    } catch (_) {
      // mDNS is best-effort. The caller falls back to the payload host.
    } finally {
      client.stop();
      await MulticastLock.release();
    }
    return null;
  }

  Future<IPAddressResourceRecord?> _resolveAddress(
    MDnsClient client,
    String target,
  ) async {
    final ipv4 = await _first(
      client.lookup<IPAddressResourceRecord>(
        ResourceRecordQuery.addressIPv4(target),
        timeout: const Duration(seconds: 1),
      ),
    );
    if (ipv4 != null) return ipv4;

    return _first(
      client.lookup<IPAddressResourceRecord>(
        ResourceRecordQuery.addressIPv6(target),
        timeout: const Duration(seconds: 1),
      ),
    );
  }

  Future<T?> _first<T>(Stream<T> stream) async {
    try {
      return await stream.first;
    } catch (_) {
      return null;
    }
  }
}

/// Parses newline-separated mDNS TXT key/value pairs.
Map<String, String> parseTxtRecords(String text) {
  final values = <String, String>{};
  for (final line in text.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) continue;
    final separator = trimmed.indexOf('=');
    if (separator <= 0) continue;
    values[trimmed.substring(0, separator)] = trimmed.substring(separator + 1);
  }
  return values;
}
