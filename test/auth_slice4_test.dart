import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';

class _FakeAuthRepository implements AuthRepository {
  bool shouldFail = false;
  AuthUser? _currentUser;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (shouldFail) {
      throw Exception('Invalid credentials');
    }
    _currentUser = AuthUser(id: 'owner-1', email: email);
    return _currentUser!;
  }

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
  }) async {
    if (shouldFail) {
      throw Exception('Sign up failed');
    }
    _currentUser = AuthUser(id: 'owner-2', email: email);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}

void main() {
  test('AuthProvider mengelola login sukses, gagal, register, dan logout', () async {
    final repo = _FakeAuthRepository();
    final provider = AuthProvider(repository: repo);

    expect(provider.isAuthenticated, isFalse);

    final okLogin = await provider.login(
      email: 'pemilik@kos.id',
      password: 'password123',
    );
    expect(okLogin, isTrue);
    expect(provider.isAuthenticated, isTrue);
    expect(provider.user?.email, 'pemilik@kos.id');

    await provider.logout();
    expect(provider.isAuthenticated, isFalse);

    repo.shouldFail = true;
    final failLogin = await provider.login(
      email: 'salah@kos.id',
      password: 'password123',
    );
    expect(failLogin, isFalse);
    expect(provider.errorMessage, isNotNull);

    repo.shouldFail = false;
    final okRegister = await provider.register(
      email: 'baru@kos.id',
      password: 'password123',
    );
    expect(okRegister, isTrue);
    expect(provider.user?.email, 'baru@kos.id');
  });

  testWidgets('AuthScreen login sukses mengubah tombol menjadi Kelola Kos dan Keluar', (
    WidgetTester tester,
  ) async {
    final repo = _FakeAuthRepository();
    await tester.pumpWidget(KosFinderApp(authRepository: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.login));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'pemilik@kos.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata Sandi'),
      'password123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.logout), findsOneWidget);
    expect(find.byTooltip('Kelola Kos'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.login), findsOneWidget);
  });
}
