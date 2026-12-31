# LogistikKU — Aplikasi Pencatatan Peminjaman Barang

**LogistikKU** adalah aplikasi mobile berbasis Flutter + Supabase yang dirancang untuk mencatat dan mengelola peminjaman barang/inventaris organisasi maupun kampus. Aplikasi ini memungkinkan pengguna untuk mendaftar, login, melihat dashboard ringkasan, serta melakukan operasi CRUD lengkap pada data peminjaman dengan autentikasi berbasis email dan kebijakan keamanan (RLS) di tingkat database.

---

## 📋 Fitur Utama

1. **Autentikasi**
   - Register (daftar akun baru)
   - Login (masuk dengan email & password)
   - Logout (keluar dari sesi)
   - Auth Gate: halaman Login tampil jika belum login, Dashboard jika sudah login

2. **Dashboard**
   - Ringkasan jumlah peminjaman: **Dipinjam**, **Tersedia**, **Jatuh Tempo**
   - Pencarian cepat berdasarkan nama barang, nama peminjam, atau NIM/kontak
   - Filter status: Semua, Dipinjam, Terlambat, Kembali
   - List kartu peminjaman dengan detail tanggal, status badge, dan navigasi ke detail

3. **CRUD Peminjaman**
   - **Create**: Tambah data peminjaman melalui form lengkap dengan validasi
   - **Read**: Tampilkan daftar data real-time dari Supabase
   - **Update**: Edit data peminjaman (termasuk fitur "Tandai Kembali")
   - **Delete**: Hapus data dengan dialog konfirmasi

4. **Validasi Form**
   - Pesan error inline berbahasa Indonesia untuk field kosong, format email, panjang password, konfirmasi password, dan batas tanggal kembali
   - Mapping error Supabase ke pesan pengguna yang ramah

5. **Keamanan Data**
   - Row Level Security (RLS) di Supabase PostgreSQL
   - Kebijakan: pengguna hanya bisa melihat & mengelola datanya sendiri (via `auth.uid()`)
   - Tidak ada API key / secret yang di-hardcode di kode

---

## 🛠️ Teknologi

| Komponen | Teknologi |
|----------|-----------|
| **Frontend** | Flutter 3.50.0, Dart 3.14.0 |
| **UI** | Material Design 3 (custom dark purple theme) |
| **Backend** | Supabase (Auth + PostgreSQL + RLS) |
| **State Management** | setState + Navigator (tidak ada dependency eksternal) |
| **Env Management** | `flutter_dotenv` + `assets/config.env` |
| **Testing** | `flutter_test` |

---

## 📁 Struktur Folder `lib/`

```
lib/
├── core/
│   ├── theme/          # app_theme.dart (warna, radius, typografi)
│   ├── constants/      # konstanta UI & string
│   └── utils/          # validators.dart, formatters.dart, error_messages.dart
├── models/             # peminjaman.dart (fromJson/toJson)
├── services/           # supabase_client.dart, auth_service.dart, peminjaman_service.dart
├── screens/            # login_screen.dart, register_screen.dart, dashboard_screen.dart
│   └── auth/           # auth_widgets.dart
├── widgets/            # dashboard_widgets.dart, loan_card.dart, status_badge.dart
└── main.dart           # entry point + AuthGate
```

---

## ⚙️ Setup Supabase

