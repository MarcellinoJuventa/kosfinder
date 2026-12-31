# Test Plan & Audit Keamanan — KosFinder v0.1.0

## 1. Pemetaan Uji Otomatis (`flutter test`)
Seluruh 11 unit & widget test lulus pada eksekusi `flutter test`:
- **Identitas & Fondasi (`widget_test.dart`):**
  - Halaman Tentang menampilkan `2415051060 - Marcellino Juventa Kurniantara`.
  - Model `Kos` memetakan data, format harga Rupiah, dan status `"Penuh"` (`available_rooms == 0`).
- **Daftar & Detail Kos (`kos_slice2_test.dart` — `US01`, `US05`):**
  - `KosProvider` menangani state `data`, `empty`, dan `error`.
  - `KosListScreen` & `KosDetailScreen` menampilkan daftar, detail, status `"Penuh"`, state kosong, serta state error dengan tombol `"Coba Lagi"`.
- **Pencarian & Filter Harga (`kos_slice3_test.dart` — `US02`):**
  - Pencarian nama/alamat (case-insensitive) dan filter harga maksimal (`<=`) berfungsi akurat.
  - Hasil filter kosong menampilkan tombol `"Reset Filter"` yang memulihkan daftar.
- **Autentikasi Pemilik (`auth_slice4_test.dart` — `US03`):**
  - Login sukses, login gagal, register, dan logout mengubah tombol navigasi secara tepat.
- **CRUD Pemilik & Perlindungan RLS (`owner_slice5_test.dart` — `US04`, `US05`):**
  - Pemilik dapat menambah kos baru dengan `price` numerik dan `available_rooms`.
  - Pemilik B ditolak (`KosAccessDeniedException` / `"Akses ditolak"`) saat mencoba mengubah atau menghapus kos milik Pemilik A (`US04-AC3`).

## 2. Daftar Uji Manual di Perangkat + Supabase
1. Jalankan `supabase/migrations/001_init.sql` di **Supabase SQL Editor**.
2. Jalankan aplikasi dengan `--dart-define=SUPABASE_URL=...` dan `--dart-define=SUPABASE_ANON_KEY=...`.
3. Uji sebagai pengunjung: lihat daftar kos, detail kos, cari, filter harga, dan buka halaman Tentang (`2415051060 - Marcellino Juventa Kurniantara`).
4. Uji sebagai Pemilik A: register/login, tambah kos (termasuk 1 kos dengan `available_rooms = 0`), edit kos, hapus kos.
5. Uji RLS: login sebagai Pemilik B dan pastikan kos Pemilik A tidak dapat diubah atau dihapus.

## 3. Hasil Audit Keamanan
- Tidak ada file `.env`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `service_role` key, atau password yang tersimpan di kode sumber maupun riwayat commit Git.
- Semua konfigurasi Supabase dibaca melalui `String.fromEnvironment` (`--dart-define`).
- Tabel `public.kos` mengaktifkan RLS untuk `SELECT`, `INSERT`, `UPDATE`, dan `DELETE`.
