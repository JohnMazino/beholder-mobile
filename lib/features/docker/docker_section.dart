import 'package:material_ui/material_ui.dart';

import '../../core/models/metrics.dart';

class DockerSection extends StatelessWidget {
  const DockerSection({super.key, required this.docker, required this.onOpen});

  final DockerInfo docker;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final containers = [...docker.containers]
      ..sort((a, b) {
        if (a.isRunning != b.isRunning) return a.isRunning ? -1 : 1;
        return a.name.compareTo(b.name);
      });
    final preview = containers.take(3).toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.view_in_ar_outlined),
                const SizedBox(width: 12),
                Text('Docker', style: theme.textTheme.titleMedium),
                const Spacer(),
                if (docker.available)
                  Text(
                    '${docker.runningCount} / ${docker.containers.length}',
                    style: theme.textTheme.labelLarge,
                  ),
                IconButton(
                  onPressed: onOpen,
                  icon: const Icon(Icons.chevron_right),
                  tooltip: 'Все контейнеры',
                ),
              ],
            ),
            if (!docker.available)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Docker недоступен: ${docker.error}',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              )
            else if (containers.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text('Контейнеров нет'),
              )
            else
              for (final container in preview)
                _ContainerPreviewTile(container: container),
            if (containers.length > preview.length)
              TextButton(
                onPressed: onOpen,
                child: Text('Все контейнеры (${containers.length})'),
              ),
          ],
        ),
      ),
    );
  }
}

class _ContainerPreviewTile extends StatelessWidget {
  const _ContainerPreviewTile({required this.container});

  final ContainerInfo container;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = container.isRunning
        ? Colors.green
        : theme.colorScheme.outline;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            container.isRunning ? Icons.circle : Icons.circle_outlined,
            size: 10,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  container.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${container.state}${container.health.isNotEmpty ? ' · ${container.health}' : ''}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (container.isRunning)
            Text(
              '${container.cpuPercent.toStringAsFixed(1)}% · '
              '${container.memPercent.toStringAsFixed(1)}%',
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
