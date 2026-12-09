import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';

class ServiceLogsScreen extends ConsumerStatefulWidget {
  const ServiceLogsScreen({super.key, required this.serviceName});

  final String serviceName;

  @override
  ConsumerState<ServiceLogsScreen> createState() => _ServiceLogsScreenState();
}

class _ServiceLogsScreenState extends ConsumerState<ServiceLogsScreen> {
  int _lines = 200;
  String? _logs;
  String? _error;
  bool _loading = false;
  bool _autoRefresh = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _setAutoRefresh(bool value) {
    setState(() => _autoRefresh = value);
    _timer?.cancel();
    if (value) {
      _timer = Timer.periodic(const Duration(seconds: 3), (_) {
        _load();
      });
    }
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final logs = await ref
          .read(connectionControllerProvider.notifier)
          .serviceLogs(widget.serviceName, lines: _lines);
      if (!mounted) return;
      setState(() {
        _logs = logs;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  void _setLines(int lines) {
    if (_lines == lines) return;
    setState(() => _lines = lines);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Логи · ${widget.serviceName}'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final lines in [100, 500, 1000])
                ChoiceChip(
                  label: Text('$lines строк'),
                  selected: _lines == lines,
                  onSelected: (_) => _setLines(lines),
                ),
              FilterChip(
                label: const Text('Автообновление'),
                selected: _autoRefresh,
                onSelected: _setAutoRefresh,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: _buildLogs(theme),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogs(ThemeData theme) {
    if (_loading) {
      return const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Column(
        children: [
          Text(
            'Не удалось загрузить логи:\n$_error',
            style: TextStyle(color: theme.colorScheme.error),
          ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: _load, child: const Text('Повторить')),
        ],
      );
    }

    final logs = _logs ?? '';
    return SelectableText(
      logs.isEmpty ? 'Логи пусты' : logs,
      style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
    );
  }
}
