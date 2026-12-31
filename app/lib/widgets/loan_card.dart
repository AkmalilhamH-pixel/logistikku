import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/peminjaman.dart';
import '../screens/loan_detail_screen.dart';
import 'dashboard_widgets.dart';

class LoanCard extends StatelessWidget {
  const LoanCard({super.key, required this.peminjaman, required this.isTerlambat});

  final Peminjaman peminjaman;
  final bool isTerlambat;

  @override
  Widget build(BuildContext context) {
    final status = isTerlambat && peminjaman.status == 'Dipinjam'
        ? 'Terlambat'
        : peminjaman.status;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => LoanDetailScreen(peminjaman: peminjaman),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      peminjaman.namaBarang,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                peminjaman.namaPeminjam,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                peminjaman.nimKontak,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 12),
              const Divider(color: AppTheme.border, height: 1),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _DateInfo(
                    label: 'Pinjam: ',
                    date: _formatDate(peminjaman.tanggalPinjam),
                    color: AppTheme.textSecondary,
                  ),
                  _DateInfo(
                    label: status == 'Kembali' ? 'Kembali: ' : 'Tempo: ',
                    date: _formatDate(peminjaman.tanggalKembali),
                    color: status == 'Terlambat'
                        ? AppTheme.statusDanger
                        : (status == 'Kembali'
                            ? AppTheme.statusSuccess
                            : AppTheme.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _DateInfo extends StatelessWidget {
  const _DateInfo({required this.label, required this.date, required this.color});

  final String label;
  final String date;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 12),
        children: [
          TextSpan(
            text: label,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          TextSpan(
            text: date,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
