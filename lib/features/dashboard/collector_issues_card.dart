import 'package:material_ui/material_ui.dart';

import '../../core/models/metrics.dart';

class CollectorIssuesCard extends StatelessWidget {
  const CollectorIssuesCard({super.key, required this.status});

  final CollectorStatus status;

  static const _labels = <String, String>{
    'host': 'Host',
    'cpu': 'CPU',
    'memory': 'Память',
    'disk': 'Диски',
    'disk_io': 'Дисковый I/O',
    'network': 'Сеть',
    'gpu': 'GPU',
    'docker': 'Docker',
    'processes': 'Процессы',
    'services': 'Systemd',
    'sensors': 'Датчики',
    'raid': 'RAID',
    'zfs': 'ZFS',
    'smart': 'SMART',
  };

  static const _important = {
    'host',
    'cpu',
    'memory',
    'disk',
    'disk_io',
    'network',
  };

  @override
  Widget build(BuildContext context) {
    final issues = status.values.entries
        .where(
          (entry) =>
              entry.value.isNotEmpty &&
              entry.value != 'ok' &&
              entry.value != 'disabled' &&
              (_important.contains(entry.key) ||
                  entry.value.startsWith('error:')),
        )
        .toList();
    if (issues.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning_amber_outlined,
                  color: theme.colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 8),
                Text(
                  'Проблемы коллекторов',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final issue in issues)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${_labels[issue.key] ?? issue.key}: ${issue.value}',
                  style: TextStyle(color: theme.colorScheme.onErrorContainer),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
