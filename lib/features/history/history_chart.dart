import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/models/history_point.dart';

class HistoryChart extends StatelessWidget {
  const HistoryChart({super.key, required this.points});

  final List<HistoryPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 190,
      width: double.infinity,
      child: CustomPaint(
        painter: _HistoryPainter(
          points: points,
          gridColor: theme.colorScheme.outlineVariant,
          labelColor: theme.colorScheme.onSurfaceVariant,
          labelStyle:
              theme.textTheme.bodySmall ?? const TextStyle(fontSize: 10),
        ),
      ),
    );
  }
}

class _HistoryPainter extends CustomPainter {
  _HistoryPainter({
    required this.points,
    required this.gridColor,
    required this.labelColor,
    required this.labelStyle,
  });

  final List<HistoryPoint> points;
  final Color gridColor;
  final Color labelColor;
  final TextStyle labelStyle;

  static const _cpuColor = Color(0xFF7C3AED);
  static const _memColor = Color(0xFF3B82F6);
  static const _diskColor = Color(0xFFF59E0B);

  @override
  void paint(Canvas canvas, Size size) {
    const left = 34.0;
    const right = 8.0;
    const top = 8.0;
    const bottom = 8.0;
    final chartWidth = math.max(0.0, size.width - left - right).toDouble();
    final chartHeight = math.max(0.0, size.height - top - bottom).toDouble();

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (final value in [0.0, 0.5, 1.0]) {
      final y = top + chartHeight * (1 - value);
      canvas.drawLine(Offset(left, y), Offset(left + chartWidth, y), gridPaint);
      _paintLabel(
        canvas,
        value == 0 ? '0' : '${(value * 100).round()}%',
        Offset(0, y - 6),
        left - 4,
      );
    }

    if (points.isEmpty || chartWidth <= 0 || chartHeight <= 0) return;

    Offset pointAt(int index, double value) {
      final x = points.length == 1
          ? left + chartWidth / 2
          : left + chartWidth * index / (points.length - 1);
      final clamped = value.clamp(0, 100) / 100;
      return Offset(x, top + chartHeight * (1 - clamped));
    }

    void drawSeries(double Function(HistoryPoint) value, Color color) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      if (points.length == 1) {
        canvas.drawCircle(
          pointAt(0, value(points.first)),
          3,
          Paint()..color = color,
        );
        return;
      }

      final path = Path();
      for (var index = 0; index < points.length; index++) {
        final point = pointAt(index, value(points[index]));
        if (index == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      canvas.drawPath(path, paint);
    }

    drawSeries((point) => point.cpuPercent, _cpuColor);
    drawSeries((point) => point.memPercent, _memColor);
    drawSeries((point) => point.diskPercent, _diskColor);
  }

  void _paintLabel(Canvas canvas, String text, Offset offset, double maxWidth) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(color: labelColor),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _HistoryPainter oldDelegate) {
    if (points.length != oldDelegate.points.length) return true;
    if (points.isEmpty) return false;
    return points.first.timestamp != oldDelegate.points.first.timestamp ||
        points.last.timestamp != oldDelegate.points.last.timestamp;
  }
}

class HistoryLegend extends StatelessWidget {
  const HistoryLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        _LegendItem(color: Color(0xFF7C3AED), label: 'CPU'),
        _LegendItem(color: Color(0xFF3B82F6), label: 'RAM'),
        _LegendItem(color: Color(0xFFF59E0B), label: 'Диск'),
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
