import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../core/models/server_profile.dart';
import '../../core/models/snapshot.dart';
import '../../core/network/agent_client.dart';
import '../../core/network/pinned_http_client.dart';
import '../../core/network/wake_on_lan.dart';
import '../../shared/format.dart';
import '../alerts/alerts_screen.dart';
import '../pairing/pairing_screen.dart';
import '../dashboard/collector_issues_card.dart';
import '../dashboard/cpu_screen.dart';
import '../dashboard/gpu_screen.dart';
import '../dashboard/gpu_section.dart';
import '../dashboard/metric_sparkline.dart';
import '../dashboard/system_screen.dart';
import '../dashboard/top_processes_card.dart';
import '../docker/docker_screen.dart';
import '../docker/docker_section.dart';
import '../history/history_section.dart';
import '../network/network_screen.dart';
import '../processes/processes_screen.dart';
import '../storage/storage_screen.dart';

class ConnectionScreen extends ConsumerWidget {
  const ConnectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(connectionControllerProvider);
    final snapshot = snapshotOf(state);
    final activeServer = switch (state) {
      ConnectionConnected(:final server) => server,
      ConnectionOffline(:final server) => server,
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Подключение'),
        actions: [
          if (state is ConnectionConnected || state is ConnectionOffline)
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SystemScreen()),
                );
              },
              icon: const Icon(Icons.memory),
              tooltip: 'Система',
            ),
          if (snapshot != null && activeServer != null)
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AlertsScreen(
                      serverId: activeServer.id,
                      serverName: activeServer.displayName,
                    ),
                  ),
                );
              },
              icon: snapshot.alerts.isEmpty
                  ? const Icon(Icons.notifications_outlined)
                  : Badge.count(
                      count: snapshot.alerts.length,
                      child: const Icon(Icons.notifications_outlined),
                    ),
              tooltip: 'Алерты',
            ),
          if (state is ConnectionConnected ||
              state is ConnectionOffline ||
              state is ConnectionError)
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
          :final snapshot,
          :final host,
          :final port,
          :final reconnecting,
        ) =>
          _ConnectedView(
            server: server,
            snapshot: snapshot,
            host: host,
            port: port,
            reconnecting: reconnecting,
            onRefresh: () =>
                ref.read(connectionControllerProvider.notifier).refresh(),
          ),
        ConnectionOffline(
          :final server,
          :final snapshot,
          :final host,
          :final port,
          :final savedAt,
        ) =>
          _ConnectedView(
            server: server,
            snapshot: snapshot,
            host: host,
            port: port,
            offline: true,
            savedAt: savedAt,
            onRefresh: () =>
                ref.read(connectionControllerProvider.notifier).retry(),
          ),
        ConnectionError(
          :final message,
          :final cause,
          :final host,
          :final port,
        ) =>
          _ErrorView(
            message: message,
            cause: cause,
            onRetry: () =>
                ref.read(connectionControllerProvider.notifier).retry(),
            onManualAddress: () => _editAddress(context, ref, host, port),
            onRepair: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => const PairingScreen()),
              );
            },
            onTrustFingerprint:
                cause is CertificateMismatchException &&
                    cause.observedHex.isNotEmpty
                ? () => _confirmTrust(context, ref, cause)
                : null,
            onBack: () => Navigator.of(context).maybePop(),
          ),
      },
    );
  }

  Future<void> _confirmTrust(
    BuildContext context,
    WidgetRef ref,
    CertificateMismatchException error,
  ) async {
    final expected = error.observedHex.length >= 8
        ? error.observedHex.substring(0, 8)
        : error.observedHex;
    final input = TextEditingController();
    String? validation;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Доверять новому сертификату?'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Делайте это только если вы переустанавливали агент '
                      'или меняли его сертификат.',
                    ),
                    const SizedBox(height: 12),
                    const Text('Старый fingerprint:'),
                    SelectableText(
                      error.expectedHex,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Новый fingerprint:'),
                    SelectableText(
                      error.observedHex,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: input,
                      decoration: InputDecoration(
                        labelText: 'Введите первые 8 символов нового',
                        errorText: validation,
                      ),
                      autocorrect: false,
                      enableSuggestions: false,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Отмена'),
                ),
                FilledButton(
                  onPressed: () {
                    if (input.text.trim().toLowerCase() !=
                        expected.toLowerCase()) {
                      setDialogState(
                        () => validation = 'Не совпадает с новым fingerprint',
                      );
                      return;
                    }
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('Доверять'),
                ),
              ],
            );
          },
        );
      },
    );
    input.dispose();
    if (confirmed != true) return;
    await ref
        .read(connectionControllerProvider.notifier)
        .trustNewFingerprint(error.observedHex);
  }

  Future<void> _editAddress(
    BuildContext context,
    WidgetRef ref,
    String? host,
    int? port,
  ) async {
    final input = await showDialog<(String, int)>(
      context: context,
      builder: (_) => _ManualAddressDialog(
        initialHost: host ?? '',
        initialPort: port ?? 8787,
      ),
    );
    if (input == null) return;
    await ref
        .read(connectionControllerProvider.notifier)
        .retryWithHost(input.$1, input.$2);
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
    final theme = Theme.of(context);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        20,
        16,
        16 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      children: [
        Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Подключаемся к $host:$port',
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Проверяем сертификат и получаем первый снимок.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 20),
        for (var index = 0; index < 4; index++) const _SkeletonCard(),
      ],
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;

    Widget bar({double? width, double height = 10, double radius = 6}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                bar(width: 36, height: 36, radius: 18),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(width: 120, height: 14),
                    const SizedBox(height: 6),
                    bar(width: 80, height: 10),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            bar(width: double.infinity, height: 8),
            const SizedBox(height: 8),
            bar(width: 180, height: 8),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.cause,
    required this.onRetry,
    required this.onManualAddress,
    required this.onRepair,
    required this.onTrustFingerprint,
    required this.onBack,
  });

  final String message;
  final Object? cause;
  final VoidCallback onRetry;
  final VoidCallback onManualAddress;
  final VoidCallback onRepair;
  final VoidCallback? onTrustFingerprint;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mismatch = cause is CertificateMismatchException
        ? cause as CertificateMismatchException
        : null;
    final unauthorized = cause is AgentUnauthorizedException;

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
            if (mismatch != null) ...[
              const SizedBox(height: 12),
              Card(
                color: theme.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Сертификат сервера изменился',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Если вы переустанавливали агент или меняли его '
                        'public_host, сертификат мог быть перегенерирован.',
                        style: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        'Было:  ${mismatch.expectedHex}\n'
                        'Стало: ${mismatch.observedHex.isEmpty ? 'не удалось получить' : mismatch.observedHex}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              Text(
                'Если сервер в локальной сети, выключите VPN на телефоне '
                'или укажите его LAN-адрес вручную.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton(onPressed: onBack, child: const Text('Назад')),
                OutlinedButton(
                  onPressed: onManualAddress,
                  child: const Text('Указать адрес'),
                ),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Повторить'),
                ),
                if (mismatch != null) ...[
                  OutlinedButton(
                    onPressed: onRepair,
                    child: const Text('Спарить заново'),
                  ),
                  if (onTrustFingerprint != null)
                    FilledButton.tonal(
                      onPressed: onTrustFingerprint,
                      child: const Text('Доверять новому'),
                    ),
                ] else if (unauthorized)
                  OutlinedButton(
                    onPressed: onRepair,
                    child: const Text('Спарить заново'),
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
    required this.snapshot,
    required this.host,
    required this.port,
    required this.onRefresh,
    this.reconnecting = false,
    this.offline = false,
    this.savedAt,
  });

  final ServerProfile server;
  final Snapshot snapshot;
  final String host;
  final int port;
  final bool reconnecting;
  final bool offline;
  final DateTime? savedAt;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cpu = snapshot.cpu;
    final memory = snapshot.memory;
    final docker = snapshot.docker;
    final sparkColor = theme.colorScheme.primary;
    final wakeMac = offline ? _wakeMac(snapshot) : null;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: Scrollbar(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          children: [
            if (offline)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.cloud_off_outlined,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            savedAt == null
                                ? 'Нет связи. Показаны последние данные.'
                                : 'Нет связи · данные на ${_formatTime(savedAt!)}',
                            style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (wakeMac != null)
                          TextButton.icon(
                            onPressed: () => _sendWake(context, wakeMac, host),
                            icon: const Icon(
                              Icons.power_settings_new,
                              size: 18,
                            ),
                            label: const Text('Разбудить'),
                          ),
                        TextButton(
                          onPressed: onRefresh,
                          child: const Text('Повторить'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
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
                            server.displayName,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        _LiveBadge(
                          reconnecting: reconnecting,
                          offline: offline,
                        ),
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
                        Text(formatUptime(snapshot.host.uptimeSec)),
                      ],
                    ),
                    if (snapshot.alerts.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ActionChip(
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
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => AlertsScreen(
                                  serverId: server.id,
                                  serverName: server.displayName,
                                ),
                              ),
                            );
                          },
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
                if (cpu.perCore.isNotEmpty) '${cpu.perCore.length} ядер',
              ].join(' · '),
              footer: MetricSparkline(
                value: cpu.usagePercent,
                timestamp: snapshot.timestamp,
                color: sparkColor,
                maxValue: 100,
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const CpuScreen()),
                );
              },
            ),
            _MetricCard(
              title: 'Память',
              icon: Icons.storage,
              value: formatPercent(memory.usedPercent),
              progress: memory.usedPercent / 100,
              detail:
                  '${formatBytes(memory.used)} / ${formatBytes(memory.total)}'
                  '${memory.swapTotal > 0 ? ' · swap ${formatPercent(memory.swapPercent)}' : ''}',
              footer: MetricSparkline(
                value: memory.usedPercent,
                timestamp: snapshot.timestamp,
                color: const Color(0xFF3B82F6),
                maxValue: 100,
              ),
            ),
            _MetricCard(
              title: 'Диски',
              icon: Icons.dns_outlined,
              value: formatPercent(snapshot.maxDiskUsedPercent),
              progress: snapshot.maxDiskUsedPercent / 100,
              detail: snapshot.disks
                  .map(
                    (disk) =>
                        '${disk.mount} ${formatPercent(disk.usedPercent)}',
                  )
                  .join(' · '),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const StorageScreen(),
                  ),
                );
              },
            ),
            _MetricCard(
              title: 'Сеть',
              icon: Icons.swap_vert,
              value:
                  '↓ ${formatRate(snapshot.totalNetworkRxPerSec)}  ↑ ${formatRate(snapshot.totalNetworkTxPerSec)}',
              detail: 'Суммарно по интерфейсам',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NetworkScreen(),
                  ),
                );
              },
              footer: MetricSparkline(
                value: snapshot.totalNetworkRxPerSec.toDouble(),
                timestamp: snapshot.timestamp,
                color: const Color(0xFF10B981),
              ),
            ),
            TopProcessesCard(
              processes: snapshot.processes,
              onOpen: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ProcessesScreen(),
                  ),
                );
              },
            ),
            GpuSection(
              gpus: snapshot.gpus,
              onOpen: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const GpuScreen()),
                );
              },
            ),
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
              label: Text(offline ? 'Повторить' : 'Обновить'),
            ),
            const SizedBox(height: 8),
            Text(
              'Метрики обновляются в реальном времени по WebSocket. '
              'История хранится 30 дней, графики — в блоке «История».',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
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
    this.footer,
    this.onTap,
  });

  final String title;
  final IconData icon;
  final String value;
  final String detail;
  final double? progress;
  final Widget? footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                  Text(value, style: theme.textTheme.titleMedium),
                  if (onTap != null) const Icon(Icons.chevron_right, size: 20),
                ],
              ),
              if (detail.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(detail, style: theme.textTheme.bodySmall),
              ],
              if (progress != null) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress!.clamp(0, 1).toDouble(),
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
              if (footer != null) ...[const SizedBox(height: 6), footer!],
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge({required this.reconnecting, this.offline = false});

  final bool reconnecting;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final color = offline
        ? Theme.of(context).colorScheme.outline
        : reconnecting
        ? Colors.orange
        : Colors.green;
    final label = offline
        ? 'OFFLINE'
        : reconnecting
        ? 'RECONNECTING'
        : 'LIVE';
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
            offline
                ? Icons.cloud_off_outlined
                : reconnecting
                ? Icons.sync
                : Icons.circle,
            size: 10,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            label,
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

