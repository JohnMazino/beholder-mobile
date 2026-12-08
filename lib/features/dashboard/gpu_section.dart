import 'package:material_ui/material_ui.dart';

import '../../core/models/metrics.dart';
import '../../shared/format.dart';

class GpuSection extends StatelessWidget {
  const GpuSection({super.key, required this.gpus, this.onOpen});

  final List<GpuInfo> gpus;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.videogame_asset_outlined),
                const SizedBox(width: 12),
                Text('GPU', style: theme.textTheme.titleMedium),
                const Spacer(),
                Text('${gpus.length}', style: theme.textTheme.labelLarge),
                if (onOpen != null)
                  IconButton(
                    onPressed: onOpen,
                    icon: const Icon(Icons.chevron_right),
                    tooltip: 'Подробнее о GPU',
                  ),
              ],
            ),
            if (gpus.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('GPU не обнаружен'),
              )
            else
              for (final gpu in gpus)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              gpu.name.isEmpty
                                  ? '${gpu.vendor} GPU ${gpu.index}'
                                  : gpu.name,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                          Text(
                            gpu.busyPercent == null
                                ? 'n/a'
                                : formatPercent(gpu.busyPercent!),
                            style: theme.textTheme.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(gpu.vendor, style: theme.textTheme.bodySmall),
                          const SizedBox(width: 12),
                          if (gpu.tempC != null)
                            Text(
                              '${gpu.tempC!.toStringAsFixed(1)}°C',
                              style: theme.textTheme.bodySmall,
                            ),
                          if (gpu.memTotal > 0) ...[
                            const SizedBox(width: 12),
                            Text(
                              '${formatBytes(gpu.memUsed)} / ${formatBytes(gpu.memTotal)}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                      if (gpu.busyPercent != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: LinearProgressIndicator(
                            value: gpu.busyPercent! / 100,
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
