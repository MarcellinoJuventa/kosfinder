import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FakeKosRepository implements KosRepository {
  _FakeKosRepository({this.items = const [], this.shouldThrow = false});

  List<Kos> items;
  bool shouldThrow;

  @override
  Future<List<Kos>> fetchAllKos() async {
    if (shouldThrow) {
      throw Exception('Network error');
    }
    return items;
  }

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
      address: 'Jl. Kampus No. 1',
      price: 750000,
      facilities: 'WiFi, Kamar Mandi Dalam',
      whatsapp: '081234567890',
      availableRooms: 3,
    ),
    const Kos(
      id: '2',
      ownerId: 'owner-1',
      name: 'Kos Mawar',
      address: 'Jl. Mawar No. 5',
      price: 600000,
      facilities: 'WiFi',
      whatsapp: '089876543210',
      availableRooms: 0,
    ),
  ];

  test('KosProvider mengelola state data, empty, dan error', () async {
    final repo = _FakeKosRepository(items: sampleKos);
    final provider = KosProvider(repository: repo);

    await provider.loadKos();
    expect(provider.state, KosViewState.data);
    expect(provider.items.length, 2);

    repo.items = const [];
    await provider.loadKos();
    expect(provider.state, KosViewState.empty);
    expect(provider.items, isEmpty);

    repo.shouldThrow = true;
    await provider.loadKos();
    expect(provider.state, KosViewState.error);
    expect(provider.errorMessage, isNotNull);
  });

  testWidgets('KosListScreen menampilkan daftar, status Penuh, dan detail kos', (
    WidgetTester tester,
  ) async {
    final repo = _FakeKosRepository(items: sampleKos);
    await tester.pumpWidget(KosFinderApp(kosRepository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Kos Mawar'), findsOneWidget);
    expect(find.text('Penuh'), findsOneWidget);
    expect(find.text('3 kamar'), findsOneWidget);

    await tester.tap(find.text('Kos Mawar'));
    await tester.pumpAndSettle();

    expect(find.text('Jl. Mawar No. 5'), findsOneWidget);
    expect(find.text('089876543210'), findsOneWidget);
    expect(find.text('Penuh'), findsOneWidget);
  });

  testWidgets('KosListScreen menampilkan state kosong dan error + Coba Lagi', (
    WidgetTester tester,
  ) async {
    final repo = _FakeKosRepository(shouldThrow: true);
    await tester.pumpWidget(KosFinderApp(kosRepository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Coba Lagi'), findsOneWidget);

    repo.shouldThrow = false;
    repo.items = const [];
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada data kos tersedia.'), findsOneWidget);
  });
}
