import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'providers/auth_provider.dart';
import 'providers/kos_provider.dart';
import 'repositories/auth_repository.dart';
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
  const KosFinderApp({
    super.key,
    this.kosRepository,
    this.authRepository,
  });

  final KosRepository? kosRepository;
  final AuthRepository? authRepository;

  @override
  Widget build(BuildContext context) {
    final repository =
        kosRepository ??
        (AppConfig.isSupabaseConfigured
            ? SupabaseKosRepository()
            : OfflineFallbackKosRepository());
    final resolvedAuthRepo =
        authRepository ??
        (AppConfig.isSupabaseConfigured
            ? SupabaseAuthRepository()
            : OfflineFallbackAuthRepository());

    return MultiProvider(
      providers: [
        Provider<bool>.value(value: AppConfig.isSupabaseConfigured),
        ChangeNotifierProvider<KosProvider>(
          create: (_) => KosProvider(repository: repository),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(repository: resolvedAuthRepo),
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
