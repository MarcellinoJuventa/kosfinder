import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'providers/kos_provider.dart';
import 'repositories/kos_repository.dart';
import 'screens/about_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  }

  runApp(const KosFinderApp());
}

/// Root widget aplikasi KosFinder.
class KosFinderApp extends StatelessWidget {
  const KosFinderApp({super.key, this.kosRepository});

  final KosRepository? kosRepository;

  @override
  Widget build(BuildContext context) {
    final repository =
        kosRepository ??
        (AppConfig.isSupabaseConfigured
            ? SupabaseKosRepository()
            : OfflineFallbackKosRepository());

    return MultiProvider(
      providers: [
        Provider<bool>.value(value: AppConfig.isSupabaseConfigured),
        ChangeNotifierProvider<KosProvider>(
          create: (_) => KosProvider(repository: repository),
        ),
      ],
      child: MaterialApp(
        title: 'KosFinder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const _HomePlaceholderScreen(),
      ),
    );
  }
}

class _HomePlaceholderScreen extends StatelessWidget {
  const _HomePlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    final isConfigured = context.read<bool>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          IconButton(
            tooltip: 'Tentang Aplikasi',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AboutScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.apartment_outlined, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Fondasi KosFinder siap digunakan.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isConfigured
                    ? 'Konfigurasi Supabase aktif.'
                    : 'Mode offline/test (tanpa --dart-define Supabase).',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
