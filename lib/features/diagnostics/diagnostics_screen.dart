import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/connection_controller.dart';
import '../../app/providers.dart';
import '../../core/models/agent_info.dart';
import '../../core/models/server_profile.dart';
import '../../core/network/agent_client.dart';
import '../../core/network/pinned_http_client.dart';
import '../../core/network/tls_probe.dart';

enum DiagnosticStatus { pending, running, ok, warning, failed, skipped }

class _Step {
  const _Step({
    required this.title,
    this.status = DiagnosticStatus.pending,
    this.message = '',
    this.hint = '',
    this.elapsed,
  });

  final String title;
  final DiagnosticStatus status;
  final String message;
  final String hint;
  final Duration? elapsed;

  _Step copyWith({
    DiagnosticStatus? status,
    String? message,
    String? hint,
    Duration? elapsed,
  }) {
    return _Step(
      title: title,
      status: status ?? this.status,
      message: message ?? this.message,
      hint: hint ?? this.hint,
      elapsed: elapsed ?? this.elapsed,
    );
  }
}

class DiagnosticsScreen extends ConsumerStatefulWidget {
  const DiagnosticsScreen({super.key, required this.server});

  final ServerProfile server;

  @override
  ConsumerState<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends ConsumerState<DiagnosticsScreen> {
  late List<_Step> _steps;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _steps = _initialSteps();
    unawaited(_run());
  }

  List<_Step> _initialSteps() {
    return const [
      _Step(title: 'Адрес'),
      _Step(title: 'mDNS'),
      _Step(title: 'TCP'),
      _Step(title: 'TLS и fingerprint'),
      _Step(title: 'HTTP /health'),
      _Step(title: 'HTTP /info (токен)'),
      _Step(title: 'WebSocket'),
    ];
  }

  void _setStep(int index, _Step step) {
    if (!mounted) return;
    setState(() => _steps[index] = step);
  }

