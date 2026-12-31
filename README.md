# LogistikKU

Aplikasi mobile manajemen peminjaman inventaris berbasis Flutter dan Supabase (Auth, PostgreSQL, RLS).

## Fitur
- Auth: Register, Login, Logout, Auth Gate
- Dashboard: Ringkasan (`Dipinjam`, `Tersedia`, `Jatuh Tempo`), pencarian, filter status
- CRUD `peminjaman`: Tambah, Lihat Detail, Edit, Tandai Kembali, Hapus (dengan konfirmasi)
- Validasi form inline & keamanan RLS per user (`auth.uid()`)

## Stack
- Flutter 3.50.0 / Dart 3.14.0 (Material 3, dark purple theme)
- Supabase (Auth, PostgreSQL, RLS)
- `flutter_dotenv` (`assets/config.env`)

## Struktur
- `app/` — Proyek Flutter (`lib/`, `test/`, `android/`)
- `docs/` — `design_spec.md`, `testing_checklist.md`
- `supabase/schema.sql` — Skema tabel & RLS
- `stitch_assets/screens/` — Referensi UI

## Setup & Jalankan
1. Buat project Supabase dan jalankan `supabase/schema.sql` di SQL Editor.
2. Salin contoh env ke `assets/config.env` (jangan di-commit) lalu isi `SUPABASE_URL` dan `SUPABASE_ANON_KEY`.
3. Di `app/`:
   ```bash
   flutter pub get
   flutter analyze
   flutter run
