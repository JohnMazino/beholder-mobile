import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/storage/app_database.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({
    super.key,
    required this.serverId,
    required this.serverName,
  });

  final String serverId;
  final String serverName;

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  bool _activeOnly = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final alerts = ref.watch(alertsProvider(widget.serverId));

    return Scaffold(
      appBar: AppBar(
        title: Text('Алерты · ${widget.serverName}'),
        actions: [
          IconButton(
            onPressed: _clear,
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Очистить историю алертов',
          ),
        ],
      ),
      body: alerts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Не удалось загрузить алерты: $error')),
        data: (items) {
          final visible = _activeOnly
              ? items.where((item) => item.resolvedAt == null).toList()
              : items;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Только активные'),
                      selected: _activeOnly,
                      onSelected: (value) {
                        setState(() => _activeOnly = value);
                      },
                    ),
                    const Spacer(),
                    Text(
                      '${visible.length} из ${items.length}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 80),
                          Center(
                            child: Text(
                              items.isEmpty
                                  ? 'Алертов пока не было'
                                  : 'Активных алертов нет',
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          8,
                          16,
                          16 + MediaQuery.viewPaddingOf(context).bottom,
                        ),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          return _AlertCard(alert: visible[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Очистить историю алертов?'),
        content: Text(
          'Все записи сервера «${widget.serverName}» будут удалены.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Очистить'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(serverRepositoryProvider).clearAlerts(widget.serverId);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('История алертов очищена')));
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final AlertRecord alert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final critical = alert.level == 'critical';
    final color = critical ? theme.colorScheme.error : Colors.orange;
    final resolved = alert.resolvedAt != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              critical ? Icons.error_outline : Icons.warning_amber_outlined,
              color: color,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          alert.metric,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      if (resolved)
                        Text(
                          'решён',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.green,
                          ),
                        )
                      else
                        Text(
                          'активен',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: color,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(alert.message, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 6),
                  Text(
                    _formatTimestamp(alert.timestamp),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (alert.resolvedAt != null)
                    Text(
                      'решён ${_formatTimestamp(alert.resolvedAt!)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatTimestamp(DateTime value) {
  final local = value.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(local.day)}.${two(local.month)}'
      ' ${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
}
