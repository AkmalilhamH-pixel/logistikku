/// Validasi form dengan pesan error inline berbahasa Indonesia.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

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
}
