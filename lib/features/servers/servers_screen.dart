import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../core/models/server_profile.dart';
import '../../shared/format.dart';
import '../connection/connection_screen.dart';
import '../diagnostics/diagnostics_screen.dart';
import '../pairing/pairing_screen.dart';
import '../settings/settings_screen.dart';

class ServersScreen extends ConsumerStatefulWidget {
  const ServersScreen({super.key});

  @override
  ConsumerState<ServersScreen> createState() => _ServersScreenState();
}

class _ServersScreenState extends ConsumerState<ServersScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = ref.read(connectionControllerProvider.notifier);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      controller.pause();
    } else if (state == AppLifecycleState.resumed) {
      controller.resume();
    }
  }

  Future<void> _addServer() async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const PairingScreen()));
  }

  Future<void> _connect(ServerProfile server) async {
    unawaited(
      ref.read(connectionControllerProvider.notifier).connectToServer(server),
    );
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ConnectionScreen()));
  }

  Future<void> _diagnostics(ServerProfile server) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DiagnosticsScreen(server: server),
      ),
    );
  }

  Future<void> _delete(ServerProfile server) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Удалить сервер?'),
          content: Text(
            'Сервер «${server.name}» и его локальная история будут удалены.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;

    final state = ref.read(connectionControllerProvider);
    final activeServer = switch (state) {
      ConnectionConnected(:final server) => server,
      ConnectionOffline(:final server) => server,
      _ => null,
    };
    if (activeServer?.id == server.id) {
      ref.read(connectionControllerProvider.notifier).disconnect();
    }
    await ref.read(serverRepositoryProvider).deleteServer(server.id);
  }

  @override
  Widget build(BuildContext context) {
    final servers = ref.watch(serverListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beholder'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
            },
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Настройки',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addServer,
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Добавить сервер'),
      ),
      body: servers.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ServersError(
          message: 'Не удалось загрузить серверы: $error',
          onRetry: () => ref.invalidate(serverListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const _EmptyServers();
          }

          return Scrollbar(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                96 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              children: [
                for (final server in items)
                  _ServerCard(
                    server: server,
                    onTap: () => _connect(server),
                    onDiagnostics: () => _diagnostics(server),
                    onDelete: () => _delete(server),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EmptyServers extends StatelessWidget {
  const _EmptyServers();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.dns_outlined,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('Нет серверов', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text(
              'Нажмите «Добавить сервер» внизу и отсканируйте QR-код '
              'из beholder pair или вставьте payload вручную.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ServersError extends StatelessWidget {
  const _ServersError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }
}

class _ServerCard extends StatelessWidget {
  const _ServerCard({
    required this.server,
    required this.onTap,
    required this.onDiagnostics,
    required this.onDelete,
  });

  final ServerProfile server;
  final VoidCallback onTap;
  final VoidCallback onDiagnostics;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Icon(server.selected ? Icons.check : Icons.dns_outlined),
        ),
        title: Text(server.displayName),
        subtitle: Text(
          '${server.address} · ${formatLastSeen(server.lastSeen)}',
        ),
        trailing: PopupMenuButton<String>(
          tooltip: 'Действия',
          onSelected: (value) {
            if (value == 'diagnostics') onDiagnostics();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'diagnostics',
              child: Text('Диагностика'),
            ),
            const PopupMenuItem(value: 'delete', child: Text('Удалить')),
          ],
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: server.selected
              ? BorderSide(color: theme.colorScheme.primary, width: 1)
              : BorderSide.none,
        ),
      ),
    );
  }
}
