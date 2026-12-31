import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Kontrak akses data kos.
abstract class KosRepository {
  Future<List<Kos>> fetchAllKos();
}

/// Implementasi [KosRepository] menggunakan Supabase PostgreSQL.
class SupabaseKosRepository implements KosRepository {
  SupabaseKosRepository({this.client});

  final SupabaseClient? client;

  SupabaseClient get _supabase => client ?? Supabase.instance.client;

  @override
  Future<List<Kos>> fetchAllKos() async {
    final rows = await _supabase
        .from('kos')
        .select()
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((row) => Kos.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();
  }
}

/// Repository fallback saat aplikasi berjalan tanpa konfigurasi Supabase.
class OfflineFallbackKosRepository implements KosRepository {
  @override
  Future<List<Kos>> fetchAllKos() async => const [];
}
