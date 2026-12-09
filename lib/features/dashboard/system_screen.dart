import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../core/models/agent_info.dart';
import '../../core/models/metrics.dart';
import '../../core/models/snapshot.dart';
import '../../shared/format.dart';
import '../services/service_logs_screen.dart';
import 'cpu_cores.dart';

class SystemScreen extends ConsumerWidget {
  const SystemScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(connectionControllerProvider);
    final snapshot = snapshotOf(state);
    final token = state is ConnectionConnected ? state.info.token : null;
    if (snapshot == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Система')),
        body: const Center(child: Text('Нет активного подключения')),
      );
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Система')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          _HostCard(
            snapshot: snapshot,
            version: snapshot.server.version,
            fallbackUptime: snapshot.host.uptimeSec,
          ),
          const SizedBox(height: 8),
          _CpuCard(cpu: snapshot.cpu),
          const SizedBox(height: 8),
          _MemoryCard(memory: snapshot.memory),
          if (token != null) ...[
            const SizedBox(height: 8),
            _TokenCard(token: token),
          ],
          if (snapshot.fans.isNotEmpty || snapshot.power.isNotEmpty) ...[
            const SizedBox(height: 8),
            _SensorsCard(fans: snapshot.fans, power: snapshot.power),
          ],
          if (snapshot.raid.isNotEmpty || snapshot.zfs.isNotEmpty) ...[
            const SizedBox(height: 8),
            _RaidCard(raid: snapshot.raid, zfs: snapshot.zfs),
          ],
          if (snapshot.services.isNotEmpty) ...[
            const SizedBox(height: 8),
            _ServicesCard(services: snapshot.services),
          ],
          const SizedBox(height: 8),
          Text(
            'Снимок от ${_formatTime(snapshot.timestamp)}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

String _formatTime(DateTime value) {
  final local = value.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 12),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _HostCard extends StatelessWidget {
  const _HostCard({
    required this.snapshot,
    required this.version,
    required this.fallbackUptime,
  });

  final Snapshot snapshot;
  final String version;
  final int fallbackUptime;

  @override
  Widget build(BuildContext context) {
    final host = snapshot.host;
    final uptime = host.uptimeSec > 0 ? host.uptimeSec : fallbackUptime;
    return _SectionCard(
      icon: Icons.dns_outlined,
      title: 'Сервер',
      child: Column(
        children: [
          _InfoRow(
            label: 'Hostname',
            value: host.hostname.isEmpty ? snapshot.server.name : host.hostname,
          ),
          _InfoRow(label: 'Server ID', value: snapshot.server.id),
          if (host.os.isNotEmpty) _InfoRow(label: 'ОС', value: host.os),
          if (host.kernel.isNotEmpty)
            _InfoRow(label: 'Ядро', value: host.kernel),
          if (host.arch.isNotEmpty)
            _InfoRow(label: 'Архитектура', value: host.arch),
          _InfoRow(label: 'Uptime', value: formatUptime(uptime)),
          if (version.isNotEmpty) _InfoRow(label: 'Агент', value: version),
        ],
      ),
    );
  }
}

class _CpuCard extends StatelessWidget {
  const _CpuCard({required this.cpu});

  final CpuInfo cpu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxCore = cpu.perCore.isEmpty
        ? 0.0
        : cpu.perCore.reduce((a, b) => a > b ? a : b);

    return _SectionCard(
      icon: Icons.memory,
      title: 'Процессор',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cpu.model.isNotEmpty) ...[
            Text(cpu.model, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
          ],
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _Pill(label: 'Загрузка', value: formatPercent(cpu.usagePercent)),
              if (cpu.tempC != null)
                _Pill(
                  label: 'Температура',
                  value: '${cpu.tempC!.toStringAsFixed(1)}°C',
                ),
              if (cpu.load.isNotEmpty)
                _Pill(
                  label: 'Load',
                  value: cpu.load.map((v) => v.toStringAsFixed(2)).join(' / '),
                ),
              if (cpu.perCore.isNotEmpty)
                _Pill(label: 'Ядер', value: '${cpu.perCore.length}'),
              if (cpu.perCore.isNotEmpty)
                _Pill(label: 'Max ядро', value: formatPercent(maxCore)),
            ],
          ),
          if (cpu.perCore.isNotEmpty) ...[
            const SizedBox(height: 12),
            CpuCoresGrid(perCore: cpu.perCore),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text('$label: $value', style: theme.textTheme.bodySmall),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({required this.memory});

  final MemoryInfo memory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _SectionCard(
      icon: Icons.storage,
      title: 'Память',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RAM ${formatBytes(memory.used)} / ${formatBytes(memory.total)}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: (memory.usedPercent / 100).clamp(0, 1),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          _InfoRow(label: 'Доступно', value: formatBytes(memory.available)),
          if (memory.swapTotal > 0) ...[
            const SizedBox(height: 8),
            Text(
              'Swap ${formatBytes(memory.swapUsed)} / ${formatBytes(memory.swapTotal)}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: (memory.swapPercent / 100).clamp(0, 1),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ] else
            const _InfoRow(label: 'Swap', value: 'не используется'),
        ],
      ),
    );
  }
}

