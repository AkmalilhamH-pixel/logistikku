import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/error_messages.dart';
import '../core/utils/formatters.dart';
import '../models/peminjaman.dart';
import '../services/peminjaman_service.dart';
import '../widgets/dashboard_widgets.dart';
import 'loan_form_screen.dart';

class LoanDetailScreen extends StatefulWidget {
  const LoanDetailScreen({super.key, required this.peminjaman});

  final Peminjaman peminjaman;

  @override
  State<LoanDetailScreen> createState() => _LoanDetailScreenState();
}

class _LoanDetailScreenState extends State<LoanDetailScreen> {
  final PeminjamanService _service = PeminjamanService();
  late Peminjaman _peminjaman;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _peminjaman = widget.peminjaman;
  }

  bool get _isKembali => _peminjaman.status == 'Kembali';

  bool get _isTerlambat {
    if (_isKembali || _peminjaman.status == 'Tersedia') return false;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final tempo = DateTime(
      _peminjaman.tanggalKembali.year,
      _peminjaman.tanggalKembali.month,
      _peminjaman.tanggalKembali.day,
    );
    return tempo.isBefore(todayDate);
  }

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push<Peminjaman>(
      MaterialPageRoute<Peminjaman>(
        builder: (_) => LoanFormScreen(peminjaman: _peminjaman),
      ),
    );
    if (!mounted || updated == null) return;
    setState(() => _peminjaman = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data peminjaman berhasil diperbarui.')),
    );
  }

  Future<void> _tandaiKembali() async {
    final id = _peminjaman.id;
    if (id == null || _isBusy || _isKembali) return;

    setState(() => _isBusy = true);
    try {
      final updated = await _service.tandaiKembali(id);
      if (!mounted) return;
      setState(() {
        _peminjaman = updated;
        _isBusy = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Peminjaman ditandai kembali.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyDataError(e))),
      );
    }
  }

  Future<void> _delete() async {
    final id = _peminjaman.id;
    if (id == null || _isBusy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Hapus Peminjaman?',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Data peminjaman "${_peminjaman.namaBarang}" akan dihapus permanen '
          'dan tidak dapat dikembalikan.',
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.textSecondary,
            ),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.statusDanger,
              foregroundColor: AppTheme.textPrimary,
              minimumSize: const Size(96, 44),
              padding: const EdgeInsets.symmetric(horizontal: 18),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isBusy = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await _service.deletePeminjaman(id);
      if (!mounted) return;
      navigator.pop(true);
      messenger.showSnackBar(
        const SnackBar(content: Text('Data peminjaman berhasil dihapus.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      messenger.showSnackBar(
        SnackBar(content: Text(friendlyDataError(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _peminjaman;
    final statusBadge = _isTerlambat ? 'Terlambat' : p.status;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Peminjaman'),
        actions: [
          IconButton(
            tooltip: 'Hapus',
            onPressed: _isBusy ? null : _delete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppTheme.statusDanger,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.primary.withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            color: AppTheme.secondary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.namaBarang,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'ID: ${p.id ?? '-'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 10.5,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(status: statusBadge),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Divider(color: AppTheme.border, height: 1),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _InfoItem(
                            label: 'Nama Peminjam',
                            value: p.namaPeminjam,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoItem(
                            label: 'NIM / Kontak',
                            value: p.nimKontak,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _InfoItem(
                            label: 'Tanggal Pinjam',
                            value: formatTanggal(p.tanggalPinjam),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoItem(
                            label: 'Jatuh Tempo',
                            value: formatTanggal(p.tanggalKembali),
                            valueColor: _isTerlambat
                                ? AppTheme.statusDanger
                                : (p.status == 'Kembali'
                                    ? AppTheme.statusSuccess
                                    : null),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _InfoItem(label: 'Status', value: p.status),
                    if (p.createdAt != null) ...[
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _InfoItem(
                              label: 'Dibuat',
                              value: formatWaktu(p.createdAt!),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _InfoItem(
                              label: 'Diperbarui',
                              value: formatWaktu(p.updatedAt ?? p.createdAt!),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 18),
                    const Divider(color: AppTheme.border, height: 1),
                    const SizedBox(height: 16),
                    const Text(
                      'Catatan Kelengkapan',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      (p.catatan == null || p.catatan!.trim().isEmpty)
                          ? 'Tidak ada catatan.'
                          : p.catatan!,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed:
                                (_isBusy || _isKembali) ? null : _tandaiKembali,
                            icon: _isBusy
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: AppTheme.textPrimary,
                                    ),
                                  )
                                : const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 18,
                                  ),
                            label: const Text(
                              'Tandai Kembali',
                              style: TextStyle(fontSize: 13.5),
                            ),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 48),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed: _isBusy ? null : _edit,
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Edit'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.textPrimary,
                            minimumSize: const Size(96, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            side: const BorderSide(color: AppTheme.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _delete,
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('Hapus Peminjaman'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.statusDanger,
                backgroundColor: AppTheme.statusDanger.withValues(alpha: 0.08),
                minimumSize: const Size(double.infinity, 50),
                side: BorderSide(
                  color: AppTheme.statusDanger.withValues(alpha: 0.5),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppTheme.textPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}
