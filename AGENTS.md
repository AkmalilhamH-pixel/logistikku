\# Project Rules: LogistikKU (Flutter + Supabase)

\## Tech Stack

\- Frontend: Flutter \& Dart

\- Backend: Supabase (Auth + PostgreSQL + Row Level Security / RLS)

\- Target: Android (bisa dijalankan di emulator/HP fisik dan di-build APK)

\## Mandatory AAS Features

1\. Autentikasi: Register, Login, Logout, dan Auth Gate saat aplikasi dibuka.

2\. Dashboard: Ringkasan total \`Dipinjam\`, \`Tersedia\`, \`Jatuh Tempo\`, search bar, dan filter status.

3\. CRUD Tabel \`peminjaman\`:

   \- Create: Tambah data peminjaman ke Supabase.

   \- Read: Ambil dan tampilkan daftar data real-time/refresh dari Supabase.

   \- Update: Ubah data peminjaman \& fitur ubah status menjadi \`Kembali\`.

   \- Delete: Hapus data dengan dialog konfirmasi terlebih dahulu.

4\. Validasi Form: Pesan error inline berbahasa Indonesia untuk field kosong, format email/password, kontak/NIM, dan tanggal kembali tidak boleh lebih awal dari tanggal pinjam.

\## Security \& Git Hygiene

\- DILARANG meng-hardcode API key, service-role key, password, atau kredensial database di kode.

\- DILARANG meng-commit file \`.env\`. Pastikan \`.env\` ada di \`.gitignore\` dan hanya \`.env.example\` yang masuk ke repository.

\- Gunakan Row Level Security (RLS) pada tabel Supabase agar akses data aman.

\## UI \& Code Quality

\- Ikuti warna, radius, dan istilah UI dari \`docs/design\_spec.md\` serta screenshot di \`stitch\_assets/screens/\`.

\- Pisahkan kode dengan rapi di dalam \`lib/\` (\`core/\`, \`models/\`, \`services/\`, \`screens/\`, \`widgets/\`).

\- Jangan mengubah banyak file sekaligus tanpa menjelaskan rencana singkat terlebih dahulu.
