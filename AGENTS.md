# AGENTS.md — Aturan Kerja AI Agent (KosFinder)

## 1. Konteks Proyek & Dokumen Acuan
Proyek **KosFinder** adalah aplikasi Flutter + Supabase untuk membantu mahasiswa mencari kos dan membantu pemilik kos mengelola data kos.
Sebelum mengerjakan tugas apa pun, baca dan patuhi dokumen berikut:
- [docs/PRD.md](docs/PRD.md) — User stories (`US01`–`US05`) dan acceptance criteria (`US01-AC1`–`US05-AC2`).
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — Arsitektur, navigasi, skema database, dan konfigurasi.
- [docs/TASKS.md](docs/TASKS.md) — Daftar task per slice.
- [supabase/migrations/001_init.sql](supabase/migrations/001_init.sql) — Skema tabel dan kebijakan RLS.

## 2. Aturan Eksekusi Bertahap
- Kerjakan **maksimal satu task** dari `docs/TASKS.md` per permintaan.
- Setelah selesai satu task, berhenti untuk memberi kesempatan Software Engineer (SE) memeriksa, menguji, dan menyetujui sebelum lanjut ke task berikutnya.
- Jangan menambahkan fitur di luar ruang lingkup v1 pada `docs/PRD.md` (tanpa pembayaran, chat, rating, rekomendasi AI, verifikasi identitas, upload foto, atau peta).

## 3. Stack & Arsitektur
- **Frontend:** Flutter (Material 3) dengan state management **Provider** (`ChangeNotifier`).
- **Backend:** **Supabase** (PostgreSQL, Supabase Auth, Row Level Security).
- **Lapisan kode:** `Screen -> Provider -> Repository -> Supabase`. UI (`Screen`) tidak boleh memanggil `SupabaseClient` secara langsung.

## 4. Aturan Keamanan & RLS
- **Dilarang keras** menaruh `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `service_role` key, password, atau file `.env` di dalam source code, chat, atau riwayat Git.
- Konfigurasi runtime wajib dibaca melalui `--dart-define=SUPABASE_URL=...` dan `--dart-define=SUPABASE_ANON_KEY=...` (`String.fromEnvironment`).
- Jangan pernah menggunakan `service_role` key di aplikasi client Flutter.
- Semua tabel publik di Supabase wajib mengaktifkan **Row Level Security (RLS)** agar pemilik hanya dapat mengubah/menghapus data kos miliknya sendiri (`auth.uid() = owner_id`).

## 5. Identitas Aplikasi (Halaman Tentang)
- Halaman **Tentang** wajib menampilkan identitas mahasiswa secara persis:
  `2415051060 - Marcellino Juventa Kurniantara`

## 6. Aturan Commit & Definition of Done (DoD)
- Sertakan ID task pada pesan commit bila mengerjakan task dari `docs/TASKS.md` (contoh: `feat: implementasi daftar kos (ID: S2-T1)`).
- Setiap task dianggap selesai (**Done**) jika:
  1. `flutter analyze` berjalan tanpa error.
  2. `flutter test` lulus seluruhnya.
  3. Perubahan sudah diuji berjalan di target device/emulator/browser.
