import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'services/auth_service.dart';
import 'services/supabase_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await SupabaseConfig.init();
  } catch (e) {
    debugPrint('Supabase init error: $e');
  }
  runApp(const LogistikKUApp());
}

class LogistikKUApp extends StatelessWidget {
  const LogistikKUApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LogistikKU',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AuthGate(),
    );
  }
}

/// Menentukan halaman awal berdasarkan status sesi Supabase.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _auth = AuthService();
  Stream<AuthState>? _authStateStream;

  @override
  void initState() {
    super.initState();
    if (SupabaseConfig.isInitialized) {
      _authStateStream = _auth.onAuthStateChange;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!SupabaseConfig.isInitialized) {
      return const _ConfigErrorScreen();
    }

    return StreamBuilder<AuthState>(
      stream: _authStateStream,
      builder: (context, snapshot) {
        final isLoggedIn = _auth.isAuthenticated;
        return isLoggedIn ? const DashboardScreen() : const LoginScreen();
      },
    );
  }
}

class _ConfigErrorScreen extends StatelessWidget {
  const _ConfigErrorScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppTheme.statusWarning.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.statusWarning.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Icon(
                      Icons.key_off_rounded,
                      color: AppTheme.statusWarning,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Konfigurasi belum lengkap',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Aplikasi belum terhubung ke Supabase.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: const Text(
                      '1. Salin assets/config.env.example menjadi assets/config.env.\n'
                      '2. Isi SUPABASE_URL dan SUPABASE_ANON_KEY milik project Supabase kamu.\n'
                      '3. Atau jalankan aplikasi dengan:\n'
                      '   --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...',
                      style: TextStyle(
                        color: AppTheme.secondary,
                        fontSize: 12.5,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
