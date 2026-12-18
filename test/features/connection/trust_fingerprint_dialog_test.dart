import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beholder_mobile/core/network/pinned_http_client.dart';
import 'package:beholder_mobile/features/connection/trust_fingerprint_dialog.dart';

void main() {
  testWidgets('trust dialog validates input and closes without assertions', (
    tester,
  ) async {
    const error = CertificateMismatchException(
      expectedHex: 'aabbccddeeff0011',
      observedHex: '1122334455667788',
    );
    bool? result;
    var parentRebuilt = false;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: Center(
                child: parentRebuilt
                    ? const Text('after dialog')
                    : ElevatedButton(
                        onPressed: () async {
                          result = await showDialog<bool>(
                            context: context,
                            builder: (_) =>
                                const TrustFingerprintDialog(error: error),
                          );
                          // Mimic ConnectionScreen switching its body as soon
                          // as trustNewFingerprint() starts.
                          setState(() => parentRebuilt = true);
                        },
                        child: const Text('open'),
                      ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Доверять новому сертификату?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.tap(find.text('Доверять'));
    await tester.pump();
    expect(find.text('Не совпадает с новым fingerprint'), findsOneWidget);
    expect(result, isNull);

    await tester.enterText(find.byType(TextField), '11223344');
    await tester.tap(find.text('Доверять'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(parentRebuilt, isTrue);
    expect(find.text('after dialog'), findsOneWidget);
    expect(find.byType(TrustFingerprintDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
