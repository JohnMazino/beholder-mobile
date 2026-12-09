import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../core/models/metrics.dart';
import '../../shared/format.dart';

class ContainerDetailScreen extends ConsumerStatefulWidget {
  const ContainerDetailScreen({
    super.key,
    required this.containerId,
    required this.containerName,
  });

  final String containerId;
  final String containerName;

  @override
  ConsumerState<ContainerDetailScreen> createState() =>
      _ContainerDetailScreenState();
}

class _ContainerDetailScreenState extends ConsumerState<ContainerDetailScreen> {
  int _tail = 200;
  String? _logs;
  String? _logsError;
  bool _logsLoading = false;
  bool _actionLoading = false;
  bool _autoRefresh = false;
  Timer? _logsTimer;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  @override
  void dispose() {
    _logsTimer?.cancel();
    super.dispose();
  }

  void _setAutoRefresh(bool value) {
    setState(() => _autoRefresh = value);
    _logsTimer?.cancel();
    if (value) {
      _logsTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        _loadLogs();
      });
    }
  }

  Future<void> _loadLogs() async {
    if (_logsLoading) return;
    setState(() {
      _logsLoading = true;
      _logsError = null;
    });

    try {
      final logs = await ref
          .read(connectionControllerProvider.notifier)
          .dockerLogs(widget.containerId, tail: _tail);
      if (!mounted) return;
      setState(() {
        _logs = logs;
        _logsLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _logsError = error.toString();
        _logsLoading = false;
      });
    }
  }

  void _setTail(int tail) {
    if (_tail == tail) return;
    setState(() => _tail = tail);
    _loadLogs();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = snapshotOf(ref.watch(connectionControllerProvider));
    final container = snapshot == null
        ? null
        : _findContainer(snapshot.docker, widget.containerId);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(container?.name ?? widget.containerName),
        actions: [
          IconButton(
            onPressed: _logsLoading ? null : _loadLogs,
            icon: const Icon(Icons.refresh),
            tooltip: 'Обновить логи',
          ),
        ],
      ),
      body: Scrollbar(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          children: [
            if (container == null)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Контейнер не найден в последнем снимке.'),
                ),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            container.isRunning
                                ? Icons.play_circle_outline
                                : Icons.stop_circle_outlined,
                            color: container.isRunning
                                ? Colors.green
                                : theme.colorScheme.outline,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${container.state} · ${container.image}',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      if (container.health.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text('Health: ${container.health}'),
                      ],
                      const SizedBox(height: 12),
                      _InfoLine(
                        label: 'CPU',
                        value: formatPercent(container.cpuPercent),
                      ),
                      _InfoLine(
                        label: 'RAM',
                        value:
                            '${formatBytes(container.memUsed)} / '
                            '${formatBytes(container.memLimit)} '
                            '(${formatPercent(container.memPercent)})',
                      ),
                      _InfoLine(
                        label: 'Сеть',
                        value:
                            'rx ${formatBytes(container.netRxBytes)} · '
                            'tx ${formatBytes(container.netTxBytes)}',
                      ),
                      _InfoLine(
                        label: 'Block I/O',
                        value:
                            'read ${formatBytes(container.blockRead)} · '
                            'write ${formatBytes(container.blockWrite)}',
                      ),
                      _InfoLine(label: 'PIDs', value: '${container.pids}'),
                      _InfoLine(
                        label: 'Restarts',
                        value: '${container.restartCount}',
                      ),
                      _InfoLine(
                        label: 'Uptime',
                        value: formatUptime(container.uptimeSec),
                      ),
                      if (_actionLoading) ...[
                        const SizedBox(height: 12),
                        const LinearProgressIndicator(),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (container.isRunning) ...[
                            OutlinedButton.icon(
                              onPressed: _actionLoading
                                  ? null
                                  : () => _runAction('stop'),
                              icon: const Icon(Icons.stop),
                              label: const Text('Остановить'),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: _actionLoading
                                  ? null
                                  : () => _runAction('restart'),
                              icon: const Icon(Icons.restart_alt),
                              label: const Text('Перезапустить'),
                            ),
                          ] else
                            FilledButton.icon(
                              onPressed: _actionLoading
                                  ? null
                                  : () => _runAction('start'),
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Запустить'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final tail in [100, 500, 1000])
                  ChoiceChip(
                    label: Text('$tail строк'),
                    selected: _tail == tail,
                    onSelected: (_) => _setTail(tail),
                  ),
                FilterChip(
                  label: const Text('Автообновление'),
                  selected: _autoRefresh,
                  onSelected: _setAutoRefresh,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _buildLogs(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _runAction(String action) async {
    final label = switch (action) {
      'start' => 'Запустить',
      'stop' => 'Остановить',
      'restart' => 'Перезапустить',
      _ => action,
    };
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$label контейнер?'),
        content: Text('${widget.containerName} · $action'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(label),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _actionLoading = true);
    try {
      final controller = ref.read(connectionControllerProvider.notifier);
      await controller.dockerAction(widget.containerId, action);
      await controller.refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$label: готово')));
      _loadLogs();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Не удалось: $error')));
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Widget _buildLogs(BuildContext context) {
    if (_logsLoading) {
      return const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_logsError != null) {
      return Column(
        children: [
          Text(
            'Не удалось загрузить логи:\n$_logsError',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: _loadLogs, child: const Text('Повторить')),
        ],
      );
    }

    final logs = _logs ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Последние $_tail строк',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420),
          child: SingleChildScrollView(
            child: SelectableText(
              logs.isEmpty ? 'Логи пусты' : logs,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  ContainerInfo? _findContainer(DockerInfo docker, String id) {
    for (final container in docker.containers) {
      if (container.id == id || container.name == id) return container;
    }
    return null;
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
