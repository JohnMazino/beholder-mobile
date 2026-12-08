import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../core/models/metrics.dart';
import 'container_detail_screen.dart';

class DockerScreen extends ConsumerWidget {
  const DockerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(connectionControllerProvider);

    if (state is! ConnectionConnected) {
      return Scaffold(
        appBar: AppBar(title: const Text('Docker')),
        body: const Center(child: Text('Нет активного подключения')),
      );
    }

    final docker = state.snapshot.docker;
    final containers = [...docker.containers]
      ..sort((a, b) {
        if (a.isRunning != b.isRunning) return a.isRunning ? -1 : 1;
        return a.name.compareTo(b.name);
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Docker'),
        actions: [
          IconButton(
            onPressed: () =>
                ref.read(connectionControllerProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: docker.available
          ? (containers.isEmpty
                ? const Center(child: Text('Контейнеров нет'))
                : Scrollbar(
                    child: ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        16 + MediaQuery.viewPaddingOf(context).bottom,
                      ),
                      itemCount: containers.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final container = containers[index];
                        return _DockerListTile(container: container);
                      },
                    ),
                  ))
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Docker недоступен:\n${docker.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
    );
  }
}

class _DockerListTile extends StatelessWidget {
  const _DockerListTile({required this.container});

  final ContainerInfo container;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = container.isRunning
        ? Colors.green
        : theme.colorScheme.outline;

    return Card(
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ContainerDetailScreen(
                containerId: container.id,
                containerName: container.name,
              ),
            ),
          );
        },
        leading: Icon(
          container.isRunning
              ? Icons.play_circle_outline
              : Icons.stop_circle_outlined,
          color: color,
        ),
        title: Text(container.name),
        subtitle: Text(
          '${container.image} · ${container.status}'
          '${container.health.isNotEmpty ? ' · ${container.health}' : ''}',
        ),
        trailing: container.isRunning
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('CPU ${container.cpuPercent.toStringAsFixed(1)}%'),
                  Text('RAM ${container.memPercent.toStringAsFixed(1)}%'),
                ],
              )
            : Text('restarts ${container.restartCount}'),
      ),
    );
  }
}
