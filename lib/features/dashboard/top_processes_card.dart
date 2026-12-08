import 'package:material_ui/material_ui.dart';

import '../../core/models/metrics.dart';
import '../../shared/format.dart';

enum _ProcessSort { cpu, memory }

class TopProcessesCard extends StatefulWidget {
  const TopProcessesCard({super.key, required this.processes, this.onOpen});

  final List<ProcessInfo> processes;
  final VoidCallback? onOpen;

  @override
  State<TopProcessesCard> createState() => _TopProcessesCardState();
}

class _TopProcessesCardState extends State<TopProcessesCard> {
  _ProcessSort _sort = _ProcessSort.cpu;

  @override
  Widget build(BuildContext context) {
    if (widget.processes.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final sorted = [...widget.processes]
      ..sort(
        (a, b) => _sort == _ProcessSort.cpu
            ? b.cpuPercent.compareTo(a.cpuPercent)
            : b.memoryPercent.compareTo(a.memoryPercent),
      );
    final top = sorted.take(6).toList(growable: false);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.list_alt_outlined),
                const SizedBox(width: 12),
                Text('Процессы', style: theme.textTheme.titleMedium),
                const Spacer(),
                SegmentedButton<_ProcessSort>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  segments: const [
                    ButtonSegment(value: _ProcessSort.cpu, label: Text('CPU')),
                    ButtonSegment(
                      value: _ProcessSort.memory,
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
            const SizedBox(height: 4),
            for (var index = 0; index < top.length; index++)
              _ProcessRow(index: index + 1, process: top[index], sort: _sort),
            if (widget.onOpen != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: widget.onOpen,
                  icon: const Icon(Icons.chevron_right),
                  label: Text('Все процессы (${widget.processes.length})'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProcessRow extends StatelessWidget {
  const _ProcessRow({
    required this.index,
    required this.process,
    required this.sort,
  });

  final int index;
  final ProcessInfo process;
  final _ProcessSort sort;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = sort == _ProcessSort.cpu
        ? '${process.cpuPercent.toStringAsFixed(1)}%'
        : formatPercent(process.memoryPercent);
    final secondary = sort == _ProcessSort.cpu
        ? 'RAM ${formatPercent(process.memoryPercent)}'
        : 'CPU ${process.cpuPercent.toStringAsFixed(1)}%';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: Text(
              '$index',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  process.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'pid ${process.pid} · $secondary · ${formatBytes(process.rssBytes)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            primary,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
