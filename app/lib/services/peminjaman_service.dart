import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/peminjaman.dart';
import 'supabase_client.dart';

class PeminjamanService {
  SupabaseClient get _client => SupabaseConfig.client;
  final String _table = 'peminjaman';

  // Real-time stream untuk Dashboard.
  Stream<List<Peminjaman>> get streamPeminjaman {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data.map(Peminjaman.fromJson).toList());
  }

  /// Ambil semua data peminjaman milik user (Read, dibatasi RLS).
  Future<List<Peminjaman>> getAllPeminjaman() async {
    final response = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Peminjaman.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Tambah peminjaman baru (Create).
  Future<Peminjaman> createPeminjaman(Peminjaman data) async {
    final response = await _client
        .from(_table)
        .insert(data.toJson())
        .select()
        .single();
    return Peminjaman.fromJson(response);
  }

  /// Update data peminjaman (Update).
  Future<Peminjaman> updatePeminjaman(Peminjaman data) async {
    if (data.id == null) {
      throw StateError('ID peminjaman tidak boleh kosong saat update.');
    }
    final payload = data.toJson()
      ..remove('id')
      ..['updated_at'] = DateTime.now().toUtc().toIso8601String();

    final response = await _client
        .from(_table)
        .update(payload)
        .eq('id', data.id!)
        .select()
        .single();
    return Peminjaman.fromJson(response);
  }

  /// Tandai peminjaman sebagai Kembali.
  Future<Peminjaman> tandaiKembali(String id) async {
    final response = await _client
        .from(_table)
        .update({
          'status': 'Kembali',
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id)
        .select()
        .single();
    return Peminjaman.fromJson(response);
  }

  /// Hapus peminjaman (Delete).
  Future<void> deletePeminjaman(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }
}
