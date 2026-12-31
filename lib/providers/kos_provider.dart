import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

enum KosViewState { initial, loading, empty, data, error }

/// State management untuk daftar kos publik.
class KosProvider extends ChangeNotifier {
  KosProvider({required this.repository});

  final KosRepository repository;

  KosViewState _state = KosViewState.initial;
  List<Kos> _items = const [];
  String? _errorMessage;

  KosViewState get state => _state;
  List<Kos> get items => _items;
  String? get errorMessage => _errorMessage;

  Future<void> loadKos() async {
    _state = KosViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await repository.fetchAllKos();
      _items = result;
      _state = result.isEmpty ? KosViewState.empty : KosViewState.data;
    } catch (_) {
      _items = const [];
      _state = KosViewState.error;
      _errorMessage =
          'Gagal memuat daftar kos. Periksa koneksi internet Anda lalu coba lagi.';
    }
    notifyListeners();
  }
}
