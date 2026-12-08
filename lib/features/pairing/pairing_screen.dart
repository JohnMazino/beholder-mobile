import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../app/providers.dart';
import '../../core/pairing/pairing_payload.dart';
import '../connection/connection_screen.dart';

/// Initial screen: scan a pairing QR or paste the payload manually.
class PairingScreen extends ConsumerStatefulWidget {
  const PairingScreen({super.key, this.cameraEnabled = true});

  /// Set to false in widget tests and on platforms without camera support.
  final bool cameraEnabled;

  @override
  ConsumerState<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends ConsumerState<PairingScreen> {
  late final TextEditingController _input;
  MobileScannerController? _scanner;
  bool _handling = false;
  String? _error;

  bool get _cameraSupported =>
      widget.cameraEnabled &&
      (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

  @override
  void initState() {
    super.initState();
    _input = TextEditingController();
    if (_cameraSupported) {
      _scanner = MobileScannerController(
        formats: const [BarcodeFormat.qrCode],
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
    }
  }

  @override
  void dispose() {
    _scanner?.dispose();
    _input.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handling) return;

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.trim().isNotEmpty) {
        _handlePayload(value);
        return;
      }
    }
  }

  Future<void> _handlePayload(String value) async {
    if (_handling) return;

    setState(() {
      _handling = true;
      _error = null;
    });

    try {
      await _scanner?.stop();
    } catch (_) {
      // The scanner may not have been started yet.
    }

    try {
      final payload = PairingPayload.decode(value);
      if (!mounted) return;

      _input.text = value;
      _input.selection = TextSelection.collapsed(offset: value.length);

      await _showPayloadSheet(payload);
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _handling = false);
        if (_cameraSupported) {
          try {
            await _scanner?.start();
          } catch (_) {
            // The camera can be unavailable if permission was denied.
          }
        }
      }
    }
  }

  Future<void> _showPayloadSheet(PairingPayload payload) {
    FocusManager.instance.primaryFocus?.unfocus();

    final theme = Theme.of(context);

    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Сервер найден', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),
              _InfoRow(label: 'Адрес', value: payload.address),
              if (payload.serverId.isNotEmpty)
                _InfoRow(label: 'Server ID', value: payload.serverId),
              _InfoRow(label: 'Тип адреса', value: payload.hostTypeLabel),
              _InfoRow(
                label: 'Fingerprint',
                value: '${payload.fingerprintHex.substring(0, 16)}…',
              ),
              const SizedBox(height: 8),
              Text(
                'Токен устройства получен из QR и будет использован при подключении.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  unawaited(
                    ref
                        .read(connectionControllerProvider.notifier)
                        .connect(payload),
                  );
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const ConnectionScreen(),
                    ),
                  );
                },
                child: const Text('Продолжить'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;

    _input.text = text;
    _input.selection = TextSelection.collapsed(offset: text.length);
    setState(() => _error = null);
  }

  Future<void> _connectFromText() async {
    final value = _input.text.trim();
    if (value.isEmpty) return;
    await _handlePayload(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Добавить сервер')),
      body: Column(
        children: [
          Expanded(child: _buildScannerArea(context)),
          _buildInputPanel(context),
        ],
      ),
    );
  }

  Widget _buildScannerArea(BuildContext context) {
    if (!_cameraSupported || _scanner == null) {
      return const _CameraUnavailable();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _scanner,
              fit: BoxFit.cover,
              onDetect: _onDetect,
              errorBuilder: (context, error) => const _CameraUnavailable(
                title: 'Камера недоступна',
                message:
                    'Разрешите доступ к камере в настройках приложения '
                    'или вставьте payload ниже.',
              ),
            ),
            const _ScannerOverlay(),
            if (_handling)
              const ColoredBox(
                color: Color(0x66000000),
                child: Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputPanel(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Или вставьте ссылку', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _input,
                keyboardType: TextInputType.url,
                autofillHints: const [AutofillHints.url],
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_error != null) {
                    setState(() => _error = null);
                  }
                },
                onSubmitted: (_) => _connectFromText(),
                decoration: InputDecoration(
                  labelText: 'Payload или ссылка',
                  hintText: 'bh1:...',
                  prefixIcon: const Icon(Icons.link),
                  suffixIcon: IconButton(
                    onPressed: _paste,
                    icon: const Icon(Icons.content_paste),
                    tooltip: 'Вставить из буфера',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: _input,
                builder: (context, _) {
                  final enabled = _input.text.trim().isNotEmpty && !_handling;
                  return FilledButton.icon(
                    onPressed: enabled ? _connectFromText : null,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Подключиться'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScannerOverlay extends StatelessWidget {
  const _ScannerOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: Text(
              'Наведите камеру на QR-код',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                shadows: [
                  Shadow(
                    blurRadius: 8,
                    color: Colors.black.withValues(alpha: 0.8),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraUnavailable extends StatelessWidget {
  const _CameraUnavailable({
    this.title = 'Сканирование камерой',
    this.message = 'Доступно на Android и iOS. Вставьте payload в поле ниже.',
  });

  final String title;
  final String message;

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
              Icons.qr_code_scanner,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: theme.textTheme.labelLarge),
          ),
          Expanded(
            child: SelectableText(value, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
