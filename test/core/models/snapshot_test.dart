import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:beholder_mobile/core/models/json.dart';
import 'package:beholder_mobile/core/models/snapshot.dart';

void main() {
  group('Snapshot.fromJson', () {
    late Snapshot snapshot;

    setUpAll(() {
      final raw = File('test/fixtures/snapshot_v2.json').readAsStringSync();
      snapshot = Snapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    });

    test('parses the agent fixture', () {
      expect(snapshot.schema, 2);
      expect(snapshot.server.id, isNotEmpty);
      expect(snapshot.timestamp.year, greaterThan(2000));
      expect(snapshot.cpu.model, isNotEmpty);
      expect(snapshot.memory.total, greaterThan(0));
      expect(snapshot.collectorStatus.cpu, 'ok');
      expect(snapshot.collectorStatus.coreHealthy, isTrue);
    });

    test('parses optional arrays without throwing', () {
      expect(snapshot.disks, isNotEmpty);
      expect(snapshot.network, isNotEmpty);
      expect(snapshot.gpus, isNotNull);
      expect(snapshot.processes, isNotNull);
      expect(snapshot.docker.containers, isNotNull);
    });
  });

  group('Snapshot missing fields', () {
    test('uses safe defaults', () {
      final snapshot = Snapshot.fromJson({
        'timestamp': '2026-12-08T00:00:00.123456789Z',
      });

      expect(snapshot.timestamp.millisecond, 123);
      expect(snapshot.schema, 0);
      expect(snapshot.cpu.usagePercent, 0);
      expect(snapshot.disks, isEmpty);
      expect(snapshot.collectorStatus.coreHealthy, isFalse);
    });
  });

  test('parseTimestamp handles nanosecond fractions', () {
    final timestamp = parseTimestamp('2026-12-08T10:11:12.123456789Z');
    expect(timestamp.isUtc, isTrue);
    expect(timestamp.year, 2026);
    expect(timestamp.millisecond, 123);
    expect(timestamp.microsecond, 456);
  });
}
