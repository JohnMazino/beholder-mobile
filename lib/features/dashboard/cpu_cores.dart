import 'package:material_ui/material_ui.dart';

import '../../shared/format.dart';

/// Compact grid of per-core CPU load bars.
class CpuCoresGrid extends StatelessWidget {
  const CpuCoresGrid({super.key, required this.perCore, this.width = 150});

  final List<double> perCore;
  final double width;

  @override
  Widget build(BuildContext context) {
    if (perCore.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        for (var index = 0; index < perCore.length; index++)
          SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('CPU $index', style: theme.textTheme.bodySmall),
                    const Spacer(),
                    Text(
                      formatPercent(perCore[index]),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                LinearProgressIndicator(
                  value: (perCore[index] / 100).clamp(0, 1),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
