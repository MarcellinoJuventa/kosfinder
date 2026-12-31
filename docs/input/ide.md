# Ide: KosFinder

## Pengguna
- **Pencari kos (Mahasiswa / Masyarakat):** mencari kos di sekitar kampus tanpa perlu login untuk melihat daftar dan detail kos.
- **Pemilik kos:** memublikasikan serta mengelola data kos miliknya (wajib login).

## Masalah
Informasi kos masih tersebar di media sosial, grup WhatsApp, dan dari mulut ke mulut. Pencari kesulitan membandingkan harga, area, dan fasilitas secara cepat, sementara pemilik kos kesulitan memperbarui informasi ketersediaan kamar.

## Yang Diharapkan Bisa Dilakukan
- **Pencari:** melihat daftar kos, membuka detail kos, mencari berdasarkan area/nama, serta menyaring berdasarkan harga maksimal dan fasilitas.
- **Pemilik:** mendaftar, masuk (login), menambah kos baru, serta mengubah dan menghapus kos MILIKNYA SENDIRI.

## Batasan (Scope Versi Pertama)
- Aplikasi mobile Android dibuat dengan Flutter dan backend Supabase (PostgreSQL + Auth + RLS).
- Versi pertama **TIDAK** mencakup: pembayaran online, fitur chat langsung, ulasan dan rating, rekomendasi AI, verifikasi identitas pemilik, upload foto, dan peta interaktif.
