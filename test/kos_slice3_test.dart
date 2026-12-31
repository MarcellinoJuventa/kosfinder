import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FakeKosRepository implements KosRepository {
  _FakeKosRepository(this.items);

  final List<Kos> items;

  @override
  Future<List<Kos>> fetchAllKos() async => items;

  @override
  Future<List<Kos>> fetchOwnerKos(String ownerId) async =>
      items.where((e) => e.ownerId == ownerId).toList();

  @override
  Future<Kos> createKos(Kos kos) async => kos;

  @override
  Future<Kos> updateKos(Kos kos) async => kos;

  @override
  Future<void> deleteKos({required String id, required String ownerId}) async {}
}

void main() {
  final sampleKos = [
    const Kos(
      id: '1',
      ownerId: 'owner-1',
      name: 'Kos Melati',
      address: 'Jl. Kampus Udayana No. 1',
      price: 750000,
      facilities: 'WiFi, AC',
      whatsapp: '081234567890',
      availableRooms: 3,
    ),
    const Kos(
      id: '2',
      ownerId: 'owner-1',
      name: 'Kos Mawar',
      address: 'Jl. Singaraja No. 5',
      price: 500000,
      facilities: 'WiFi',
      whatsapp: '089876543210',
      availableRooms: 1,
    ),
  ];

  test('KosProvider memfilter berdasarkan kata kunci case-insensitive dan harga maksimal', () async {
    final provider = KosProvider(repository: _FakeKosRepository(sampleKos));
    await provider.loadKos();

    provider.setSearchQuery('MELATI');
    expect(provider.items.map((e) => e.id).toList(), ['1']);

    provider.setSearchQuery('singaraja');
    expect(provider.items.map((e) => e.id).toList(), ['2']);

    provider.setSearchQuery('');
    provider.setMaxPrice(600000);
    expect(provider.items.map((e) => e.id).toList(), ['2']);

    provider.resetFilters();
    expect(provider.items.length, 2);
  });

  testWidgets('KosListScreen menampilkan hasil kosong filter dan tombol Reset Filter', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      KosFinderApp(kosRepository: _FakeKosRepository(sampleKos)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Cari nama atau alamat kos...'),
      'TidakAda',
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Tidak ada kos yang cocok dengan filter.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Reset Filter'));
    await tester.pumpAndSettle();

    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Kos Mawar'), findsOneWidget);
  });
}
