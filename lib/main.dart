import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'providers/kos_provider.dart';
import 'repositories/kos_repository.dart';
import 'screens/kos_list_screen.dart';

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
        home: const KosListScreen(),
      ),
    );
  }
}
