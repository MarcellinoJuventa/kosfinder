import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';

void main() {
  testWidgets('Menampilkan KosFinder dan navigasi ke halaman Tentang', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KosFinderApp());

    expect(find.text('KosFinder'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.text('Tentang Aplikasi'), findsOneWidget);
    expect(
      find.text('2415051060 - Marcellino Juventa Kurniantara'),
      findsOneWidget,
    );
  });

  test('Model Kos memetakan data dan status penuh dengan benar', () {
    final kos = Kos.fromMap({
      'id': 'k1',
      'owner_id': 'u1',
      'name': 'Kos Melati',
      'address': 'Jl. Udayana No. 10',
      'price': 750000,
      'facilities': 'WiFi, AC',
      'whatsapp': '08123456789',
      'available_rooms': 0,
    });

    expect(kos.isFull, isTrue);
    expect(kos.formattedPrice, 'Rp 750.000 / bulan');
  });
}