1. **Buat project Supabase** di [supabase.com](https://supabase.com).
2. **Aktifkan Auth** (Email & Password) di dashboard Supabase.
3. **Jalankan SQL** di `supabase/schema.sql` di dalam project Supabase (Editor SQL):
   ```sql
   -- Tabel utama peminjaman barang organisasi/kampus
   create table if not exists public.peminjaman (
     id uuid primary key default gen_random_uuid(),
     user_id uuid not null references auth.users(id) on delete cascade,
     nama_barang text not null,
     nama_peminjam text not null,
     nim_kontak text not null,
     tanggal_pinjam date not null,
     tanggal_kembali date not null,
     status text not null default 'Dipinjam'
       check (status in ('Tersedia', 'Dipinjam', 'Jatuh Tempo', 'Kembali')),
     catatan text,
     created_at timestamptz not null default now(),
     updated_at timestamptz not null default now(),
     constraint tanggal_kembali_valid check (tanggal_kembali >= tanggal_pinjam)
   );

   create index if not exists idx_peminjaman_user_id on public.peminjaman(user_id);
   create index if not exists idx_peminjaman_status on public.peminjaman(status);
   create index if not exists idx_peminjaman_tanggal_kembali on public.peminjaman(tanggal_kembali);

   -- Aktifkan Row Level Security (RLS)
   alter table public.peminjaman enable row level security;

   -- Kebijakan akses: pengguna hanya bisa melihat & mengelola datanya sendiri
   create policy "peminjaman_select_own" on public.peminjaman for select using (auth.uid() = user_id);
   create policy "peminjaman_insert_own" on public.peminjaman for insert with check (auth.uid() = user_id);
   create policy "peminjaman_update_own" on public.peminjaman for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
   create policy "peminjaman_delete_own" on public.peminjaman for delete using (auth.uid() = user_id);
   ```
4. **Catatan**: Konfigurasi RLS menggunakan `auth.uid()` agar setiap user hanya bisa mengelola data miliknya sendiri.

---

## 🔧 Konfigurasi `.env`

File kredensial **jangan pernah di-commit**. Salin `.env.example` menjadi `assets/config.env` lalu isi dengan nilai project Supabase kamu.

### `assets/config.env.example` (sudah ada di repo)
```text
SUPABASE_URL=https://YOUR-PROJECT-ID.supabase.co
SUPABASE_ANON_KEY=YOUR-ANON-KEY
```

### `assets/config.env` (buat sendiri, tidak ikut commit)
```text
SUPABASE_URL=https://abcdefg123.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### Cara paket di Flutter

1. Tambahkan asset ke `pubspec.yaml`:
   ```yaml
   flutter:
     assets:
       - assets/config.env
   ```
2. Baca di kode via `flutter_dotenv` (lihat `lib/services/supabase_client.dart`):
   ```dart
   await dotenv.load(fileName: 'assets/config.env');
   final url = dotenv.get('SUPABASE_URL');
   final key = dotenv.get('SUPABASE_ANON_KEY');
   ```

---

## 🚀 Menjalankan & Build APK

### 1. Persiapan Awal
```bash
# Clone repo
git clone <repository-url>
cd logistikku

# Instal dependensi
flutter pub get
```

### 2. Konfigurasi Environment
```bash
# Salin file contoh
cp assets/config.env.example assets/config.env

# Isi nilai SUPABASE_URL & SUPABASE_ANON_KEY di assets/config.env
# Atau jalankan lewat Dart-define:
# flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

### 3. Jalankan di Emulator / Perangkat
```bash
flutter run
# atau untuk Android specifically:
flutter run -d android
```

### 4. Build APK Rilis
```bash
flutter build apk --release
# APK akan berada di: build/app/outputs/flutter-apk/app-release.apk
```

### 5. Catatan Rilis
- File `assets/config.env` **wajib** ada di lokal & CI, tapi **harus di `.gitignore`**.
- File `.env` & file rahasia lain **tidak pernah** di-commit ke Git.
- Gunakan `--dart-define` di CI/CD untuk menambahkan kredensial secara aman tanpa file fisik.

---

## 📦 Catatan & Keamanan

- **Tidak ada kredensial API** yang di-hardcode di kode Dart. Semua baca dari `assets/config.env`.
- File `.env` dan `assets/config.env` sudah terdaftar di `.gitignore`.
- RLS di Supabase memastikan setiap user hanya bisa mengakses data miliknya sendiri (`auth.uid() = user_id`).
- Aplikasi diuji dengan `flutter test` (8 skenario uji) dan `flutter analyze` (0 error, 0 warning).

---
*Dokumentasi dibuat untuk memenuhi persyaratan AAS (Aplikasi Ajar Sistem) dan memudahkan rekaman video demo.*