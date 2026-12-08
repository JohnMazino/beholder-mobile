import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../core/models/metrics.dart';
import '../../shared/format.dart';

class StorageScreen extends ConsumerWidget {
  const StorageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(connectionControllerProvider);
    if (state is! ConnectionConnected) {
      return Scaffold(
        appBar: AppBar(title: const Text('Диски')),
        body: const Center(child: Text('Нет активного подключения')),
      );
    }

    final snapshot = state.snapshot;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Диски')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          for (final disk in snapshot.disks) _DiskCard(disk: disk),
          if (snapshot.diskIo.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Дисковый I/O', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final io in snapshot.diskIo) _DiskIoCard(io: io),
          ],
          if (snapshot.smart.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('SMART', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    for (final device in snapshot.smart)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              device.passed
                                  ? Icons.check_circle_outline
                                  : Icons.error_outline,
                              size: 18,
                              color: device.passed
                                  ? Colors.green
                                  : theme.colorScheme.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${device.device} · ${device.model}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (device.tempC != null)
                              Text(
                                '${device.tempC!.toStringAsFixed(0)}°C',
                                style: theme.textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DiskCard extends StatelessWidget {
  const _DiskCard({required this.disk});

  final DiskInfo disk;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.storage_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(disk.mount, style: theme.textTheme.titleMedium),
                      Text(
                        '${disk.device} · ${disk.fsType}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  formatPercent(disk.usedPercent),
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (disk.usedPercent / 100).clamp(0, 1),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Text(
              '${formatBytes(disk.used)} из ${formatBytes(disk.total)} · '
              'свободно ${formatBytes(disk.free)}',
              style: theme.textTheme.bodySmall,
            ),
            if (disk.inodesTotal > 0) ...[
              const SizedBox(height: 4),
              Text(
                'inodes: ${formatPercent(disk.inodesUsedPercent)} '
                '(${disk.inodesUsed} / ${disk.inodesTotal})',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DiskIoCard extends StatelessWidget {
  const _DiskIoCard({required this.io});

  final DiskIoInfo io;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(io.device, style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'read ${formatBytes(io.readBytes)} · '
                    '${io.readOps} ops',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                Expanded(
                  child: Text(
                    'write ${formatBytes(io.writeBytes)} · '
                    '${io.writeOps} ops',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'ожидание: ${io.readTimeMs} ms / ${io.writeTimeMs} ms',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
