import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const BeholderApp());
}

class BeholderApp extends StatelessWidget {
  const BeholderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beholder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C3AED),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beholder'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.dns_outlined, size: 64),
              const SizedBox(height: 16),
              Text(
                'Beholder Mobile',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Сервер ещё не добавлен.\n'
                'Отсканируйте QR-код, который показывает beholder pair.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              const FilledButton(
                onPressed: null,
                child: Text('Добавить сервер'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
