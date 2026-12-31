# Architecture — KosFinder (v1)

## 1. Pola Arsitektur
KosFinder menggunakan arsitektur berlapis yang sederhana dan mudah diuji:

`Screen (UI) -> Provider (State) -> Repository (Data Access) -> Supabase (Auth & PostgreSQL)`

- **Screen:** Menampilkan UI, menangani input pengguna, serta menampilkan state `loading`, `empty`, `error`, dan `data` dari `Provider`.
- **Provider:** Mengelola state aplikasi (`ChangeNotifier`), memanggil `Repository`, dan memetakan error menjadi pesan ramah pengguna.
- **Repository:** Satu-satunya lapisan yang berkomunikasi dengan `SupabaseClient` atau sumber data lokal/mock untuk unit test.
- **Supabase:** Menyediakan autentikasi email/password (`Supabase Auth`) dan database PostgreSQL dengan kebijakan **Row Level Security (RLS)**.

## 2. Daftar Layar & Alur Navigasi
1. **Halaman Daftar Kos (`KosListScreen`)** — Halaman awal (`/`): menampilkan daftar kos, kolom pencarian nama/lokasi (case-insensitive), filter harga maksimal, tombol navigasi ke **Kelola Kos / Login Pemilik**, dan ikon info menuju **Tentang**.
2. **Halaman Detail Kos (`KosDetailScreen`)** — Menampilkan nama, alamat, harga numerik terformat, fasilitas, status/jumlah kamar tersedia (`available_rooms == 0` tampil `"Penuh"`), dan kontak WhatsApp pemilik.
3. **Halaman Auth Pemilik (`AuthScreen`)** — Login dan Register pemilik kos menggunakan email & password.
4. **Halaman Kelola Kos (`OwnerDashboardScreen` & `KosFormScreen`)** — Khusus pemilik yang sudah login: menampilkan daftar kos milik sendiri, tambah kos baru, edit kos, dan hapus kos.
5. **Halaman Tentang (`AboutScreen`)** — Menampilkan nama aplikasi, versi, dan identitas pembuat: `2415051060 - Marcellino Juventa Kurniantara`.

## 3. Skema Database (`public.kos`)
Skema didefinisikan pada `supabase/migrations/001_init.sql`:
- `id` (`uuid`, PK, `gen_random_uuid()`)
- `owner_id` (`uuid`, FK -> `auth.users(id)`, `not null`)
- `name` (`text`, `not null`)
- `address` (`text`, `not null`)
- `price` (`integer`, `not null`, `>= 0`) — disimpan sebagai tipe numerik agar filter harga maksimal (`<=`) akurat dan cepat.
- `facilities` (`text`, `not null`, default `''`)
- `whatsapp` (`text`, `not null`)
- `available_rooms` (`integer`, `not null`, default `1`, `>= 0`) — mendukung `US05` (tampil `"Penuh"` jika `0`).
- `created_at`, `updated_at` (`timestamptz`)

Kebijakan RLS pada `public.kos`:
- `SELECT`: terbuka untuk `anon` dan `authenticated` (`using (true)`).
- `INSERT`: hanya `authenticated` dengan `with check (auth.uid() = owner_id)`.
- `UPDATE`: hanya `authenticated` dengan `using (auth.uid() = owner_id)` dan `with check (auth.uid() = owner_id)`.
- `DELETE`: hanya `authenticated` dengan `using (auth.uid() = owner_id)`.

## 4. Konfigurasi, Paket, & Build Rilis
- **Konfigurasi:** `SUPABASE_URL` dan `SUPABASE_ANON_KEY` disuntikkan saat build/run via `--dart-define` menggunakan `String.fromEnvironment`.
- **Paket utama & kaitannya dengan User Stories:**
  - `provider`: manajemen state untuk `US01` (daftar/detail kos), `US02` (pencarian/filter), `US03` (status auth), dan `US04` (CRUD pemilik).
  - `supabase_flutter`: koneksi Auth & PostgreSQL/RLS untuk `US01`–`US05`.
- **Build & Rilis:** Release Android dibangun dengan `flutter build apk --release --dart-define=...` dan dipublikasikan melalui GitHub Release (`v0.1.0`).
