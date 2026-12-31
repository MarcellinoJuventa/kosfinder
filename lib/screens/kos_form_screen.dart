import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';

/// Form untuk menambah atau mengubah data kos pemilik.
class KosFormScreen extends StatefulWidget {
  const KosFormScreen({super.key, this.existingKos});

  final Kos? existingKos;

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _priceController;
  late final TextEditingController _facilitiesController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _roomsController;

  bool get _isEditing => widget.existingKos != null;

  @override
  void initState() {
    super.initState();
    final kos = widget.existingKos;
    _nameController = TextEditingController(text: kos?.name ?? '');
    _addressController = TextEditingController(text: kos?.address ?? '');
    _priceController = TextEditingController(
      text: kos != null ? kos.price.toString() : '',
    );
    _facilitiesController = TextEditingController(text: kos?.facilities ?? '');
    _whatsappController = TextEditingController(text: kos?.whatsapp ?? '');
    _roomsController = TextEditingController(
      text: kos != null ? kos.availableRooms.toString() : '1',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _priceController.dispose();
    _facilitiesController.dispose();
    _whatsappController.dispose();
    _roomsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final ownerId = auth.user?.id;
    if (ownerId == null) return;

    final kosProvider = context.read<KosProvider>();
    final kos = Kos(
      id: widget.existingKos?.id ?? '',
      ownerId: widget.existingKos?.ownerId ?? ownerId,
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      price: int.parse(_priceController.text.trim()),
      facilities: _facilitiesController.text.trim(),
      whatsapp: _whatsappController.text.trim(),
      availableRooms: int.parse(_roomsController.text.trim()),
    );

    final ok = _isEditing
        ? await kosProvider.updateKos(kos)
        : await kosProvider.createKos(kos);

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else if (kosProvider.actionErrorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(kosProvider.actionErrorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<KosProvider>().isSubmitting;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Kos' : 'Tambah Kos')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Kos',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Nama kos wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Alamat',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Alamat wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga per Bulan (Rp)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final parsed = int.tryParse((v ?? '').trim());
                if (parsed == null || parsed < 0) {
                  return 'Masukkan harga numerik yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _roomsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah Kamar Tersedia (0 = Penuh)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final parsed = int.tryParse((v ?? '').trim());
                if (parsed == null || parsed < 0) {
                  return 'Masukkan jumlah kamar (>= 0)';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _facilitiesController,
              decoration: const InputDecoration(
                labelText: 'Fasilitas',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _whatsappController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor WhatsApp',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Nomor WhatsApp wajib diisi' : null,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: isSubmitting ? null : _submit,
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEditing ? 'Simpan Perubahan' : 'Simpan Kos'),
            ),
          ],
        ),
      ),
    );
  }
}
