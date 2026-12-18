import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_lock_controller.dart';
import '../../app/providers.dart';
import '../../core/models/server_profile.dart';
import '../../shared/format.dart';
import '../lock/pin_prompt_dialog.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final servers = ref.watch(serverListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          16 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          _SectionTitle('Оформление'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Тема', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final (mode, label, icon) in [
                        (ThemeMode.system, 'Система', Icons.brightness_auto),
                        (ThemeMode.light, 'Светлая', Icons.light_mode_outlined),
                        (ThemeMode.dark, 'Тёмная', Icons.dark_mode_outlined),
                      ])
                        ChoiceChip(
                          avatar: Icon(icon, size: 18),
                          label: Text(label),
                          selected: themeMode == mode,
                          onSelected: (_) {
                            ref.read(themeModeProvider.notifier).setMode(mode);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _SectionTitle('Защита приложения'),
          const _AppLockCard(),
          const SizedBox(height: 8),
          _SectionTitle('Серверы'),
          servers.when(
            data: (items) => items.isEmpty
                ? const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Серверов пока нет'),
                    ),
                  )
                : Column(
                    children: [
                      for (final server in items) _ServerTile(server: server),
                    ],
                  ),
            loading: () => const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (error, _) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Не удалось загрузить серверы: $error'),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _SectionTitle('История'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('Хранение истории'),
                  subtitle: const Text(
                    'Точка каждые 10 секунд, хранение 30 дней. '
                    'Старые записи удаляются автоматически.',
                  ),
                ),
                if (servers.value?.isNotEmpty ?? false)
                  ListTile(
                    leading: Icon(
                      Icons.delete_sweep_outlined,
                      color: theme.colorScheme.error,
                    ),
                    title: Text(
                      'Очистить историю',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    subtitle: Text(_selectedServerLabel(servers.value!)),
                    onTap: () => _clearHistory(context, ref, servers.value!),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _SectionTitle('О приложении'),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Beholder Mobile 0.3.1'),
              subtitle: Text(
                'Протокол: pairing v2, snapshot schema v2. '
                'TLS с пиннингом сертификата.',
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _selectedServerLabel(List<ServerProfile> servers) {
    for (final server in servers) {
      if (server.selected) return server.displayName;
    }
    return servers.first.displayName;
  }

  Future<void> _clearHistory(
    BuildContext context,
    WidgetRef ref,
    List<ServerProfile> servers,
  ) async {
    final server = servers.firstWhere(
      (item) => item.selected,
      orElse: () => servers.first,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Очистить историю?'),
        content: Text(
          'Все сохранённые точки сервера «${server.displayName}» будут удалены.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Очистить'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(serverRepositoryProvider).clearSamples(server.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('История очищена')));
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AppLockCard extends ConsumerWidget {
  const _AppLockCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(appLockControllerProvider);
    final theme = Theme.of(context);

    if (!lock.initialized) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Card(
      child: Column(
        children: [
          if (!lock.enabled)
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Включить защиту'),
              subtitle: const Text('PIN-код из 6 цифр и вход по отпечатку'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _enable(context, ref),
            )
          else ...[
            ListTile(
              leading: const Icon(Icons.pin_outlined),
              title: const Text('Изменить PIN-код'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _changePin(context, ref),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.fingerprint),
              title: const Text('Вход по отпечатку'),
              subtitle: Text(
                lock.biometricAvailable
                    ? 'Быстрая разблокировка отпечатком'
                    : 'Отпечаток не настроен на устройстве',
              ),
              value: lock.biometricEnabled,
              onChanged: lock.biometricAvailable
                  ? (value) => _toggleBiometric(context, ref, value)
                  : null,
            ),
            ListTile(
              leading: const Icon(Icons.lock_clock_outlined),
              title: const Text('Заблокировать сейчас'),
              onTap: () {
                unawaited(ref.read(appLockControllerProvider.notifier).lock());
              },
            ),
            ListTile(
              leading: Icon(Icons.lock_open, color: theme.colorScheme.error),
              title: Text(
                'Отключить защиту',
                style: TextStyle(color: theme.colorScheme.error),
              ),
              onTap: () => _disable(context, ref),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'PIN хранится в защищённом хранилище только в виде хэша. '
                'При утере PIN доступ можно восстановить только '
                'переустановкой приложения.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<String?> _askPin(
    BuildContext context,
    String title, {
    String? subtitle,
  }) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PinPromptDialog(title: title, subtitle: subtitle),
    );
  }

  Future<void> _enable(BuildContext context, WidgetRef ref) async {
    final pin = await _askPin(context, 'Новый PIN-код');
    if (pin == null || !context.mounted) return;
    final confirm = await _askPin(context, 'Повторите PIN-код');
    if (confirm == null || !context.mounted) return;
    if (pin != confirm) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('PIN-коды не совпадают')));
      return;
    }

    final ok = await ref
        .read(appLockControllerProvider.notifier)
        .enablePin(pin);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Защита включена' : 'Не удалось сохранить PIN-код'),
      ),
    );
  }

  Future<void> _changePin(BuildContext context, WidgetRef ref) async {
    final current = await _askPin(context, 'Текущий PIN-код');
    if (current == null || !context.mounted) return;

    final controller = ref.read(appLockControllerProvider.notifier);
    final valid = await controller.verifyPin(current);
    if (!context.mounted) return;
    if (!valid) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Неверный PIN-код')));
      return;
    }

    final pin = await _askPin(context, 'Новый PIN-код');
    if (pin == null || !context.mounted) return;
    final confirm = await _askPin(context, 'Повторите PIN-код');
    if (confirm == null || !context.mounted) return;
    if (pin != confirm) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('PIN-коды не совпадают')));
      return;
    }

    final ok = await controller.enablePin(pin);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'PIN-код изменён' : 'Не удалось сохранить PIN-код'),
      ),
    );
  }

  Future<void> _disable(BuildContext context, WidgetRef ref) async {
    final current = await _askPin(context, 'Текущий PIN-код');
    if (current == null || !context.mounted) return;

    final ok = await ref
        .read(appLockControllerProvider.notifier)
        .disableLock(current);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Защита отключена' : 'Неверный PIN-код')),
    );
  }

  Future<void> _toggleBiometric(
    BuildContext context,
    WidgetRef ref,
    bool value,
  ) async {
    final controller = ref.read(appLockControllerProvider.notifier);
    if (value) {
      await controller.refreshBiometricAvailability();
    }
    final ok = await controller.setBiometricEnabled(value);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? value
                    ? 'Вход по отпечатку включён'
                    : 'Вход по отпечатку отключён'
              : 'Отпечаток недоступен на устройстве',
        ),
      ),
    );
  }
}

