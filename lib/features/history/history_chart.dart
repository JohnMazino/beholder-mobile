import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/models/history_point.dart';
import '../../shared/format.dart';

enum HistoryMetric {
  cpu('CPU', Color(0xFF7C3AED)),
  memory('RAM', Color(0xFF3B82F6)),
  swap('Swap', Color(0xFFEC4899)),
  disk('Диск', Color(0xFFF59E0B)),
  network('Сеть', Color(0xFF10B981)),
  gpu('GPU', Color(0xFFEF4444));

  const HistoryMetric(this.label, this.color);

  final String label;
  final Color color;

  bool get isBytes => this == HistoryMetric.network;

  List<HistorySeries> seriesFor(List<HistoryPoint> points) {
    return switch (this) {
      HistoryMetric.cpu => [
        HistorySeries(
          label: 'CPU',
          color: color,
          values: points.map((point) => point.cpuPercent).toList(),
        ),
      ],
      HistoryMetric.memory => [
        HistorySeries(
          label: 'RAM',
          color: color,
          values: points.map((point) => point.memPercent).toList(),
        ),
      ],
      HistoryMetric.swap => [
        HistorySeries(
          label: 'Swap',
          color: color,
          values: points.map((point) => point.swapPercent).toList(),
        ),
      ],
      HistoryMetric.disk => [
        HistorySeries(
          label: 'Диск',
          color: color,
          values: points.map((point) => point.diskPercent).toList(),
        ),
      ],
      HistoryMetric.network => [
        HistorySeries(
          label: '↓ входящий',
          color: color,
          values: points.map((point) => point.netRxPerSec).toList(),
        ),
        HistorySeries(
          label: '↑ исходящий',
          color: const Color(0xFF3B82F6),
          values: points.map((point) => point.netTxPerSec).toList(),
        ),
      ],
      HistoryMetric.gpu => [
        HistorySeries(
          label: 'GPU',
          color: color,
          values: points.map((point) => point.gpuPercent ?? 0).toList(),
        ),
      ],
    };
  }

  bool hasData(List<HistoryPoint> points) {
    return switch (this) {
      HistoryMetric.gpu => points.any((point) => point.gpuPercent != null),
      HistoryMetric.swap => points.any((point) => point.swapPercent > 0),
      _ => points.isNotEmpty,
    };
  }
}

class HistorySeries {
  const HistorySeries({
    required this.label,
    required this.color,
    required this.values,
  });

  final String label;
  final Color color;
  final List<double> values;
}

class HistoryChart extends StatelessWidget {
  const HistoryChart({super.key, required this.points, required this.metric});

  final List<HistoryPoint> points;
  final HistoryMetric metric;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final series = metric.seriesFor(points);

    return SizedBox(
      height: 190,
      width: double.infinity,
      child: CustomPaint(
        painter: _HistoryPainter(
          series: series,
          isBytes: metric.isBytes,
          gridColor: theme.colorScheme.outlineVariant,
          labelColor: theme.colorScheme.onSurfaceVariant,
          labelStyle:
              theme.textTheme.bodySmall ?? const TextStyle(fontSize: 10),
        ),
      ),
    );
  }
}

class HistoryLegend extends StatelessWidget {
  const HistoryLegend({super.key, required this.metric, required this.points});

  final HistoryMetric metric;
  final List<HistoryPoint> points;

  @override
  Widget build(BuildContext context) {
    final series = metric.seriesFor(points);
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (final item in series)
          _LegendItem(color: item.color, label: item.label),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

class _HistoryPainter extends CustomPainter {
  _HistoryPainter({
    required this.series,
    required this.isBytes,
    required this.gridColor,
    required this.labelColor,
    required this.labelStyle,
  });

  final List<HistorySeries> series;
  final bool isBytes;
  final Color gridColor;
  final Color labelColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 8.0;
    const bottom = 8.0;
    const right = 8.0;
    final left = isBytes ? 52.0 : 36.0;
    final chartWidth = math.max(0.0, size.width - left - right).toDouble();
    final chartHeight = math.max(0.0, size.height - top - bottom).toDouble();
    if (chartWidth <= 0 || chartHeight <= 0) return;

    final maxValue = _maxValue();
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (final fraction in [0.0, 0.5, 1.0]) {
      final y = top + chartHeight * (1 - fraction);
      canvas.drawLine(Offset(left, y), Offset(left + chartWidth, y), gridPaint);
      final value = maxValue * fraction;
      _paintLabel(
        canvas,
        isBytes ? formatRate(value) : '${(value * 100).round()}%',
        Offset(0, y - 6),
        left - 4,
      );
    }

    final pointCount = series.isEmpty
        ? 0
        : series.map((item) => item.values.length).reduce(math.max);
    if (pointCount == 0) return;

    Offset pointAt(int seriesIndex, int index, double value) {
      final values = series[seriesIndex].values;
      final x = values.length == 1
          ? left + chartWidth / 2
          : left + chartWidth * index / (values.length - 1);
      final normalized = (value.clamp(0, maxValue)) / maxValue;
      return Offset(x, top + chartHeight * (1 - normalized));
    }

    for (var seriesIndex = 0; seriesIndex < series.length; seriesIndex++) {
      final item = series[seriesIndex];
      if (item.values.isEmpty) continue;
      final paint = Paint()
        ..color = item.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      if (item.values.length == 1) {
        canvas.drawCircle(
          pointAt(seriesIndex, 0, item.values.first),
          3,
          Paint()..color = item.color,
        );
        continue;
      }

      final path = Path();
      for (var index = 0; index < item.values.length; index++) {
        final point = pointAt(seriesIndex, index, item.values[index]);
        if (index == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  double _maxValue() {
    if (!isBytes) return 100;
    var max = 1.0;
    for (final item in series) {
      for (final value in item.values) {
        if (value > max) max = value;
      }
    }
    return max;
  }

  void _paintLabel(Canvas canvas, String text, Offset offset, double maxWidth) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(color: labelColor),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: math.max(maxWidth, 1));
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _HistoryPainter oldDelegate) {
    if (series.length != oldDelegate.series.length) return true;
    for (var index = 0; index < series.length; index++) {
      final a = series[index].values;
      final b = oldDelegate.series[index].values;
      if (a.length != b.length) return true;
      if (a.isNotEmpty &&
          b.isNotEmpty &&
          (a.last != b.last || a.first != b.first)) {
        return true;
      }
    }
    return false;
  }
}