  Future<void> _run() async {
    if (_running) return;
    setState(() {
      _running = true;
      _steps = _initialSteps();
    });

    final server = widget.server;
    final repository = ref.read(serverRepositoryProvider);
    final token = await repository.tokenForServer(server.id);

    _setStep(
      0,
      _steps[0].copyWith(
        status: DiagnosticStatus.ok,
        message: '${server.host}:${server.port}',
      ),
    );

    // mDNS is informational: the connection may use a saved IP even when
    // multicast is blocked by a VPN or hotspot.
    if (server.id.isNotEmpty) {
      _setStep(1, _steps[1].copyWith(status: DiagnosticStatus.running));
      final watch = Stopwatch()..start();
      try {
        final endpoint = await ref
            .read(mdnsDiscoveryProvider)
            .discover(server.id, timeout: const Duration(seconds: 3));
        watch.stop();
        if (endpoint == null) {
          _setStep(
            1,
            _steps[1].copyWith(
              status: DiagnosticStatus.warning,
              message: 'Сервер не найден через mDNS',
              hint: 'Не критично: подключение может идти по сохранённому IP.',
              elapsed: watch.elapsed,
            ),
          );
        } else {
          _setStep(
            1,
            _steps[1].copyWith(
              status: DiagnosticStatus.ok,
              message: '${endpoint.host}:${endpoint.port}',
              elapsed: watch.elapsed,
            ),
          );
        }
      } catch (error) {
        watch.stop();
        _setStep(
          1,
          _steps[1].copyWith(
            status: DiagnosticStatus.warning,
            message: 'mDNS недоступен: $error',
            elapsed: watch.elapsed,
          ),
        );
      }
    } else {
      _setStep(
        1,
        _steps[1].copyWith(
          status: DiagnosticStatus.skipped,
          message: 'В профиле нет Server ID',
        ),
      );
    }

    _setStep(2, _steps[2].copyWith(status: DiagnosticStatus.running));
    final tcpWatch = Stopwatch()..start();
    var tcpOk = false;
    try {
      final socket = await Socket.connect(
        server.host,
        server.port,
        timeout: const Duration(seconds: 4),
      );
      tcpWatch.stop();
      await socket.close();
      tcpOk = true;
      _setStep(
        2,
        _steps[2].copyWith(
          status: DiagnosticStatus.ok,
          message: 'TCP-соединение установлено',
          elapsed: tcpWatch.elapsed,
        ),
      );
    } catch (error) {
      tcpWatch.stop();
      _setStep(
        2,
        _steps[2].copyWith(
          status: DiagnosticStatus.failed,
          message: error.toString(),
          hint:
              'Проверьте, что сервер включён, порт ${server.port} открыт '
              'в firewall, а телефон и сервер в одной сети. VPN может '
              'блокировать локальные адреса.',
          elapsed: tcpWatch.elapsed,
        ),
      );
    }

    Uint8List expected;
    try {
      expected = fingerprintFromHex(server.fingerprintHex);
    } on FormatException catch (error) {
      _setStep(
        3,
        _steps[3].copyWith(
          status: DiagnosticStatus.failed,
          message: 'Некорректный fingerprint в профиле: $error',
        ),
      );
      _skipRest(4);
      setState(() => _running = false);
      return;
    }

    var tlsOk = false;
    if (!tcpOk) {
      _skipRest(3);
    } else {
      _setStep(3, _steps[3].copyWith(status: DiagnosticStatus.running));
      final tlsWatch = Stopwatch()..start();
      try {
        final result = await probeTlsCertificate(
          host: server.host,
          port: server.port,
          expectedFingerprint: expected,
        );
        tlsWatch.stop();
        tlsOk = result.matches;
        _setStep(
          3,
          _steps[3].copyWith(
            status: result.matches
                ? DiagnosticStatus.ok
                : DiagnosticStatus.failed,
            message: result.matches
                ? 'Fingerprint совпадает'
                : 'Fingerprint не совпадает: ${result.fingerprintHex}',
            hint: result.matches
                ? ''
                : 'Сертификат сервера изменился. Если агент переустанавливали '
                      'или меняли public_host, спарьте устройство заново.',
            elapsed: tlsWatch.elapsed,
          ),
        );
      } catch (error) {
        tlsWatch.stop();
        _setStep(
          3,
          _steps[3].copyWith(
            status: DiagnosticStatus.failed,
            message: error.toString(),
            hint: 'TCP работает, но TLS-рукопожатие не завершилось.',
            elapsed: tlsWatch.elapsed,
          ),
        );
      }
    }

    PinnedHttpClient? pinned;
    if (!tlsOk) {
      _skipRest(4);
    } else {
      pinned = PinnedHttpClient(expected);
      _setStep(4, _steps[4].copyWith(status: DiagnosticStatus.running));
      final healthWatch = Stopwatch()..start();
      try {
        final response = await pinned.rest
            .get(
              Uri(
                scheme: 'https',
                host: server.host,
                port: server.port,
                path: '/api/v1/health',
              ),
            )
            .timeout(const Duration(seconds: 6));
        healthWatch.stop();
        _setStep(
          4,
          _steps[4].copyWith(
            status: response.statusCode == 200
                ? DiagnosticStatus.ok
                : DiagnosticStatus.warning,
            message: 'HTTP ${response.statusCode}',
            elapsed: healthWatch.elapsed,
          ),
        );
      } catch (error) {
        healthWatch.stop();
        _setStep(
          4,
          _steps[4].copyWith(
            status: DiagnosticStatus.failed,
            message: error.toString(),
            hint:
                'Порт открыт, но HTTP не отвечает. Проверьте, что запущен '
                'именно beholder.',
            elapsed: healthWatch.elapsed,
          ),
        );
      }
    }

    if (pinned == null || token == null || token.isEmpty) {
      _setStep(
        5,
        _steps[5].copyWith(
          status: DiagnosticStatus.skipped,
          message: token == null || token.isEmpty
              ? 'Токен не найден в профиле'
              : 'TLS не прошёл',
        ),
      );
      _setStep(
        6,
        _steps[6].copyWith(
          status: DiagnosticStatus.skipped,
          message: 'Нет токена или TLS',
        ),
      );
      pinned?.close();
      setState(() => _running = false);
      return;
    }

    final client = AgentClient(
      pinned: pinned,
      host: server.host,
      port: server.port,
      token: token,
    );

    _setStep(5, _steps[5].copyWith(status: DiagnosticStatus.running));
    final infoWatch = Stopwatch()..start();
    AgentInfo? info;
    try {
      info = await client.info().timeout(const Duration(seconds: 6));
      infoWatch.stop();
      _setStep(
        5,
        _steps[5].copyWith(
          status: DiagnosticStatus.ok,
          message: '${info.server.name} · ${info.server.version}',
          elapsed: infoWatch.elapsed,
        ),
      );
    } on AgentUnauthorizedException catch (error) {
      infoWatch.stop();
      _setStep(
        5,
        _steps[5].copyWith(
          status: DiagnosticStatus.failed,
          message: error.message,
          hint: 'Токен истёк или отозван. Спарьте устройство заново.',
          elapsed: infoWatch.elapsed,
        ),
      );
    } catch (error) {
      infoWatch.stop();
      _setStep(
        5,
        _steps[5].copyWith(
          status: DiagnosticStatus.failed,
          message: error.toString(),
          elapsed: infoWatch.elapsed,
        ),
      );
    }

    if (info != null) {
      _setStep(6, _steps[6].copyWith(status: DiagnosticStatus.running));
      final streamWatch = Stopwatch()..start();
      try {
        await client.stream().first.timeout(const Duration(seconds: 8));
        streamWatch.stop();
        _setStep(
          6,
          _steps[6].copyWith(
            status: DiagnosticStatus.ok,
            message: 'Первый live-снимок получен',
            elapsed: streamWatch.elapsed,
          ),
        );
      } catch (error) {
        streamWatch.stop();
        _setStep(
          6,
          _steps[6].copyWith(
            status: DiagnosticStatus.failed,
            message: error.toString(),
            hint:
                'REST работает, но WebSocket не открылся. Проверьте '
                'firewall, прокси и лимит клиентов агента.',
            elapsed: streamWatch.elapsed,
          ),
        );
      }
    } else {
      _setStep(
        6,
        _steps[6].copyWith(
          status: DiagnosticStatus.skipped,
          message: 'Авторизация не прошла',
        ),
      );
    }

    pinned.close();
    if (mounted) setState(() => _running = false);
  }

