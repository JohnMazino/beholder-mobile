import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../core/models/metrics.dart';
import '../../shared/format.dart';

class NetworkScreen extends ConsumerWidget {
  const NetworkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = snapshotOf(ref.watch(connectionControllerProvider));
    if (snapshot == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Сеть')),
        body: const Center(child: Text('Нет активного подключения')),
      );
    }

    final interfaces = [...snapshot.network]
      ..sort((a, b) {
        if (a.up != b.up) return a.up ? -1 : 1;
        return a.iface.compareTo(b.iface);
      });
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Сеть')),
      body: interfaces.isEmpty
          ? const Center(child: Text('Интерфейсы не обнаружены'))
          : ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              children: [
                for (final item in interfaces) _InterfaceCard(interface: item),
                const SizedBox(height: 8),
                Text(
                  'Суммарно: ↓ ${formatRate(snapshot.totalNetworkRxPerSec)}  '
                  '↑ ${formatRate(snapshot.totalNetworkTxPerSec)}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
    );
  }
}

class _InterfaceCard extends StatelessWidget {
  const _InterfaceCard({required this.interface});

  final NetworkInfo interface;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final up = interface.up;
    final errors = interface.errin + interface.errout;
    final drops = interface.dropin + interface.dropout;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  up ? Icons.wifi : Icons.wifi_off,
                  color: up ? Colors.green : theme.colorScheme.outline,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    interface.iface,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  up ? 'up' : 'down',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: up ? Colors.green : theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '↓ ${formatRate(interface.rxBytesPerSec)}',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Expanded(
                  child: Text(
                    '↑ ${formatRate(interface.txBytesPerSec)}',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'всего: ↓ ${formatBytes(interface.rxTotalBytes)} · '
              '↑ ${formatBytes(interface.txTotalBytes)}',
              style: theme.textTheme.bodySmall,
            ),
            Text(
              'MTU ${interface.mtu}'
              '${interface.mac.isNotEmpty ? ' · ${interface.mac}' : ''}'
              ' · ошибки $errors · потери $drops',
              style: theme.textTheme.bodySmall?.copyWith(
                color: errors + drops > 0
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
