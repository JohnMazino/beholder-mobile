import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../core/models/agent_info.dart';
import '../../core/models/server_profile.dart';
import '../../core/models/snapshot.dart';
import '../../shared/format.dart';
import '../dashboard/collector_issues_card.dart';
import '../dashboard/gpu_section.dart';
import '../docker/docker_screen.dart';
import '../docker/docker_section.dart';
import '../history/history_section.dart';

class ConnectionScreen extends ConsumerWidget {
  const ConnectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(connectionControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Подключение'),
        actions: [
          if (state is ConnectionConnected || state is ConnectionError)
            IconButton(
              onPressed: () {
                ref.read(connectionControllerProvider.notifier).disconnect();
                Navigator.of(context).maybePop();
              },
              icon: const Icon(Icons.link_off),
              tooltip: 'Отключиться',
            ),
        ],
      ),
      body: switch (state) {
        ConnectionIdle() => const _IdleView(),
        ConnectionConnecting(:final host, :final port) => _ConnectingView(
          host: host,
          port: port,
        ),
        ConnectionConnected(
          :final server,
          :final info,
          :final snapshot,
          :final host,
          :final port,
          :final reconnecting,
        ) =>
          _ConnectedView(
            server: server,
            info: info,
            snapshot: snapshot,
            host: host,
            port: port,
            reconnecting: reconnecting,
            onRefresh: () =>
                ref.read(connectionControllerProvider.notifier).refresh(),
          ),
        ConnectionError(:final message) => _ErrorView(
          message: message,
          onRetry: () =>
              ref.read(connectionControllerProvider.notifier).retry(),
          onBack: () => Navigator.of(context).maybePop(),
        ),
      },
    );
  }
}

class _IdleView extends StatelessWidget {
  const _IdleView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.link_off, size: 56),
            const SizedBox(height: 12),
            Text(
              'Нет активного подключения',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Вернитесь к экрану добавления сервера и отсканируйте QR.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectingView extends StatelessWidget {
  const _ConnectingView({required this.host, required this.port});

  final String host;
  final int port;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(
              'Подключаемся к $host:$port',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Проверяем сертификат и получаем первый снимок.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.onBack,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text('Не удалось подключиться', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton(onPressed: onBack, child: const Text('Назад')),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Повторить'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectedView extends StatelessWidget {
  const _ConnectedView({
    required this.server,
    required this.info,
    required this.snapshot,
    required this.host,
    required this.port,
    required this.reconnecting,
    required this.onRefresh,
  });

  final ServerProfile server;
  final AgentInfo info;
  final Snapshot snapshot;
  final String host;
  final int port;
  final bool reconnecting;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cpu = snapshot.cpu;
    final memory = snapshot.memory;
    final docker = snapshot.docker;

    return Scrollbar(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          if (reconnecting)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Соединение потеряно. Переподключаемся…',
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          server.name,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      _LiveBadge(reconnecting: reconnecting),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${server.id} · $host:$port'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        snapshot.status == 'ok'
                            ? Icons.check_circle_outline
                            : Icons.warning_amber_outlined,
                        size: 18,
                        color: snapshot.status == 'ok'
                            ? Colors.green
                            : theme.colorScheme.error,
                      ),
                      const SizedBox(width: 6),
                      Text('Статус: ${snapshot.status}'),
                      const Spacer(),
                      Text(formatUptime(info.health.uptimeSec)),
                    ],
                  ),
                  if (snapshot.alerts.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        avatar: Icon(
                          Icons.warning_amber_outlined,
                          size: 16,
                          color: theme.colorScheme.onErrorContainer,
                        ),
                        label: Text('${snapshot.alerts.length} алертов'),
                        backgroundColor: theme.colorScheme.errorContainer,
                        labelStyle: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          CollectorIssuesCard(status: snapshot.collectorStatus),
          _MetricCard(
            title: 'CPU',
            icon: Icons.memory,
            value: formatPercent(cpu.usagePercent),
            progress: cpu.usagePercent / 100,
            detail: [
              if (cpu.tempC != null) '${cpu.tempC!.toStringAsFixed(1)}°C',
              if (cpu.load.length == 3)
                'load ${cpu.load.map((v) => v.toStringAsFixed(2)).join(' / ')}',
            ].join(' · '),
          ),
          _MetricCard(
            title: 'Память',
            icon: Icons.storage,
            value: formatPercent(memory.usedPercent),
            progress: memory.usedPercent / 100,
            detail:
                '${formatBytes(memory.used)} / ${formatBytes(memory.total)}',
          ),
          _MetricCard(
            title: 'Диски',
            icon: Icons.dns_outlined,
            value: formatPercent(snapshot.maxDiskUsedPercent),
            progress: snapshot.maxDiskUsedPercent / 100,
            detail: snapshot.disks
                .map(
                  (disk) => '${disk.mount} ${formatPercent(disk.usedPercent)}',
                )
                .join(' · '),
          ),
          _MetricCard(
            title: 'Сеть',
            icon: Icons.swap_vert,
            value:
                '↓ ${formatRate(snapshot.totalNetworkRxPerSec)}  ↑ ${formatRate(snapshot.totalNetworkTxPerSec)}',
            detail: 'Суммарно по интерфейсам',
          ),
          GpuSection(gpus: snapshot.gpus),
          DockerSection(
            docker: docker,
            onOpen: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const DockerScreen()),
              );
            },
          ),
          const SizedBox(height: 8),
          HistorySection(serverId: server.id, refreshKey: snapshot.timestamp),
          if (snapshot.alerts.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Алерты', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ...snapshot.alerts.map(
              (alert) => ListTile(
                dense: true,
                leading: Icon(
                  alert.level == 'critical'
                      ? Icons.error_outline
                      : Icons.warning_amber_outlined,
                  color: alert.level == 'critical'
                      ? theme.colorScheme.error
                      : Colors.orange,
                ),
                title: Text(alert.metric),
                subtitle: Text(alert.message),
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Обновить'),
          ),
          const SizedBox(height: 8),
          Text(
            'Это первый экран подключения. Полный live-дашборд и графики — следующий этап.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.icon,
    required this.value,
    this.detail = '',
    this.progress,
  });

  final String title;
  final IconData icon;
  final String value;
  final String detail;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDetail = detail.isNotEmpty || progress != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: hasDetail
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (detail.isNotEmpty) Text(detail),
                  if (progress != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: LinearProgressIndicator(
                        value: progress!.clamp(0, 1).toDouble(),
                      ),
                    ),
                ],
              )
            : null,
        trailing: Text(
          value,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.right,
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge({required this.reconnecting});

  final bool reconnecting;

  @override
  Widget build(BuildContext context) {
    final color = reconnecting ? Colors.orange : Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            reconnecting ? Icons.sync : Icons.circle,
            size: 10,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            reconnecting ? 'RECONNECTING' : 'LIVE',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
