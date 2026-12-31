# Testing Checklist — LogistikKU

Gunakan checklist ini sebagai panduan saat melakukan rekaman video demo atau pengujian manual (User Acceptance Testing / UAT) untuk laporan AAS.

| No | Modul | Skenario Uji | Hasil yang Diharapkan | Status |
|----|-------|--------------|-----------------------|--------|
| **1** | **Autentikasi** | Register akun baru | Akun berhasil dibuat, dialihkan ke Dashboard atau snackbar instruksi verifikasi email muncul. | [ ] |
| 2 | | Register email duplikat | Muncul pesan error: "Email sudah terdaftar. Silakan masuk menggunakan akun tersebut." | [ ] |
| 3 | | Login valid | Dialihkan ke halaman Dashboard secara otomatis oleh AuthGate. | [ ] |
| 4 | | Login invalid (password salah) | Muncul pesan error inline: "Email atau kata sandi salah." | [ ] |
| 5 | | Lupa Sandi | Masukkan email dan tekan "Kirim", snackbar konfirmasi pengiriman tautan reset muncul. | [ ] |
| 6 | | Logout | Dialihkan kembali ke halaman Login dan sesi di Supabase berakhir. | [ ] |
| **2** | **Dashboard** | Tampil Summary Cards | Angka di kartu **Dipinjam**, **Tersedia**, dan **Jatuh Tempo** sesuai dengan data di database. | [ ] |
| 7 | | Search Bar | Ketik nama barang, daftar filter seketika menampilkan item yang cocok. | [ ] |
| 8 | | Filter Chip | Tap chip "Terlambat", daftar hanya menampilkan item dengan status Jatuh Tempo atau tanggal kembali sudah lewat. | [ ] |
| 9 | | Refresh | Tarik layar ke bawah (Pull to refresh), indikator loading muncul dan data terbarui. | [ ] |
| **3** | **CRUD** | Create (Tambah) | Isi form lengkap, tekan "Simpan Peminjaman", data baru muncul di list dan snackbar sukses tampil. | [ ] |
| 10 | | Read (Detail) | Tap kartu peminjaman, layar Detail terbuka menampilkan semua informasi: nama, NIM, kontak, tanggal, status, catatan. | [ ] |
| 11 | | Update (Edit) | Ubah data peminjaman, simpan, data di layar Detail dan Dashboard segera terperbarui. | [ ] |
| 12 | | Tandai Kembali | Tekan tombol "Tandai Kembali" di layar Detail, status berubah menjadi "Kembali" dan tombol dinonaktifkan. | [ ] |
| 13 | | Delete (Hapus) | Tekan ikon hapus, muncul dialog konfirmasi. Pilih "Hapus", dialihkan ke Dashboard dan item hilang. | [ ] |
| **4** | **Validasi** | Field Kosong | Tekan simpan tanpa isi nama, muncul pesan: "Nama barang tidak boleh kosong", dsb. | [ ] |
| 14 | | Tanggal Kembali Invalid | Pilih tanggal kembali sebelum tanggal pinjam, muncul pesan: "Tanggal kembali tidak boleh lebih awal dari tanggal pinjam." | [ ] |
| 15 | | NIM / Kontak Invalid | Isi NIM hanya 2 digit, muncul pesan: "Masukkan NIM lengkap dan nomor WhatsApp aktif." | [ ] |
| **5** | **Security** | Row Level Security (RLS) | Login dengan User A, pastikan data milik User B tidak muncul di Dashboard/List (Data Isolasition). | [ ] |

---

### Tips Rekaman Demo
1. Mulai dari layar **Login** → lakukan login.
2. Tunjukkan **Dashboard** → coba **Search** dan **Filter**.
3. Lakukan **Tambah Peminjaman** (Create) → tunjukkan validasi tanggal jika ditarik ke belakang.
4. Buka **Detail** → coba **Tandai Kembali**.
5. Coba **Edit** salah satu field (misal nama peminjam).
6. Terakhir, lakukan **Hapus** (tunjukkan dialog konfirmasinya).
7. Akhiri dengan **Logout**.
