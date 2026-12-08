import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../core/models/metrics.dart';
import '../../shared/format.dart';

enum ProcessSort { cpu, memory }

class ProcessesScreen extends ConsumerStatefulWidget {
  const ProcessesScreen({super.key});

  @override
  ConsumerState<ProcessesScreen> createState() => _ProcessesScreenState();
}

class _ProcessesScreenState extends ConsumerState<ProcessesScreen> {
  final _search = TextEditingController();
  ProcessSort _sort = ProcessSort.cpu;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(connectionControllerProvider);
    if (state is! ConnectionConnected) {
      return Scaffold(
        appBar: AppBar(title: const Text('Процессы')),
        body: const Center(child: Text('Нет активного подключения')),
      );
    }

    final query = _search.text.trim().toLowerCase();
    final filtered =
        state.snapshot.processes.where((process) {
          if (query.isEmpty) return true;
          return process.name.toLowerCase().contains(query) ||
              process.commandLine.toLowerCase().contains(query) ||
              '${process.pid}'.contains(query);
        }).toList()..sort(
          (a, b) => _sort == ProcessSort.cpu
              ? b.cpuPercent.compareTo(a.cpuPercent)
              : b.memoryPercent.compareTo(a.memoryPercent),
        );
    final total = state.snapshot.processes.length;

    return Scaffold(
      appBar: AppBar(title: Text('Процессы ($total)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Имя, команда или pid',
                isDense: true,
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close),
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  '${filtered.length} из $total',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                SegmentedButton<ProcessSort>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  segments: const [
                    ButtonSegment(value: ProcessSort.cpu, label: Text('CPU')),
                    ButtonSegment(
                      value: ProcessSort.memory,
                      label: Text('RAM'),
                    ),
                  ],
                  selected: {_sort},
                  onSelectionChanged: (selection) {
                    setState(() => _sort = selection.first);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(connectionControllerProvider.notifier).refresh(),
              child: filtered.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 80),
                        Center(child: Text('Процессы не найдены')),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        8,
                        0,
                        8,
                        16 + MediaQuery.viewPaddingOf(context).bottom,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final process = filtered[index];
                        return _ProcessTile(
                          process: process,
                          index: index + 1,
                          sort: _sort,
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProcessTile extends StatelessWidget {
  const _ProcessTile({
    required this.process,
    required this.index,
    required this.sort,
  });

  final ProcessInfo process;
  final int index;
  final ProcessSort sort;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = sort == ProcessSort.cpu
        ? '${process.cpuPercent.toStringAsFixed(1)}%'
        : formatPercent(process.memoryPercent);
    final secondary = sort == ProcessSort.cpu
        ? 'RAM ${formatPercent(process.memoryPercent)}'
        : 'CPU ${process.cpuPercent.toStringAsFixed(1)}%';

    return ListTile(
      onTap: () => _showDetails(context),
      leading: SizedBox(
        width: 28,
        child: Text(
          '$index',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      title: Text(
        '${process.name} · pid ${process.pid}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        process.commandLine.isEmpty
            ? '$secondary · ${formatBytes(process.rssBytes)}'
            : process.commandLine,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            primary,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            secondary,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  void _showDetails(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(process.name, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              _DetailRow(label: 'PID', value: '${process.pid}'),
              _DetailRow(
                label: 'CPU',
                value: '${process.cpuPercent.toStringAsFixed(1)}%',
              ),
              _DetailRow(
                label: 'RAM',
                value: formatPercent(process.memoryPercent),
              ),
              _DetailRow(label: 'RSS', value: formatBytes(process.rssBytes)),
              const SizedBox(height: 12),
              Text('Командная строка', style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: SingleChildScrollView(
                  child: SelectableText(
                    process.commandLine.isEmpty ? '—' : process.commandLine,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 70,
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
