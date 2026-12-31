# KosFinder (`v0.1.0`)

Aplikasi pencarian kos untuk mahasiswa dan pengelolaan data kos untuk pemilik menggunakan **Flutter**, **Provider**, dan **Supabase** (PostgreSQL + Auth + Row Level Security).

**Identitas Pengembang:**
`2415051060 - Marcellino Juventa Kurniantara`

## Fitur Utama (v1)
- Daftar kos publik beserta detail lengkap, kontak WhatsApp, dan status `"Penuh"` bila kamar tersedia `0`.
- Pencarian nama/alamat (case-insensitive) dan filter harga maksimal.
- Autentikasi pemilik kos (Login, Register, Logout) melalui Supabase Auth.
- CRUD kos milik sendiri dengan perlindungan **Row Level Security (RLS)** di Supabase.
- Halaman Tentang aplikasi.

## Setup Database (Supabase)
1. Buka **SQL Editor** pada proyek Supabase Anda.
2. Jalankan isi file [supabase/migrations/001_init.sql](supabase/migrations/001_init.sql) untuk membuat tabel `public.kos` beserta policy RLS.

## Menjalankan Aplikasi
```bash
flutter run --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

## Build APK Release
```bash
flutter build apk --release --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

## Pengujian
```bash
flutter analyze
flutter test
```
