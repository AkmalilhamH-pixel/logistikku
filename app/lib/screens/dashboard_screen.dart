import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/error_messages.dart';
import '../models/peminjaman.dart';
import '../services/auth_service.dart';
import '../services/peminjaman_service.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/loan_card.dart';
import 'loan_detail_screen.dart';
import 'loan_form_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _auth = AuthService();
  final PeminjamanService _peminjamanService = PeminjamanService();
  final TextEditingController _searchController = TextEditingController();

  String _filterStatus = 'Semua';
  String _searchQuery = '';
  bool _isLoggingOut = false;

  late Future<List<Peminjaman>> _peminjamanFuture;

  @override
  void initState() {
    super.initState();
    _peminjamanFuture = _peminjamanService.getAllPeminjaman();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _peminjamanFuture = _peminjamanService.getAllPeminjaman();
    });
  }

  Future<void> _refresh() async {
    final future = _peminjamanService.getAllPeminjaman();
    setState(() => _peminjamanFuture = future);
    try {
      await future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  Future<void> _logout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);
    try {
      await _auth.signOut();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoggingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyAuthError(e))),
      );
    }
  }

  Future<void> _openCreate() async {
    final created = await Navigator.of(context).push<Peminjaman>(
      MaterialPageRoute<Peminjaman>(builder: (_) => const LoanFormScreen()),
    );
    if (!mounted) return;
    if (created != null) {
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Peminjaman berhasil ditambahkan.')),
      );
    }
  }

  Future<void> _openDetail(Peminjaman peminjaman) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => LoanDetailScreen(peminjaman: peminjaman),
      ),
    );
    if (!mounted) return;
    // Selalu refresh setelah kembali dari detail agar perubahan tercermin.
    _reload();
  }

  bool _checkTerlambat(Peminjaman p) {
    if (p.status == 'Kembali' || p.status == 'Tersedia') return false;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final tempoDate = DateTime(
      p.tanggalKembali.year,
      p.tanggalKembali.month,
      p.tanggalKembali.day,
    );
    return tempoDate.isBefore(todayDate);
  }

  @override
  Widget build(BuildContext context) {
    final email = _auth.currentUser?.email ?? 'Pengguna';
    final displayName = email.split('@')[0];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.2),
              child: Text(
                displayName.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, $displayName',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Koordinator Logistik',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _isLoggingOut ? null : _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: AppTheme.primary,
        backgroundColor: AppTheme.surface,
        child: FutureBuilder<List<Peminjaman>>(
          future: _peminjamanFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _ErrorState(
                message: friendlyDataError(snapshot.error!),
                onRetry: _reload,
              );
            }

            final allData = snapshot.data ?? [];

            // Hitung ringkasan dashboard.
            var countDipinjam = 0;
            var countTersedia = 0;
            var countJatuhTempo = 0;
            for (final p in allData) {
              final terlambat = _checkTerlambat(p);
              if (p.status == 'Dipinjam') countDipinjam++;
              if (p.status == 'Tersedia' || p.status == 'Kembali') {
                countTersedia++;
              }
              if (p.status == 'Jatuh Tempo' || terlambat) countJatuhTempo++;
            }

            final query = _searchQuery.trim().toLowerCase();
            final filtered = allData.where((p) {
              final matchesSearch = query.isEmpty ||
                  p.namaBarang.toLowerCase().contains(query) ||
                  p.namaPeminjam.toLowerCase().contains(query) ||
                  p.nimKontak.toLowerCase().contains(query);
              if (!matchesSearch) return false;

              switch (_filterStatus) {
                case 'Dipinjam':
                  return p.status == 'Dipinjam';
                case 'Terlambat':
                  return p.status == 'Jatuh Tempo' || _checkTerlambat(p);
                case 'Kembali':
                  return p.status == 'Kembali';
                default:
                  return true;
              }
            }).toList();

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                // Summary Cards
                Row(
                  children: [
                    SummaryCard(
                      label: 'Dipinjam',
                      value: '$countDipinjam',
                      icon: Icons.inventory_2_outlined,
                      color: AppTheme.statusWarning,
                    ),
                    const SizedBox(width: 12),
                    SummaryCard(
                      label: 'Tersedia',
                      value: '$countTersedia',
                      icon: Icons.check_circle_outline_rounded,
                      color: AppTheme.statusSuccess,
                    ),
                    const SizedBox(width: 12),
                    SummaryCard(
                      label: 'Jatuh Tempo',
                      value: '$countJatuhTempo',
                      icon: Icons.warning_amber_rounded,
                      color: AppTheme.statusDanger,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Cari barang, peminjam, atau NIM...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppTheme.textSecondary,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 20),

                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Semua', 'Dipinjam', 'Terlambat', 'Kembali']
                        .map(
                          (status) => Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: FilterChipItem(
                              label: status,
                              isSelected: _filterStatus == status,
                              onTap: () =>
                                  setState(() => _filterStatus = status),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daftar Peminjaman',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${filtered.length} data',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (filtered.isEmpty)
                  _EmptyState(isSearch: query.isNotEmpty)
                else
                  ...filtered.map(
                    (p) => LoanCard(
                      peminjaman: p,
                      isTerlambat: _checkTerlambat(p),
                      onTap: () => _openDetail(p),
                    ),
                  ),

                // Ruang untuk FAB.
                const SizedBox(height: 80),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        backgroundColor: AppTheme.primary,
        foregroundColor: AppTheme.textPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Pinjam Baru',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isSearch});
  final bool isSearch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(
            isSearch ? Icons.search_off_rounded : Icons.inventory_2_outlined,
            size: 64,
            color: AppTheme.border,
          ),
          const SizedBox(height: 16),
          Text(
            isSearch ? 'Data tidak ditemukan' : 'Belum ada data peminjaman',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            isSearch
                ? 'Coba kata kunci atau filter lain.'
                : 'Tekan "Pinjam Baru" untuk menambah data.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppTheme.statusDanger,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
