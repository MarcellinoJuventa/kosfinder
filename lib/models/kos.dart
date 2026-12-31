/// Model data kos yang memetakan tabel `public.kos` di Supabase.
class Kos {
  const Kos({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.address,
    required this.price,
    required this.facilities,
    required this.whatsapp,
    required this.availableRooms,
    this.createdAt,
  });

  final String id;
  final String ownerId;
  final String name;
  final String address;
  final int price;
  final String facilities;
  final String whatsapp;
  final int availableRooms;
  final DateTime? createdAt;

  bool get isFull => availableRooms <= 0;

  String get formattedPrice {
    final digits = price.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer / bulan';
  }

  factory Kos.fromMap(Map<String, dynamic> map) {
    return Kos(
      id: (map['id'] ?? '').toString(),
      ownerId: (map['owner_id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      price: (map['price'] as num?)?.toInt() ?? 0,
      facilities: (map['facilities'] ?? '').toString(),
      whatsapp: (map['whatsapp'] ?? '').toString(),
      availableRooms: (map['available_rooms'] as num?)?.toInt() ?? 0,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'owner_id': ownerId,
      'name': name,
      'address': address,
      'price': price,
      'facilities': facilities,
      'whatsapp': whatsapp,
      'available_rooms': availableRooms,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'name': name,
      'address': address,
      'price': price,
      'facilities': facilities,
      'whatsapp': whatsapp,
      'available_rooms': availableRooms,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }
}