class _ManualAddressDialog extends StatefulWidget {
  const _ManualAddressDialog({
    required this.initialHost,
    required this.initialPort,
  });

  final String initialHost;
  final int initialPort;

  @override
  State<_ManualAddressDialog> createState() => _ManualAddressDialogState();
}

class _ManualAddressDialogState extends State<_ManualAddressDialog> {
  late final TextEditingController _host;
  late final TextEditingController _port;
  String? _error;

  @override
  void initState() {
    super.initState();
    _host = TextEditingController(text: widget.initialHost);
    _port = TextEditingController(text: '${widget.initialPort}');
  }

  @override
  void dispose() {
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  void _submit() {
    final host = _host.text.trim();
    final port = int.tryParse(_port.text.trim());
    if (host.isEmpty) {
      setState(() => _error = 'Введите адрес');
      return;
    }
    if (port == null || port <= 0 || port > 65535) {
      setState(() => _error = 'Некорректный порт');
      return;
    }
    Navigator.of(context).pop((host, port));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Адрес сервера'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _host,
            autofocus: true,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Хост или IP',
              hintText: '192.168.1.10',
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _port,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Порт'),
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Подключиться')),
      ],
    );
  }
}

String? _wakeMac(Snapshot snapshot) {
  const virtualPrefixes = [
    'docker',
    'veth',
    'br-',
    'virbr',
    'tun',
    'tap',
    'lo',
  ];
  for (final item in snapshot.network) {
    if (item.mac.isEmpty) continue;
    final name = item.iface.toLowerCase();
    if (virtualPrefixes.any(name.startsWith)) continue;
    return item.mac;
  }
  return null;
}

Future<void> _sendWake(BuildContext context, String mac, String host) async {
  try {
    await sendWakeOnLan(mac, broadcast: subnetBroadcast(host));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Magic packet отправлен. Серверу нужно время на загрузку.',
        ),
      ),
    );
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Не удалось разбудить: $error')));
  }
}

String _formatTime(DateTime value) {
  final local = value.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(local.hour)}:${two(local.minute)}';
}
