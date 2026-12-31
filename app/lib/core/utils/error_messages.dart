import 'package:supabase_flutter/supabase_flutter.dart';

/// Mengubah error Supabase (Postgrest) menjadi pesan ramah pengguna.
String friendlyDataError(Object error) {
  if (error is PostgrestException) {
    final code = error.code ?? '';
    final message = error.message.toLowerCase();

    if (code == '42501' ||
        message.contains('row-level security') ||
        message.contains('permission denied')) {
      return 'Akses ditolak. Pastikan kamu sudah masuk dengan akun yang benar.';
    }
    if (code == '23514' || message.contains('tanggal_kembali_valid')) {
      return 'Tanggal kembali tidak boleh lebih awal dari tanggal pinjam.';
    }
    if (code == '23503') {
      return 'Sesi pengguna tidak valid. Silakan masuk kembali.';
    }
    if (code == '23505') {
      return 'Data duplikat terdeteksi.';
    }
    if (message.contains('invalid input syntax for type date')) {
      return 'Format tanggal tidak valid.';
    }
    if (message.contains('network') ||
        message.contains('failed host lookup') ||
        message.contains('socket') ||
        message.contains('connection')) {
      return 'Koneksi internet bermasalah. Periksa jaringan lalu coba lagi.';
    }
    return 'Gagal memproses data. Silakan coba lagi.';
  }

  final message = error.toString().toLowerCase();
  if (message.contains('network') ||
      message.contains('failed host lookup') ||
      message.contains('socket') ||
      message.contains('connection') ||
      message.contains('timeout')) {
    return 'Koneksi internet bermasalah. Periksa jaringan lalu coba lagi.';
  }
  return 'Terjadi kesalahan. Silakan coba lagi.';
}
