import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

enum KosViewState { initial, loading, empty, data, error }

/// State management untuk daftar kos publik, pencarian, filter, dan CRUD pemilik.
class KosProvider extends ChangeNotifier {
  KosProvider({required this.repository});

  final KosRepository repository;

  KosViewState _state = KosViewState.initial;
  List<Kos> _allItems = const [];
  List<Kos> _ownerItems = const [];
  String? _errorMessage;
  String? _actionErrorMessage;
  bool _isSubmitting = false;
  String _searchQuery = '';
  int? _maxPrice;

  KosViewState get state => _state;
  List<Kos> get ownerItems => _ownerItems;
  String? get errorMessage => _errorMessage;
  String? get actionErrorMessage => _actionErrorMessage;
  bool get isSubmitting => _isSubmitting;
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

  Future<void> loadOwnerKos(String ownerId) async {
    _actionErrorMessage = null;
    try {
      _ownerItems = await repository.fetchOwnerKos(ownerId);
    } catch (_) {
      _actionErrorMessage = 'Gagal memuat daftar kos milik Anda.';
    }
    notifyListeners();
  }

  Future<bool> createKos(Kos kos) async {
    _isSubmitting = true;
    _actionErrorMessage = null;
    notifyListeners();

    try {
      await repository.createKos(kos);
      await Future.wait([loadKos(), loadOwnerKos(kos.ownerId)]);
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on KosAccessDeniedException {
      _actionErrorMessage =
          'Akses ditolak: Anda tidak memiliki izin menambah kos ini.';
    } catch (_) {
      _actionErrorMessage = 'Gagal menyimpan data kos baru.';
    }
    _isSubmitting = false;
    notifyListeners();
    return false;
  }

  Future<bool> updateKos(Kos kos) async {
    _isSubmitting = true;
    _actionErrorMessage = null;
    notifyListeners();

    try {
      await repository.updateKos(kos);
      await Future.wait([loadKos(), loadOwnerKos(kos.ownerId)]);
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on KosAccessDeniedException {
      _actionErrorMessage =
          'Akses ditolak: Anda hanya dapat mengubah kos milik sendiri.';
    } catch (_) {
      _actionErrorMessage = 'Gagal memperbarui data kos.';
    }
    _isSubmitting = false;
    notifyListeners();
    return false;
  }

  Future<bool> deleteKos({required String id, required String ownerId}) async {
    _isSubmitting = true;
    _actionErrorMessage = null;
    notifyListeners();

    try {
      await repository.deleteKos(id: id, ownerId: ownerId);
      await Future.wait([loadKos(), loadOwnerKos(ownerId)]);
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on KosAccessDeniedException {
      _actionErrorMessage =
          'Akses ditolak: Anda hanya dapat menghapus kos milik sendiri.';
    } catch (_) {
      _actionErrorMessage = 'Gagal menghapus data kos.';
    }
    _isSubmitting = false;
    notifyListeners();
    return false;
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
