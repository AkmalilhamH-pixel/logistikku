/// Validasi form dengan pesan error inline berbahasa Indonesia.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static const List<String> allowedStatuses = [
    'Tersedia',
    'Dipinjam',
    'Jatuh Tempo',
    'Kembali',
  ];

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email tidak boleh kosong';
    if (!_emailRegex.hasMatch(v)) return 'Format email tidak valid';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Kata sandi tidak boleh kosong';
    if (v.length < 6) return 'Kata sandi minimal 6 karakter';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    final v = value ?? '';
    if (v.isEmpty) return 'Konfirmasi kata sandi tidak boleh kosong';
    if (v != original) return 'Konfirmasi kata sandi tidak cocok';
    return null;
  }

  // --- Validasi data peminjaman ---

  static String? requiredField(String? value, String label) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$label tidak boleh kosong';
    return null;
  }

  static String? namaBarang(String? value) =>
      requiredField(value, 'Nama barang');

  static String? namaPeminjam(String? value) =>
      requiredField(value, 'Nama peminjam');

  static String? nimKontak(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'NIM / Kontak tidak boleh kosong';
    if (v.length < 5 || !RegExp(r'[0-9]').hasMatch(v)) {
      return 'Masukkan NIM lengkap dan nomor WhatsApp aktif';
    }
    return null;
  }

  static String? tanggalKembali(DateTime? pinjam, DateTime? kembali) {
    if (pinjam == null) return 'Tanggal pinjam tidak boleh kosong';
    if (kembali == null) return 'Tanggal kembali tidak boleh kosong';
    final p = DateTime(pinjam.year, pinjam.month, pinjam.day);
    final k = DateTime(kembali.year, kembali.month, kembali.day);
    if (k.isBefore(p)) {
      return 'Tanggal kembali tidak boleh lebih awal dari tanggal pinjam';
    }
    return null;
  }

  static String? status(String? value) {
    if (value == null || value.isEmpty) return 'Status tidak boleh kosong';
    if (!allowedStatuses.contains(value)) return 'Status tidak valid';
    return null;
  }
}
