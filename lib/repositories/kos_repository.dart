import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Exception ketika operasi ditolak oleh kebijakan RLS / hak akses.
class KosAccessDeniedException implements Exception {
  const KosAccessDeniedException([
    this.message = 'Akses ditolak: hanya pemilik asli yang diizinkan.',
  ]);

  final String message;

  @override
  String toString() => message;
}

/// Kontrak akses data kos.
abstract class KosRepository {
  Future<List<Kos>> fetchAllKos();
  Future<List<Kos>> fetchOwnerKos(String ownerId);
  Future<Kos> createKos(Kos kos);
  Future<Kos> updateKos(Kos kos);
  Future<void> deleteKos({required String id, required String ownerId});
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

  @override
  Future<List<Kos>> fetchOwnerKos(String ownerId) async {
    final rows = await _supabase
        .from('kos')
        .select()
        .eq('owner_id', ownerId)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((row) => Kos.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  @override
  Future<Kos> createKos(Kos kos) async {
    try {
      final row = await _supabase
          .from('kos')
          .insert(kos.toInsertMap())
          .select()
          .single();
      return Kos.fromMap(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw const KosAccessDeniedException();
      }
      rethrow;
    }
  }

  @override
  Future<Kos> updateKos(Kos kos) async {
    try {
      final row = await _supabase
          .from('kos')
          .update(kos.toUpdateMap())
          .eq('id', kos.id)
          .select()
          .maybeSingle();
      if (row == null) {
        throw const KosAccessDeniedException();
      }
      return Kos.fromMap(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw const KosAccessDeniedException();
      }
      rethrow;
    }
  }

  @override
  Future<void> deleteKos({required String id, required String ownerId}) async {
    try {
      final rows = await _supabase
          .from('kos')
          .delete()
          .eq('id', id)
          .select();
      if ((rows as List<dynamic>).isEmpty) {
        throw const KosAccessDeniedException();
      }
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw const KosAccessDeniedException();
      }
      rethrow;
    }
  }
}

/// Repository fallback saat aplikasi berjalan tanpa konfigurasi Supabase.
class OfflineFallbackKosRepository implements KosRepository {
  @override
  Future<List<Kos>> fetchAllKos() async => const [];

  @override
  Future<List<Kos>> fetchOwnerKos(String ownerId) async => const [];

  @override
  Future<Kos> createKos(Kos kos) async {
    throw Exception('Supabase belum dikonfigurasi.');
  }

  @override
  Future<Kos> updateKos(Kos kos) async {
    throw Exception('Supabase belum dikonfigurasi.');
  }

  @override
  Future<void> deleteKos({required String id, required String ownerId}) async {
    throw Exception('Supabase belum dikonfigurasi.');
  }
}