  void _skipRest(int from) {
    for (var index = from; index < _steps.length; index++) {
      if (_steps[index].status == DiagnosticStatus.pending) {
        _setStep(
          index,
          _steps[index].copyWith(
            status: DiagnosticStatus.skipped,
            message: 'Пропущено из-за предыдущей ошибки',
          ),
        );
      }
    }
  }

  String _report() {
    final buffer = StringBuffer()
      ..writeln('Beholder diagnostics')
      ..writeln('Server: ${widget.server.displayName} (${widget.server.id})')
      ..writeln('Address: ${widget.server.host}:${widget.server.port}')
      ..writeln('Fingerprint: ${widget.server.fingerprintHex}')
      ..writeln();
    for (final step in _steps) {
      final ms = step.elapsed?.inMilliseconds;
      buffer.write('[${step.status.name}] ${step.title}');
      if (ms != null) buffer.write(' (${ms}ms)');
      if (step.message.isNotEmpty) buffer.write(': ${step.message}');
      buffer.writeln();
      if (step.hint.isNotEmpty) buffer.writeln('    hint: ${step.hint}');
    }
    return buffer.toString();
  }

  Future<void> _copyReport() async {
    await Clipboard.setData(ClipboardData(text: _report()));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Отчёт скопирован')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final failed = _steps.any((step) => step.status == DiagnosticStatus.failed);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Диагностика'),
        actions: [
          IconButton(
            onPressed: _running ? null : _run,
            icon: const Icon(Icons.refresh),
            tooltip: 'Запустить снова',
          ),
          IconButton(
            onPressed: _copyReport,
            icon: const Icon(Icons.copy_all_outlined),
            tooltip: 'Скопировать отчёт',
          ),
        ],
      ),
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
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.server.displayName,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text('${widget.server.host}:${widget.server.port}'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        _running
                            ? Icons.sync
                            : failed
                            ? Icons.error_outline
                            : Icons.check_circle_outline,
                        color: _running
                            ? theme.colorScheme.primary
                            : failed
                            ? theme.colorScheme.error
                            : Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _running
                            ? 'Проверяем…'
                            : failed
                            ? 'Есть проблемы'
                            : 'Все проверки пройдены',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final step in _steps) _StepCard(step: step),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _running ? null : _run,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Запустить снова'),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.step});

  final _Step step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (step.status) {
      DiagnosticStatus.ok => Colors.green,
      DiagnosticStatus.warning => Colors.orange,
      DiagnosticStatus.failed => theme.colorScheme.error,
      DiagnosticStatus.skipped => theme.colorScheme.outline,
      _ => theme.colorScheme.primary,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: switch (step.status) {
                DiagnosticStatus.running => const CircularProgressIndicator(
                  strokeWidth: 2,
                ),
                DiagnosticStatus.ok => Icon(
                  Icons.check_circle,
                  color: color,
                  size: 20,
                ),
                DiagnosticStatus.warning => Icon(
                  Icons.warning_amber,
                  color: color,
                  size: 20,
                ),
                DiagnosticStatus.failed => Icon(
                  Icons.error,
                  color: color,
                  size: 20,
                ),
                DiagnosticStatus.skipped => Icon(
                  Icons.remove_circle_outline,
                  color: color,
                  size: 20,
                ),
                DiagnosticStatus.pending => Icon(
                  Icons.circle_outlined,
                  color: color,
                  size: 20,
                ),
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          step.title,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      if (step.elapsed != null)
                        Text(
                          '${step.elapsed!.inMilliseconds} ms',
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                  if (step.message.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(step.message, style: theme.textTheme.bodySmall),
                  ],
                  if (step.hint.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      step.hint,
                      style: theme.textTheme.bodySmall?.copyWith(color: color),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
