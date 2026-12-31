import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

enum KosViewState { initial, loading, empty, data, error }

/// State management untuk daftar kos publik, pencarian, dan filter harga.
class KosProvider extends ChangeNotifier {
  KosProvider({required this.repository});

  final KosRepository repository;

  KosViewState _state = KosViewState.initial;
  List<Kos> _allItems = const [];
  String? _errorMessage;
  String _searchQuery = '';
  int? _maxPrice;

  KosViewState get state => _state;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  int? get maxPrice => _maxPrice;
  bool get hasActiveFilter =>
      _searchQuery.trim().isNotEmpty || _maxPrice != null;

  List<Kos> get items {
    final query = _searchQuery.trim().toLowerCase();
    return _allItems.where((kos) {
      final matchesQuery =
          query.isEmpty ||
          kos.name.toLowerCase().contains(query) ||
          kos.address.toLowerCase().contains(query);
      final matchesPrice = _maxPrice == null || kos.price <= _maxPrice!;
      return matchesQuery && matchesPrice;
    }).toList();
  }

  Future<void> loadKos() async {
    _state = KosViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await repository.fetchAllKos();
      _allItems = result;
      _state = result.isEmpty ? KosViewState.empty : KosViewState.data;
    } catch (_) {
      _allItems = const [];
      _state = KosViewState.error;
      _errorMessage =
          'Gagal memuat daftar kos. Periksa koneksi internet Anda lalu coba lagi.';
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setMaxPrice(int? price) {
    _maxPrice = price;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _maxPrice = null;
    notifyListeners();
  }
}
