import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import 'kos_form_screen.dart';

/// Halaman pengelolaan daftar kos milik pemilik yang sedang login.
class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ownerId = context.read<AuthProvider>().user?.id;
      if (ownerId != null) {
        context.read<KosProvider>().loadOwnerKos(ownerId);
      }
    });
  }

  Future<void> _confirmDelete(String id, String name, String ownerId) async {
    final kosProvider = context.read<KosProvider>();
    final ok = await kosProvider.deleteKos(id: id, ownerId: ownerId);
    if (!mounted) return;
    if (!ok && kosProvider.actionErrorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(kosProvider.actionErrorMessage!)),
      );
    } else if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$name berhasil dihapus.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final kosProvider = context.watch<KosProvider>();
    final ownerId = auth.user?.id ?? '';
    final items = kosProvider.ownerItems;

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kos Saya')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const KosFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kos'),
      ),
      body: items.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Anda belum memiliki data kos. Tekan "Tambah Kos" untuk menambahkan.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final kos = items[index];
                return Card(
                  child: ListTile(
                    title: Text(kos.name),
                    subtitle: Text(
                      '${kos.formattedPrice} • ${kos.isFull ? 'Penuh' : '${kos.availableRooms} kamar'}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => KosFormScreen(existingKos: kos),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: kosProvider.isSubmitting
                              ? null
                              : () => _confirmDelete(kos.id, kos.name, ownerId),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
