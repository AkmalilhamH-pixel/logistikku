import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_client.dart';

/// Service autentikasi Supabase (register, login, logout, cek sesi).
class AuthService {
  SupabaseClient get _client => SupabaseConfig.client;

  User? get currentUser => _client.auth.currentUser;

  Session? get currentSession => _client.auth.currentSession;

  /// Cek apakah ada sesi aktif.
  bool get isAuthenticated => _client.auth.currentSession != null;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) {
    return _client.auth.signUp(email: email.trim(), password: password);
  }

  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> resetPassword(String email) {
    return _client.auth.resetPasswordForEmail(email.trim());
  }
}

/// Mengubah error Supabase Auth menjadi pesan ramah pengguna (Indonesia).
String friendlyAuthError(Object error) {
  if (error is AuthException) {
    final code = (error.code ?? '').toLowerCase();
    final message = error.message.toLowerCase();

    if (code == 'invalid_credentials' ||
        message.contains('invalid login credentials')) {
      return 'Email atau kata sandi salah.';
    }
    if (code == 'email_not_confirmed' ||
        message.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Silakan cek kotak masuk email kamu.';
    }
    if (code == 'user_already_exists' ||
        message.contains('already registered') ||
        message.contains('already exists')) {
      return 'Email sudah terdaftar. Silakan masuk menggunakan akun tersebut.';
    }
    if (code == 'weak_password' ||
        (message.contains('password') &&
            (message.contains('should be') || message.contains('at least')))) {
      return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.';
    }
    if (code == 'email_address_invalid' ||
        message.contains('unable to validate email') ||
        message.contains('invalid email')) {
      return 'Format email tidak valid.';
    }
    if (code.contains('rate_limit') ||
        message.contains('rate limit') ||
        message.contains('too many requests')) {
      return 'Terlalu banyak percobaan. Silakan coba lagi beberapa saat lagi.';
    }
    if (code == 'signup_disabled' || message.contains('signups not allowed')) {
      return 'Pendaftaran akun sedang dinonaktifkan.';
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('connection')) {
      return 'Koneksi internet bermasalah. Periksa jaringan lalu coba lagi.';
    }
    return 'Terjadi kesalahan autentikasi. Silakan coba lagi.';
  }
  return 'Terjadi kesalahan. Silakan periksa koneksi lalu coba lagi.';
}
