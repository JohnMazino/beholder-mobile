import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../shared/format.dart';
import 'cpu_cores.dart';
import 'metric_sparkline.dart';

class CpuScreen extends ConsumerWidget {
  const CpuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(connectionControllerProvider);
    if (state is! ConnectionConnected) {
      return Scaffold(
        appBar: AppBar(title: const Text('CPU')),
        body: const Center(child: Text('Нет активного подключения')),
      );
    }

    final cpu = state.snapshot.cpu;
    final theme = Theme.of(context);
    final maxCore = cpu.perCore.isEmpty
        ? 0.0
        : cpu.perCore.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(title: const Text('CPU')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatPercent(cpu.usagePercent),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'общая загрузка',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: (cpu.usagePercent / 100).clamp(0, 1),
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  const SizedBox(height: 8),
                  MetricSparkline(
                    value: cpu.usagePercent,
                    timestamp: state.snapshot.timestamp,
                    color: theme.colorScheme.primary,
                    maxValue: 100,
                  ),
                  if (cpu.model.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(cpu.model, style: theme.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (cpu.tempC != null)
                    _DetailPill(
                      icon: Icons.thermostat,
                      label: 'Температура',
                      value: '${cpu.tempC!.toStringAsFixed(1)}°C',
                    ),
                  if (cpu.load.isNotEmpty)
                    _DetailPill(
                      icon: Icons.show_chart,
                      label: 'Load average',
                      value: cpu.load
                          .map((value) => value.toStringAsFixed(2))
                          .join(' / '),
                    ),
                  if (cpu.perCore.isNotEmpty)
                    _DetailPill(
                      icon: Icons.grid_view,
                      label: 'Ядер',
                      value: '${cpu.perCore.length}',
                    ),
                  if (cpu.perCore.isNotEmpty)
                    _DetailPill(
                      icon: Icons.speed,
                      label: 'Максимум',
                      value: formatPercent(maxCore),
                    ),
                ],
              ),
            ),
          ),
          if (cpu.perCore.isNotEmpty) ...[
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('По ядрам', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    CpuCoresGrid(perCore: cpu.perCore, width: 160),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailPill extends StatelessWidget {
  const _DetailPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text('$label: ', style: theme.textTheme.bodySmall),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
