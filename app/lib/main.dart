import 'package:material_ui/material_ui.dart';
import 'core/theme/app_theme.dart';
import 'services/supabase_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await SupabaseConfig.init();
  } catch (e) {
    debugPrint('Supabase init error (env might be template): $e');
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
      home: Scaffold(
        appBar: AppBar(
          title: const Text('LogistikKU'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.inventory_2_outlined, size: 64, color: AppTheme.primary),
                const SizedBox(height: 24),
                const Text(
                  'LogistikKU',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Kelola peminjaman peralatan organisasi & kampus dalam satu genggaman.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {},
                  child: const Text('Masuk'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
