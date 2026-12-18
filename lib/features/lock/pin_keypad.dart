import 'package:material_ui/material_ui.dart';

class PinDots extends StatelessWidget {
  const PinDots({
    super.key,
    required this.length,
    required this.filled,
    this.error = false,
  });

  final int length;
  final int filled;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = error
        ? theme.colorScheme.error
        : theme.colorScheme.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < length; index++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: index < filled ? activeColor : Colors.transparent,
                border: Border.all(
                  color: index < filled
                      ? activeColor
                      : theme.colorScheme.outline,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.onBiometric,
    this.enabled = true,
    this.biometricEnabled = true,
    this.biometricBusy = false,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onBiometric;
  final bool enabled;
  final bool biometricEnabled;
  final bool biometricBusy;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget digitButton(String digit) {
      return SizedBox(
        width: 72,
        height: 64,
        child: TextButton(
          key: ValueKey('pin-$digit'),
          onPressed: enabled ? () => onDigit(digit) : null,
          style: TextButton.styleFrom(
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            foregroundColor: theme.colorScheme.onSurface,
            shape: const CircleBorder(),
            padding: EdgeInsets.zero,
          ),
          child: Text(
            digit,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in _rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [for (final digit in row) digitButton(digit)],
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(
                width: 72,
                height: 64,
                child: onBiometric == null
                    ? null
                    : IconButton(
                        key: const ValueKey('pin-biometric'),
                        onPressed: biometricEnabled && !biometricBusy
                            ? onBiometric
                            : null,
                        tooltip: 'Войти по отпечатку',
                        icon: biometricBusy
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                Icons.fingerprint,
                                size: 32,
                                color: theme.colorScheme.primary,
                              ),
                      ),
              ),
              digitButton('0'),
              SizedBox(
                width: 72,
                height: 64,
                child: IconButton(
                  key: const ValueKey('pin-backspace'),
                  onPressed: enabled ? onBackspace : null,
                  tooltip: 'Удалить',
                  icon: const Icon(Icons.backspace_outlined),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
