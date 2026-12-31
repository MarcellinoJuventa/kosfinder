# Product Requirements Document (PRD): KosFinder

## 1. Masalah dan Tujuan Terukur
**Masalah:** Informasi kos tersebar di media sosial dan grup pesan sehingga pencari sulit membandingkan harga/area, sedangkan pemilik kos kesulitan memperbarui data kos.
**Tujuan Terukur:**
- Pencari kos dapat melihat daftar, membuka detail, mencari, dan memfilter kos dalam ≤ 3 ketukan tanpa login.
- Pemilik kos dapat mendaftar, login, serta melakukan operasi tambah, ubah, dan hapus kos miliknya sendiri dengan 100% penegakan hak akses di backend (RLS).

## 2. Pengguna
- **Pencari Kos (Guest):** Tidak perlu login; dapat melihat daftar, detail, pencarian, dan filter kos.
- **Pemilik Kos (Owner):** Wajib login (Supabase Auth); dapat mengelola (tambah/ubah/hapus) kos miliknya sendiri.

## 3. Scope Versi 1
**Masuk Scope:**
- Daftar dan detail kos dari Supabase (tanpa login untuk pencari).
- Pencarian berdasarkan nama/area (*case-insensitive*) dan filter harga maksimal.
- Registrasi, login, dan logout pemilik kos.
- Tambah, ubah, dan hapus kos milik pemilik yang sedang login.
- *(Bonus Slice 5)* Ketersediaan kamar (`available_rooms`, jika `0` tampil `"Penuh"`).
- Halaman About menampilkan `2415051060 - Marcellino Juventa Kurniantara`.

**TIDAK Masuk Scope:**
- Pembayaran online, fitur chat langsung, ulasan/rating, rekomendasi AI, verifikasi KTP/identitas, upload foto, dan peta interaktif.

## 4. Non-Functional Requirements (NFR)
- **Keamanan:** Hak akses **ditegakkan di backend** menggunakan Row Level Security (RLS) PostgreSQL Supabase (bukan hanya menyembunyikan tombol di UI); `service_role` key dan `.env` tidak pernah ada di kode/repo.
- **Keandalan:** Aplikasi tidak crash saat internet mati atau data kosong; tersedia pesan error yang jelas dan tombol coba lagi (*retry*).
- **Kemudahan Pakai:** Pencarian *case-insensitive*, validasi form langsung terlihat, serta dialog konfirmasi sebelum menghapus kos.
- **Performa:** Daftar kos dimuat asinkron dengan indikator loading dan hanya mengambil kolom yang dibutuhkan.
- **Privasi:** Data akun pemilik hanya digunakan untuk kepemilikan kos (`owner_id`) dan kontak yang dicantumkan secara sadar.

## 5. User Stories & Acceptance Criteria

### US01 — Melihat Daftar dan Detail Kos
*Sebagai pencari kos, saya ingin melihat daftar dan detail kos tanpa login, agar dapat membandingkan pilihan kos dengan cepat.*
- **US01-AC1:** **Given** aplikasi dibuka dan koneksi tersedia, **When** halaman daftar kos dimuat, **Then** daftar kos dari Supabase tampil beserta nama, area, dan harga per bulan.
- **US01-AC2:** **Given** daftar kos tampil, **When** pencari mengetuk salah satu item kos, **Then** halaman detail kos terbuka menampilkan informasi lengkap kos tersebut.
- **US01-AC3:** **Given** belum ada data kos di database, **When** daftar dimuat, **Then** tampil pesan data kos masih kosong (tidak crash).
- **US01-AC4:** **Given** koneksi internet mati/gagal, **When** aplikasi memuat daftar kos, **Then** tampil pesan kesalahan yang ramah beserta tombol coba lagi (tidak crash).

### US02 — Pencarian dan Filter Harga
*Sebagai pencari kos, saya ingin mencari area/nama dan memfilter harga maksimal, agar menemukan kos sesuai anggaran.*
- **US02-AC1:** **Given** daftar kos tampil, **When** pencari mengetik `"singaraja"` atau `"Singaraja"`, **Then** hasil pencarian menampilkan kos yang cocok secara *case-insensitive*.
- **US02-AC2:** **Given** daftar kos tampil, **When** pencari memilih/memasukkan filter harga maksimal Rp2.000.000, **Then** kos seharga Rp900.000 tampil sedangkan kos Rp2.500.000 tidak tampil.
- **US02-AC3:** **Given** kata kunci/filter tidak cocok dengan kos mana pun, **When** penyaringan diterapkan, **Then** tampil pesan hasil pencarian kosong.

### US03 — Autentikasi Pemilik Kos
*Sebagai pemilik kos, saya ingin mendaftar, login, dan logout, agar dapat mengelola kos milik saya secara aman.*
- **US03-AC1:** **Given** pengguna berada di halaman Login/Register, **When** mendaftar atau login dengan email dan password valid, **Then** pengguna masuk ke aplikasi sebagai pemilik kos terautentikasi.
- **US03-AC2:** **Given** pemilik memasukkan password salah atau email tidak valid, **When** menekan Login, **Then** login ditolak dan muncul pesan error autentikasi.
- **US03-AC3:** **Given** pemilik sudah login, **When** menekan tombol Logout, **Then** session dihapus dan pengguna kembali ke mode pencari (tanpa tombol kelola kos).

### US04 — Mengelola Kos Milik Sendiri
*Sebagai pemilik kos yang login, saya ingin menambah, mengubah, dan menghapus kos milik saya, agar informasi kos selalu akurat.*
- **US04-AC1:** **Given** Pemilik A sudah login, **When** mengisi form tambah kos valid (nama, area, harga > 0) dan menyimpan, **Then** kos baru tersimpan di Supabase dengan `owner_id` Pemilik A dan muncul di daftar.
- **US04-AC2:** **Given** Pemilik A melihat kos miliknya, **When** mengubah data atau menghapus kos (setelah konfirmasi dialog), **Then** perubahan/penghapusan berhasil tersimpan di Supabase.
- **US04-AC3:** **Given** Pemilik B sudah login, **When** Pemilik B mencoba mengubah atau menghapus kos milik Pemilik A (baik lewat UI maupun langsung ke API/backend), **Then** operasi ditolak oleh RLS Supabase dan data Pemilik A tetap utuh.

### US05 (Bonus) — Ketersediaan Kamar
*Sebagai pencari dan pemilik kos, saya ingin melihat dan memperbarui jumlah kamar tersedia, agar pencari tahu kos masih tersedia atau penuh.*
- **US05-AC1:** **Given** Pemilik mengubah jumlah kamar menjadi `0`, **When** pencari membuka detail/daftar kos tersebut, **Then** status ketersediaan tampil `"Penuh"`.
- **US05-AC2:** **Given** jumlah kamar > `0`, **When** pencari melihat detail kos, **Then** tampil jumlah kamar yang masih tersedia.
