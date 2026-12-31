import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Konfigurasi dan inisialisasi Supabase.
///
/// Kredensial dibaca dari `assets/config.env` (flutter_dotenv) atau dari
/// `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`.
/// Tidak ada API key yang di-hardcode di sini.
class SupabaseConfig {
  SupabaseConfig._();

  static bool _initialized = false;

  /// `true` bila Supabase berhasil diinisialisasi.
  static bool get isInitialized => _initialized;

  static Future<void> init() async {
    if (_initialized) return;

    try {
      await dotenv.load(fileName: 'assets/config.env');
    } catch (_) {
      // Abaikan: konfigurasi mungkin diberikan lewat --dart-define.
    }

    final url = _readEnv('SUPABASE_URL');
    final anonKey = _readEnv('SUPABASE_ANON_KEY');

    if (url == null || anonKey == null) {
      throw StateError(
        'SUPABASE_URL atau SUPABASE_ANON_KEY belum diatur. '
        'Salin assets/config.env.example menjadi assets/config.env lalu isi.',
      );
    }
    if (url.contains('YOUR-PROJECT-ID') || anonKey == 'YOUR-ANON-KEY') {
      throw StateError(
        'SUPABASE_URL / SUPABASE_ANON_KEY masih berisi placeholder. '
        'Isi nilai asli di assets/config.env atau lewat --dart-define.',
      );
    }

    await Supabase.initialize(url: url, publishableKey: anonKey);
    _initialized = true;
  }

  static String? _readEnv(String name) {
    final fromDotenv = dotenv.isInitialized ? dotenv.maybeGet(name) : null;
    final value = (fromDotenv != null && fromDotenv.trim().isNotEmpty)
        ? fromDotenv.trim()
        : (name == 'SUPABASE_URL'
              ? const String.fromEnvironment('SUPABASE_URL')
              : const String.fromEnvironment('SUPABASE_ANON_KEY'));
    return value.isEmpty ? null : value;
  }

  static SupabaseClient get client => Supabase.instance.client;
}
