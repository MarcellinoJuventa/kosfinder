import 'package:supabase_flutter/supabase_flutter.dart';

/// Representasi ringan akun pemilik yang terautentikasi.
class AuthUser {
  const AuthUser({required this.id, required this.email});

  final String id;
  final String email;
}

/// Kontrak autentikasi pemilik kos.
abstract class AuthRepository {
  AuthUser? get currentUser;
  Future<AuthUser> signIn({required String email, required String password});
  Future<AuthUser> signUp({required String email, required String password});
  Future<void> signOut();
}

/// Implementasi [AuthRepository] menggunakan Supabase Auth.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository({this.client});

  final SupabaseClient? client;

  SupabaseClient get _supabase => client ?? Supabase.instance.client;

  @override
  AuthUser? get currentUser {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    return AuthUser(id: user.id, email: user.email ?? '');
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw Exception('Login gagal.');
    }
    return AuthUser(id: user.id, email: user.email ?? email);
  }

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw Exception('Registrasi gagal.');
    }
    return AuthUser(id: user.id, email: user.email ?? email);
  }

  @override
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}

/// Repository fallback saat aplikasi berjalan tanpa konfigurasi Supabase.
class OfflineFallbackAuthRepository implements AuthRepository {
  @override
  AuthUser? get currentUser => null;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    throw Exception('Supabase belum dikonfigurasi.');
  }

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
  }) async {
    throw Exception('Supabase belum dikonfigurasi.');
  }

  @override
  Future<void> signOut() async {}
}