class _TokenCard extends StatelessWidget {
  const _TokenCard({required this.token});

  final TokenInfo token;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expiresAt = token.expiresAt;
    final daysLeft = expiresAt?.difference(DateTime.now()).inDays;
    final warning = expiresAt != null && daysLeft != null && daysLeft <= 7;

    return _SectionCard(
      icon: Icons.key_outlined,
      title: 'Доступ',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (token.device.isNotEmpty)
            _InfoRow(label: 'Устройство', value: token.device),
          if (token.id.isNotEmpty) _InfoRow(label: 'Token ID', value: token.id),
          _InfoRow(
            label: 'Действует',
            value: expiresAt == null
                ? 'бессрочно'
                : 'до ${_formatDate(expiresAt)}'
                      '${daysLeft != null ? ' ($daysLeft дн.)' : ''}',
          ),
          if (warning) ...[
            const SizedBox(height: 6),
            Text(
              'Токен скоро истечёт. Спарьте устройство заново, чтобы '
              'не потерять доступ.',
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.orange),
            ),
          ],
        ],
      ),
    );
  }
}

String _formatDate(DateTime value) {
  final local = value.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(local.day)}.${two(local.month)}.${local.year}';
}

class _SensorsCard extends StatelessWidget {
  const _SensorsCard({required this.fans, required this.power});

  final List<FanInfo> fans;
  final List<PowerInfo> power;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.thermostat_outlined,
      title: 'Охлаждение и питание',
      child: Column(
        children: [
          for (final fan in fans)
            _InfoRow(
              label: 'Вентилятор',
              value: '${fan.name}: ${fan.rpm.toStringAsFixed(0)} rpm',
            ),
          for (final item in power)
            _InfoRow(
              label: item.name.isEmpty ? 'Питание' : item.name,
              value: [
                if (item.type.isNotEmpty) item.type,
                if (item.status.isNotEmpty) item.status,
                if (item.online != null) item.online! ? 'online' : 'offline',
                if (item.capacityPercent > 0)
                  '${item.capacityPercent.toStringAsFixed(0)}%',
                if (item.powerNowW > 0)
                  '${item.powerNowW.toStringAsFixed(1)} W',
              ].join(' · '),
            ),
        ],
      ),
    );
  }
}

class _RaidCard extends StatelessWidget {
  const _RaidCard({required this.raid, required this.zfs});

  final List<RaidInfo> raid;
  final List<ZfsInfo> zfs;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.layers_outlined,
      title: 'RAID и ZFS',
      child: Column(
        children: [
          for (final item in raid)
            _InfoRow(
              label: item.name,
              value:
                  '${item.level} · ${item.state} · ${item.devices} устройств'
                  '${item.failed > 0 ? ' · ошибок: ${item.failed}' : ''}',
            ),
          for (final item in zfs)
            _InfoRow(
              label: item.name,
              value:
                  '${item.state} · ${formatBytes(item.allocBytes)} / '
                  '${formatBytes(item.sizeBytes)}',
            ),
        ],
      ),
    );
  }
}

class _ServicesCard extends ConsumerWidget {
  const _ServicesCard({required this.services});

  final List<ServiceInfo> services;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final failed = services
        .where((service) => service.active != 'active')
        .toList(growable: false);

    return _SectionCard(
      icon: Icons.miscellaneous_services_outlined,
      title: 'Systemd',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            failed.isEmpty
                ? 'Все сервисы активны (${services.length})'
                : 'Неактивных сервисов: ${failed.length} из ${services.length}',
            style: theme.textTheme.bodyMedium,
          ),
          if (failed.isNotEmpty) ...[
            const SizedBox(height: 4),
            for (final service in failed.take(15))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: service.active == 'failed'
                          ? theme.colorScheme.error
                          : theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        service.description.isEmpty
                            ? service.name
                            : '${service.name} · ${service.description}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(service.active, style: theme.textTheme.bodySmall),
                    PopupMenuButton<String>(
                      tooltip: 'Действия',
                      icon: const Icon(Icons.more_vert, size: 18),
                      padding: EdgeInsets.zero,
                      onSelected: (value) {
                        if (value == 'restart') {
                          _restart(context, ref, service);
                        } else if (value == 'logs') {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ServiceLogsScreen(serviceName: service.name),
                            ),
                          );
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'restart',
                          child: Text('Перезапустить'),
                        ),
                        PopupMenuItem(value: 'logs', child: Text('Логи')),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _restart(
    BuildContext context,
    WidgetRef ref,
    ServiceInfo service,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Перезапустить ${service.name}?'),
        content: const Text('Сервис будет остановлен и запущен заново.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Перезапустить'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final controller = ref.read(connectionControllerProvider.notifier);
      await controller.serviceAction(service.name, 'restart');
      await controller.refresh();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Команда отправлена: ${service.name}')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Не удалось: $error')));
    }
  }
}
