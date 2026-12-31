import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/peminjaman.dart';

class LoanDetailScreen extends StatelessWidget {
  const LoanDetailScreen({super.key, required this.peminjaman});

  final Peminjaman peminjaman;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Peminjaman'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.info_outline_rounded, size: 64, color: AppTheme.secondary),
              const SizedBox(height: 20),
              Text(
                peminjaman.namaBarang,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                'Peminjam: ${peminjaman.namaPeminjam}',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
