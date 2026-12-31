import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import 'about_screen.dart';
import 'auth_screen.dart';
import 'kos_detail_screen.dart';
import 'owner_dashboard_screen.dart';

/// Halaman utama daftar kos untuk mahasiswa/pengunjung.
class KosListScreen extends StatefulWidget {
  const KosListScreen({super.key});

  @override
  State<KosListScreen> createState() => _KosListScreenState();
}

class _KosListScreenState extends State<KosListScreen> {
  final _searchController = TextEditingController();
  final _maxPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<KosProvider>();
      if (provider.state == KosViewState.initial) {
        provider.loadKos();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _resetFilters(KosProvider provider) {
    _searchController.clear();
    _maxPriceController.clear();
    provider.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          if (auth.isAuthenticated) ...[
            IconButton(
              tooltip: 'Kelola Kos',
              icon: const Icon(Icons.store_mall_directory_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const OwnerDashboardScreen(),
                  ),
                );
              },
            ),
            IconButton(
              tooltip: 'Keluar',
              icon: const Icon(Icons.logout),
              onPressed: auth.logout,
            ),
          ] else
            IconButton(
              tooltip: 'Masuk Pemilik',
              icon: const Icon(Icons.login),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
                );
              },
            ),
          IconButton(
            tooltip: 'Tentang Aplikasi',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(provider),
          Expanded(child: _buildBody(context, provider)),
        ],
      ),
    );
  }

  Widget _buildFilterBar(KosProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Cari nama atau alamat kos...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: provider.setSearchQuery,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _maxPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'Harga maks (Rp)',
                    prefixIcon: Icon(Icons.payments_outlined),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (value) {
                    final parsed = int.tryParse(value.trim());
                    provider.setMaxPrice(parsed);
                  },
                ),
              ),
              if (provider.hasActiveFilter) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _resetFilters(provider),
                  child: const Text('Reset'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, KosProvider provider) {
    switch (provider.state) {
      case KosViewState.initial:
      case KosViewState.loading:
        return const Center(child: CircularProgressIndicator());
      case KosViewState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, size: 48),
                const SizedBox(height: 12),
                Text(
                  provider.errorMessage ?? 'Terjadi kesalahan saat memuat data.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: provider.loadKos,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        );
      case KosViewState.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.home_outlined, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'Belum ada data kos tersedia.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: provider.loadKos,
                  child: const Text('Muat Ulang'),
                ),
              ],
            ),
          ),
        );
      case KosViewState.data:
        final items = provider.items;
        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.search_off, size: 48),
                  const SizedBox(height: 12),
                  const Text(
                    'Tidak ada kos yang cocok dengan filter.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => _resetFilters(provider),
                    child: const Text('Reset Filter'),
                  ),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: provider.loadKos,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final kos = items[index];
              return _KosCard(
                kos: kos,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => KosDetailScreen(kos: kos),
                    ),
                  );
                },
              );
            },
          ),
        );
    }
  }
}

class _KosCard extends StatelessWidget {
  const _KosCard({required this.kos, required this.onTap});

  final Kos kos;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      kos.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (kos.isFull)
                    Chip(
                      label: const Text('Penuh'),
                      backgroundColor: theme.colorScheme.errorContainer,
                    )
                  else
                    Text(
                      '${kos.availableRooms} kamar',
                      style: theme.textTheme.labelMedium,
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                kos.address,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                kos.formattedPrice,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