class _ServerTile extends ConsumerWidget {
  const _ServerTile({required this.server});

  final ServerProfile server;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        onTap: () => _edit(context, ref),
        leading: Icon(
          server.selected ? Icons.check_circle : Icons.dns_outlined,
          color: server.selected ? Theme.of(context).colorScheme.primary : null,
        ),
        title: Text(server.displayName),
        subtitle: Text(
          '${server.address} · ${formatLastSeen(server.lastSeen)}',
        ),
        trailing: IconButton(
          onPressed: () => _edit(context, ref),
          icon: const Icon(Icons.edit_outlined),
          tooltip: 'Изменить',
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<_ServerEditResult>(
      context: context,
      builder: (_) => _ServerEditDialog(server: server),
    );
    if (result == null) return;

    final repository = ref.read(serverRepositoryProvider);
    await repository.renameServer(server.id, result.name);
    await repository.updateServerAddress(
      server.id,
      host: result.host,
      port: result.port,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Сервер обновлён')));
  }
}

class _ServerEditResult {
  const _ServerEditResult({
    required this.name,
    required this.host,
    required this.port,
  });

  final String name;
  final String host;
  final int port;
}

class _ServerEditDialog extends StatefulWidget {
  const _ServerEditDialog({required this.server});

  final ServerProfile server;

  @override
  State<_ServerEditDialog> createState() => _ServerEditDialogState();
}

class _ServerEditDialogState extends State<_ServerEditDialog> {
  late final TextEditingController _name;
  late final TextEditingController _host;
  late final TextEditingController _port;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: widget.server.customName.isNotEmpty
          ? widget.server.customName
          : widget.server.name,
    );
    _host = TextEditingController(text: widget.server.host);
    _port = TextEditingController(text: '${widget.server.port}');
  }

  @override
  void dispose() {
    _name.dispose();
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    final host = _host.text.trim();
    final port = int.tryParse(_port.text.trim());
    if (host.isEmpty) {
      setState(() => _error = 'Введите адрес');
      return;
    }
    if (port == null || port <= 0 || port > 65535) {
      setState(() => _error = 'Некорректный порт');
      return;
    }
    Navigator.of(context)
        .pop(_ServerEditResult(name: name, host: host, port: port));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Сервер'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Название'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _host,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(labelText: 'Хост или IP'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _port,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Порт'),
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Сохранить')),
      ],
    );
  }
}
