import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/error_messages.dart';
import '../core/utils/formatters.dart';
import '../core/utils/validators.dart';
import '../models/peminjaman.dart';
import '../services/auth_service.dart';
import '../services/peminjaman_service.dart';
import 'auth/auth_widgets.dart';

/// Form Tambah / Edit Peminjaman.
///
/// [peminjaman] null = Create, tidak null = Update.
/// Mengembalikan data [Peminjaman] hasil simpan melalui `Navigator.pop`.
class LoanFormScreen extends StatefulWidget {
  const LoanFormScreen({super.key, this.peminjaman});

  final Peminjaman? peminjaman;

  bool get isEdit => peminjaman != null;

  @override
  State<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends State<LoanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaBarangController = TextEditingController();
  final _namaPeminjamController = TextEditingController();
  final _nimKontakController = TextEditingController();
  final _catatanController = TextEditingController();
  final AuthService _auth = AuthService();
  final PeminjamanService _service = PeminjamanService();

  late DateTime _tanggalPinjam;
  late DateTime _tanggalKembali;
  late String _status;
  final _statusKey = GlobalKey<FormFieldState<String>>();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final existing = widget.peminjaman;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    _namaBarangController.text = existing?.namaBarang ?? '';
    _namaPeminjamController.text = existing?.namaPeminjam ?? '';
    _nimKontakController.text = existing?.nimKontak ?? '';
    _catatanController.text = existing?.catatan ?? '';
    _tanggalPinjam = existing?.tanggalPinjam ?? todayDate;
    _tanggalKembali =
        existing?.tanggalKembali ?? todayDate.add(const Duration(days: 3));
    _status = existing?.status ?? 'Dipinjam';
  }

  @override
  void dispose() {
    _namaBarangController.dispose();
    _namaPeminjamController.dispose();
    _nimKontakController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final userId = widget.peminjaman?.userId ?? _auth.currentUser?.id;
    if (userId == null) {
      setState(() {
        _errorMessage =
            'Sesi login tidak ditemukan. Silakan keluar lalu masuk kembali.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final catatan = _catatanController.text.trim();
    final data = Peminjaman(
      id: widget.peminjaman?.id,
      userId: userId,
      namaBarang: _namaBarangController.text.trim(),
      namaPeminjam: _namaPeminjamController.text.trim(),
      nimKontak: _nimKontakController.text.trim(),
      tanggalPinjam: _tanggalPinjam,
      tanggalKembali: _tanggalKembali,
      status: _status,
      catatan: catatan.isEmpty ? null : catatan,
      createdAt: widget.peminjaman?.createdAt,
      updatedAt: widget.peminjaman?.updatedAt,
    );

    try {
      final saved = widget.isEdit
          ? await _service.updatePeminjaman(data)
          : await _service.createPeminjaman(data);
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = friendlyDataError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEdit
        ? 'Edit Peminjaman'
        : 'Tambah Peminjaman';

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 70,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Lengkapi data peminjaman logistik kampus',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthFieldLabel(label: 'Nama Barang'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _namaBarangController,
                  textInputAction: TextInputAction.next,
                  validator: Validators.namaBarang,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Proyektor Epson EB-X500',
                  ),
                ),
                const SizedBox(height: 18),
                const AuthFieldLabel(label: 'Nama Peminjam'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _namaPeminjamController,
                  textInputAction: TextInputAction.next,
                  validator: Validators.namaPeminjam,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Nadia Kusuma',
                  ),
                ),
                const SizedBox(height: 18),
                const AuthFieldLabel(label: 'NIM / Kontak'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nimKontakController,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  validator: Validators.nimKontak,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Contoh: 2201948102 / 0813-4421-9088',
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AuthFieldLabel(label: 'Tanggal Pinjam'),
                          const SizedBox(height: 8),
                          _DateFormField(
                            initialValue: _tanggalPinjam,
                            helpText: 'Pilih Tanggal Pinjam',
                            validator: (value) {
                              if (value == null) {
                                return 'Tanggal pinjam tidak boleh kosong';
                              }
                              return null;
                            },
                            onChanged: (date) {
                              if (date == null) return;
                              setState(() => _tanggalPinjam = date);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AuthFieldLabel(label: 'Tanggal Kembali'),
                          const SizedBox(height: 8),
                          _DateFormField(
                            initialValue: _tanggalKembali,
                            helpText: 'Pilih Tanggal Kembali',
                            validator: (value) =>
                                Validators.tanggalKembali(_tanggalPinjam, value),
                            onChanged: (date) {
                              if (date == null) return;
                              setState(() => _tanggalKembali = date);
                              _formKey.currentState?.validate();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const AuthFieldLabel(label: 'Status'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: _statusKey,
                  initialValue: _status,
                  isExpanded: true,
                  validator: Validators.status,
                  dropdownColor: AppTheme.surface,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppTheme.secondary,
                  ),
                  decoration: const InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  items: Validators.allowedStatuses
                      .map(
                        (status) => DropdownMenuItem<String>(
                          value: status,
                          child: Text(
                            status,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _status = value);
                  },
                ),
                const SizedBox(height: 18),
                const AuthFieldLabel(label: 'Catatan'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _catatanController,
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    hintText:
                        'Contoh: Unit lengkap dengan tas pelindung, remote, dan kabel HDMI 5 meter.',
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  AuthErrorBanner(message: _errorMessage!),
                ],
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: AppTheme.textPrimary,
                          ),
                        )
                      : const Text('Simpan Peminjaman'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Field tanggal dengan validasi inline bergaya dark purple.
class _DateFormField extends StatelessWidget {
  const _DateFormField({
    required this.initialValue,
    required this.helpText,
    required this.validator,
    required this.onChanged,
  });

  final DateTime? initialValue;
  final String helpText;
  final FormFieldValidator<DateTime> validator;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      initialValue: initialValue,
      validator: validator,
      builder: (field) {
        final hasError = field.hasError;
        final selected = field.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final initial = field.value ?? DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: initial,
                  firstDate: DateTime(DateTime.now().year - 5),
                  lastDate: DateTime(DateTime.now().year + 5),
                  helpText: helpText,
                  cancelText: 'Batal',
                  confirmText: 'Pilih',
                );
                if (picked == null) return;
                field.didChange(picked);
                onChanged(picked);
              },
              child: InputDecorator(
                isFocused: false,
                isEmpty: selected == null,
                decoration: InputDecoration(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  errorText: null,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: hasError ? AppTheme.statusDanger : AppTheme.border,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: hasError ? AppTheme.statusDanger : AppTheme.border,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selected == null
                            ? 'Pilih tanggal'
                            : formatTanggalInput(selected),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected == null
                              ? AppTheme.textSecondary
                              : AppTheme.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 15,
                      color: hasError
                          ? AppTheme.statusDanger
                          : AppTheme.secondary,
                    ),
                  ],
                ),
              ),
            ),
            if (hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 14,
                      color: AppTheme.statusDanger,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        field.errorText!,
                        style: const TextStyle(
                          color: AppTheme.statusDanger,
                          fontSize: 11.5,
                          height: 1.3,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
