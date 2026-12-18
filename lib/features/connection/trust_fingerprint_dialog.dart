import 'package:material_ui/material_ui.dart';

import '../../core/network/pinned_http_client.dart';

/// Asks the user to confirm that a new server certificate fingerprint is
/// trusted. Returns true only after the first 8 hex characters are typed.
class TrustFingerprintDialog extends StatefulWidget {
  const TrustFingerprintDialog({super.key, required this.error});

  final CertificateMismatchException error;

  @override
  State<TrustFingerprintDialog> createState() => _TrustFingerprintDialogState();
}

class _TrustFingerprintDialogState extends State<TrustFingerprintDialog> {
  final TextEditingController _input = TextEditingController();
  String? _validation;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  String get _expected {
    final observed = widget.error.observedHex;
    return observed.length >= 8 ? observed.substring(0, 8) : observed;
  }

  void _submit() {
    if (_input.text.trim().toLowerCase() != _expected.toLowerCase()) {
      setState(() {
        _validation = 'Не совпадает с новым fingerprint';
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Доверять новому сертификату?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Делайте это только если вы переустанавливали агент '
              'или меняли его сертификат.',
            ),
            const SizedBox(height: 12),
            const Text('Старый fingerprint:'),
            SelectableText(
              widget.error.expectedHex,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            const SizedBox(height: 8),
            const Text('Новый fingerprint:'),
            SelectableText(
              widget.error.observedHex,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _input,
              decoration: InputDecoration(
                labelText: 'Введите первые 8 символов нового',
                errorText: _validation,
              ),
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Доверять')),
      ],
    );
  }
}
