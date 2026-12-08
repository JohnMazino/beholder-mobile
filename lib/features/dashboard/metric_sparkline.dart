import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Accumulates the last values of a metric and draws a compact sparkline.
///
/// A new value is appended only when [timestamp] changes, so repeated builds
/// with the same snapshot do not distort the line.
class MetricSparkline extends StatefulWidget {
  const MetricSparkline({
    super.key,
    required this.value,
    required this.timestamp,
    this.color,
    this.maxValue,
    this.points = 60,
  });

  final double value;
  final DateTime timestamp;
  final Color? color;
  final double? maxValue;
  final int points;

  @override
  State<MetricSparkline> createState() => _MetricSparklineState();
}

class _MetricSparklineState extends State<MetricSparkline> {
  final List<double> _values = [];
  DateTime? _lastTimestamp;

  @override
  void initState() {
    super.initState();
    _push();
  }

  @override
  void didUpdateWidget(covariant MetricSparkline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.timestamp != _lastTimestamp || widget.value != _values.last) {
      _push();
    }
  }

  void _push() {
    if (widget.timestamp == _lastTimestamp && _values.isNotEmpty) {
      _values[_values.length - 1] = widget.value;
      return;
    }
    _values.add(widget.value);
    if (_values.length > widget.points) {
      _values.removeAt(0);
    }
    _lastTimestamp = widget.timestamp;
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: 36,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(
          values: List<double>.unmodifiable(_values),
          color: color,
          maxValue: widget.maxValue,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.values,
    required this.color,
    required this.maxValue,
  });

  final List<double> values;
  final Color color;
  final double? maxValue;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width <= 0 || size.height <= 0) return;

    final max = math.max(maxValue ?? values.reduce(math.max), 0.0001);
    final step = values.length == 1 ? 0.0 : size.width / (values.length - 1);

    Offset pointAt(int index) {
      final value = values[index].clamp(0, max) / max;
      return Offset(index * step, size.height - value * size.height);
    }

    final path = Path()..moveTo(pointAt(0).dx, pointAt(0).dy);
    for (var index = 1; index < values.length; index++) {
      final point = pointAt(index);
      path.lineTo(point.dx, point.dy);
    }

    if (values.length == 1) {
      canvas.drawCircle(pointAt(0), 2, Paint()..color = color);
      return;
    }

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.18), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.values.length != values.length ||
        oldDelegate.color != color ||
        oldDelegate.maxValue != maxValue ||
        (values.isNotEmpty &&
            oldDelegate.values.isNotEmpty &&
            oldDelegate.values.last != values.last);
  }
}
