import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _InMemoryKosRepository implements KosRepository {
  _InMemoryKosRepository(List<Kos> initial) : _items = List.of(initial);

  final List<Kos> _items;
  String activeOwnerId = 'owner-A';

  @override
  Future<List<Kos>> fetchAllKos() async => List.unmodifiable(_items);

  @override
  Future<List<Kos>> fetchOwnerKos(String ownerId) async =>
      _items.where((e) => e.ownerId == ownerId).toList();

  @override
  Future<Kos> createKos(Kos kos) async {
    final created = Kos(
      id: 'k-${_items.length + 1}',
      ownerId: kos.ownerId,
      name: kos.name,
      address: kos.address,
      price: kos.price,
      facilities: kos.facilities,
      whatsapp: kos.whatsapp,
      availableRooms: kos.availableRooms,
    );
    _items.add(created);
    return created;
  }

  @override
  Future<Kos> updateKos(Kos kos) async {
    final idx = _items.indexWhere((e) => e.id == kos.id);
    if (idx == -1) throw const KosAccessDeniedException();
    if (_items[idx].ownerId != activeOwnerId) {
      throw const KosAccessDeniedException();
    }
    _items[idx] = kos;
    return kos;
  }

  @override
  Future<void> deleteKos({required String id, required String ownerId}) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx == -1 || _items[idx].ownerId != activeOwnerId) {
      throw const KosAccessDeniedException();
    }
    _items.removeAt(idx);
  }
}

class _LoggedInAuthRepository implements AuthRepository {
  _LoggedInAuthRepository(this.user);

  final AuthUser user;

  @override
  AuthUser? get currentUser => user;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async => user;

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
  }) async => user;

  @override
  Future<void> signOut() async {}
}

void main() {
  test('Pemilik B ditolak RLS saat mengubah atau menghapus kos Pemilik A', () async {
    const kosA = Kos(
      id: 'k-1',
      ownerId: 'owner-A',
      name: 'Kos Milik A',
      address: 'Jl. A No. 1',
      price: 700000,
      facilities: 'WiFi',
      whatsapp: '08111',
      availableRooms: 2,
    );
    final repo = _InMemoryKosRepository([kosA]);
    final provider = KosProvider(repository: repo);

    // Simulasi Pemilik B login dan mencoba ubah/hapus kos Pemilik A
    repo.activeOwnerId = 'owner-B';
    final updated = await provider.updateKos(
      const Kos(
        id: 'k-1',
        ownerId: 'owner-A',
        name: 'Diubah B',
        address: 'Jl. A No. 1',
        price: 500000,
        facilities: 'WiFi',
        whatsapp: '08111',
        availableRooms: 1,
      ),
    );
    expect(updated, isFalse);
    expect(provider.actionErrorMessage, contains('Akses ditolak'));

    final deleted = await provider.deleteKos(id: 'k-1', ownerId: 'owner-B');
    expect(deleted, isFalse);
    expect(provider.actionErrorMessage, contains('Akses ditolak'));
  });

  testWidgets('Pemilik dapat menambah kos dari OwnerDashboardScreen', (
    WidgetTester tester,
  ) async {
    final repo = _InMemoryKosRepository([]);
    final authRepo = _LoggedInAuthRepository(
      const AuthUser(id: 'owner-A', email: 'a@kos.id'),
    );

    await tester.pumpWidget(
      KosFinderApp(kosRepository: repo, authRepository: authRepo),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Kelola Kos'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah Kos'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Kos'),
      'Kos Cendana',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Alamat'),
      'Jl. Cendana No. 3',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Harga per Bulan (Rp)'),
      '850000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Jumlah Kamar Tersedia (0 = Penuh)'),
      '0',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor WhatsApp'),
      '08123456789',
    );

    await tester.tap(find.text('Simpan Kos'));
    await tester.pumpAndSettle();

    expect(find.text('Kos Cendana'), findsOneWidget);
    expect(find.text('Rp 850.000 / bulan • Penuh'), findsOneWidget);
  });
}
