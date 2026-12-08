import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/models/history_point.dart';
import 'history_chart.dart';

enum HistoryRange {
  fifteenMinutes('15м', Duration(minutes: 15)),
  hour('1ч', Duration(hours: 1)),
  sixHours('6ч', Duration(hours: 6)),
  twelveHours('12ч', Duration(hours: 12)),
  day('24ч', Duration(days: 1)),
  week('7д', Duration(days: 7)),
  month('30д', Duration(days: 30));

  const HistoryRange(this.label, this.duration);

  final String label;
  final Duration duration;
}

class HistorySection extends ConsumerStatefulWidget {
  const HistorySection({
    super.key,
    required this.serverId,
    required this.refreshKey,
  });

  final String serverId;
  final DateTime refreshKey;

  @override
  ConsumerState<HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends ConsumerState<HistorySection> {
  HistoryRange _range = HistoryRange.day;
  HistoryMetric _metric = HistoryMetric.cpu;
  Future<List<HistoryPoint>>? _future;
  DateTime? _lastLoadAt;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
    _lastLoadAt = DateTime.now();
  }

  @override
  void didUpdateWidget(covariant HistorySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.serverId != widget.serverId) {
      _reload();
      return;
    }
    final last = _lastLoadAt;
    if (last == null ||
        DateTime.now().difference(last) >= const Duration(seconds: 10)) {
      _reload();
    }
  }

  Future<List<HistoryPoint>> _fetch() {
    final since = DateTime.now().toUtc().subtract(_range.duration);
    return ref
        .read(serverRepositoryProvider)
        .historyPoints(widget.serverId, since: since);
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _future = _fetch();
      _lastLoadAt = DateTime.now();
    });
  }

  void _setRange(HistoryRange range) {
    if (_range == range) return;
    setState(() {
      _range = range;
      _future = _fetch();
      _lastLoadAt = DateTime.now();
    });
  }

  void _setMetric(HistoryMetric metric) {
    if (_metric == metric) return;
    setState(() => _metric = metric);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('История', style: theme.textTheme.titleMedium),
                const Spacer(),
                IconButton(
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Обновить историю',
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final range in HistoryRange.values)
                  ChoiceChip(
                    label: Text(range.label),
                    selected: _range == range,
                    onSelected: (_) => _setRange(range),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final metric in HistoryMetric.values)
                  FilterChip(
                    label: Text(metric.label),
                    selected: _metric == metric,
                    onSelected: (_) => _setMetric(metric),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<HistoryPoint>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 190,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return SizedBox(
                    height: 120,
                    child: Center(
                      child: Text(
                        'Не удалось загрузить историю: ${snapshot.error}',
                      ),
                    ),
                  );
                }

                final points = snapshot.data ?? const <HistoryPoint>[];
                if (!_metric.hasData(points)) {
                  return SizedBox(
                    height: 120,
                    child: Center(
                      child: Text(_emptyMessage(), textAlign: TextAlign.center),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HistoryChart(points: points, metric: _metric),
                    const SizedBox(height: 8),
                    HistoryLegend(metric: _metric, points: points),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _emptyMessage() {
    return switch (_metric) {
      HistoryMetric.gpu => 'GPU не обнаружен или данных пока нет.',
      HistoryMetric.swap => 'Swap не используется или данных пока нет.',
      _ => 'Данных пока нет.\nТочки сохраняются раз в 10 секунд.',
    };
  }
}
