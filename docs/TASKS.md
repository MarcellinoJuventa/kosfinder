# TASKS — KosFinder (v1)

Setiap task dikerjakan **satu per satu** secara berurutan. Format: `- [ ] **ID** — Deskripsi (Acuan)`.

## Slice 1 — Fondasi, Konfigurasi, & Halaman Tentang
- [ ] **S1-T1** — Tambah paket `provider` dan `supabase_flutter` di `pubspec.yaml`, serta siapkan konfigurasi `--dart-define` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) di `lib/core/config.dart`. (Arsitektur)
- [ ] **S1-T2** — Buat model `Kos`, kerangka `MaterialApp` + `MultiProvider`, dan `AboutScreen` yang menampilkan `2415051060 - Marcellino Juventa Kurniantara` beserta widget test. (PRD §6)

## Slice 2 — Daftar Kos, Detail Kos, & Status Kamar
- [ ] **S2-T1** — Buat `KosRepository` (interface + implementasi Supabase) dan `KosProvider` dengan state `loading`, `empty`, `error`, dan `data`. (`US01`)
- [ ] **S2-T2** — Buat `KosListScreen` (daftar kos, state kosong, error + coba lagi) dan `KosDetailScreen` (detail lengkap, WhatsApp, status `"Penuh"` saat `available_rooms == 0`). (`US01`, `US05`)
- [ ] **S2-T3** — Tambah unit/widget test untuk `KosProvider`, `KosListScreen`, dan `KosDetailScreen` (data normal, kosong, error, dan kamar penuh). (`US01`, `US05`)

## Slice 3 — Pencarian & Filter Harga Maksimal
- [ ] **S3-T1** — Implementasikan pencarian nama/alamat (case-insensitive) dan filter harga maksimal pada `KosProvider` serta kontrol pencarian/filter di `KosListScreen`. (`US02`)
- [ ] **S3-T2** — Tambah unit/widget test untuk pencarian, filter harga maksimal, hasil kosong, dan reset filter. (`US02`)

## Slice 4 — Autentikasi Pemilik Kos
- [ ] **S4-T1** — Buat `AuthRepository` dan `AuthProvider` untuk register, login, logout, dan status sesi Supabase Auth. (`US03`)
- [ ] **S4-T2** — Buat `AuthScreen` (Login & Register pemilik dengan validasi input dan pesan error) serta hubungkan ke tombol Kelola Kos / Logout. (`US03`)
- [ ] **S4-T3** — Tambah unit/widget test untuk `AuthProvider` dan `AuthScreen` (login sukses, gagal, register, logout). (`US03`)

## Slice 5 — Kelola Kos Pemilik (CRUD) & Perlindungan RLS
- [ ] **S5-T1** — Tambah operasi `fetchOwnerKos`, `createKos`, `updateKos`, dan `deleteKos` di `KosRepository` dan `KosProvider` dengan penanganan error RLS. (`US04`, `US05`)
- [ ] **S5-T2** — Buat `OwnerDashboardScreen` (daftar kos milik sendiri + aksi hapus) dan `KosFormScreen` (tambah/edit kos termasuk `price` numerik & `available_rooms`). (`US04`, `US05`)
- [ ] **S5-T3** — Tambah unit/widget test untuk CRUD kos pemilik dan skenario penolakan ubah/hapus kos milik pemilik lain. (`US04-AC3`)
