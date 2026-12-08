import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../core/models/metrics.dart';
import '../../shared/format.dart';
import 'metric_sparkline.dart';

class GpuScreen extends ConsumerWidget {
  const GpuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(connectionControllerProvider);
    if (state is! ConnectionConnected) {
      return Scaffold(
        appBar: AppBar(title: const Text('GPU')),
        body: const Center(child: Text('Нет активного подключения')),
      );
    }

    final gpus = state.snapshot.gpus;
    return Scaffold(
      appBar: AppBar(title: const Text('GPU')),
      body: gpus.isEmpty
          ? const Center(child: Text('GPU не обнаружен'))
          : ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              children: [
                for (final gpu in gpus)
                  _GpuCard(gpu: gpu, timestamp: state.snapshot.timestamp),
              ],
            ),
    );
  }
}

class _GpuCard extends StatelessWidget {
  const _GpuCard({required this.gpu, required this.timestamp});

  final GpuInfo gpu;
  final DateTime timestamp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasMem = gpu.memTotal > 0;
    final memPercent = hasMem ? gpu.memUsed / gpu.memTotal * 100 : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.videogame_asset_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gpu.name.isEmpty
                            ? '${gpu.vendor} GPU ${gpu.index}'
                            : gpu.name,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '${gpu.vendor} · индекс ${gpu.index}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  gpu.busyPercent == null
                      ? 'n/a'
                      : formatPercent(gpu.busyPercent!),
                  style: theme.textTheme.titleLarge,
                ),
              ],
            ),
            if (gpu.busyPercent != null) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (gpu.busyPercent! / 100).clamp(0, 1),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 4),
              MetricSparkline(
                value: gpu.busyPercent!,
                timestamp: timestamp,
                color: const Color(0xFFEF4444),
                maxValue: 100,
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                if (gpu.tempC != null)
                  _Metric(
                    icon: Icons.thermostat,
                    label: 'Температура',
                    value: '${gpu.tempC!.toStringAsFixed(1)}°C',
                  ),
                if (hasMem) ...[
                  _Metric(
                    icon: Icons.memory,
                    label: 'VRAM',
                    value:
                        '${formatBytes(gpu.memUsed)} / ${formatBytes(gpu.memTotal)}',
                  ),
                  _Metric(
                    icon: Icons.pie_chart_outline,
                    label: 'Занято',
                    value: formatPercent(memPercent),
                  ),
                ],
              ],
            ),
            if (hasMem) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (memPercent / 100).clamp(0, 1),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.primary),
        const SizedBox(width: 4),
        Text('$label: ', style: theme.textTheme.bodySmall),
        Text(
          value,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
