import 'package:material_ui/material_ui.dart';

import 'pin_keypad.dart';

/// Prompts for a 6-digit PIN and returns it, or null when cancelled.
class PinPromptDialog extends StatefulWidget {
  const PinPromptDialog({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  State<PinPromptDialog> createState() => _PinPromptDialogState();
}

class _PinPromptDialogState extends State<PinPromptDialog> {
  String _pin = '';

  void _onDigit(String digit) {
    if (_pin.length >= 6) return;
    setState(() => _pin += digit);
    if (_pin.length == 6) {
      Navigator.of(context).pop(_pin);
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.subtitle != null) ...[
              Text(
                widget.subtitle!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
            ],
            PinDots(length: 6, filled: _pin.length),
            const SizedBox(height: 12),
            PinKeypad(
              onDigit: _onDigit,
              onBackspace: _onBackspace,
              enabled: _pin.length < 6,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
      ],
    );
  }
}
