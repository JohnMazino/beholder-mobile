import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'features/pairing/pairing_screen.dart';

void main() {
  runApp(const ProviderScope(child: BeholderApp()));
}

class BeholderApp extends StatelessWidget {
  const BeholderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beholder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
        useMaterial3: true,
      ),
      home: const PairingScreen(),
    );
  }
}
