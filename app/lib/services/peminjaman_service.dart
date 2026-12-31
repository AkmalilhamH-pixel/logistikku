import '../models/peminjaman.dart';
import 'supabase_client.dart';

class PeminjamanService {
  final _client = SupabaseConfig.client;
  final String _table = 'peminjaman';

  // Real-time stream (optional but good for dashboard)
  Stream<List<Peminjaman>> get streamPeminjaman {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => Peminjaman.fromJson(json)).toList());
  }

  // Ambil semua data peminjaman milik user (Read)
  Future<List<Peminjaman>> getAllPeminjaman() async {
    final response = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: false);
    
    return (response as List).map((json) => Peminjaman.fromJson(json)).toList();
  }

  // Tambah peminjaman baru (Create)
  Future<void> createPeminjaman(Peminjaman data) async {
    await _client.from(_table).insert(data.toJson());
  }

  // Update data peminjaman (Update)
  Future<void> updatePeminjaman(Peminjaman data) async {
    if (data.id == null) return;
    await _client
        .from(_table)
        .update(data.toJson())
        .eq('id', data.id!);
  }

  // Tandai sebagai kembali (Specific Update)
  Future<void> tandaiKembali(String id) async {
    await _client
        .from(_table)
        .update({'status': 'Kembali'})
        .eq('id', id);
  }

  // Hapus peminjaman (Delete)
  Future<void> deletePeminjaman(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }
}
