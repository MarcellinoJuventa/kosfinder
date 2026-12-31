import 'package:flutter/foundation.dart';

import '../repositories/auth_repository.dart';

/// State management untuk autentikasi pemilik kos.
class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.repository}) : _user = repository.currentUser;

  final AuthRepository repository;

  AuthUser? _user;
  bool _isLoading = false;
  String? _errorMessage;

  AuthUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> login({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await repository.signIn(email: email.trim(), password: password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Login gagal. Periksa email dan kata sandi Anda.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await repository.signUp(email: email.trim(), password: password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage =
          'Registrasi gagal. Pastikan email valid dan kata sandi minimal 6 karakter.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.signOut();
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
