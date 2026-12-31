class Peminjaman {
  final String? id;
  final String userId;
  final String namaBarang;
  final String namaPeminjam;
  final String nimKontak;
  final DateTime tanggalPinjam;
  final DateTime tanggalKembali;
  final String status; // 'Tersedia', 'Dipinjam', 'Jatuh Tempo', 'Kembali'
  final String? catatan;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Peminjaman({
    this.id,
    required this.userId,
    required this.namaBarang,
    required this.namaPeminjam,
    required this.nimKontak,
    required this.tanggalPinjam,
    required this.tanggalKembali,
    this.status = 'Dipinjam',
    this.catatan,
    this.createdAt,
    this.updatedAt,
  });

  factory Peminjaman.fromJson(Map<String, dynamic> json) {
    return Peminjaman(
      id: json['id'],
      userId: json['user_id'],
      namaBarang: json['nama_barang'],
      namaPeminjam: json['nama_peminjam'],
      nimKontak: json['nim_kontak'],
      tanggalPinjam: DateTime.parse(json['tanggal_pinjam']),
      tanggalKembali: DateTime.parse(json['tanggal_kembali']),
      status: json['status'],
      catatan: json['catatan'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = {
      'user_id': userId,
      'nama_barang': namaBarang,
      'nama_peminjam': namaPeminjam,
      'nim_kontak': nimKontak,
      'tanggal_pinjam': tanggalPinjam.toIso8601String().split('T')[0], // date format
      'tanggal_kembali': tanggalKembali.toIso8601String().split('T')[0],
      'status': status,
      'catatan': catatan,
    };
    if (id != null) map['id'] = id!;
    return map;
  }

  Peminjaman copyWith({
    String? id,
    String? userId,
    String? namaBarang,
    String? namaPeminjam,
    String? nimKontak,
    DateTime? tanggalPinjam,
    DateTime? tanggalKembali,
    String? status,
    String? catatan,
  }) {
    return Peminjaman(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      namaBarang: namaBarang ?? this.namaBarang,
      namaPeminjam: namaPeminjam ?? this.namaPeminjam,
      nimKontak: nimKontak ?? this.nimKontak,
      tanggalPinjam: tanggalPinjam ?? this.tanggalPinjam,
      tanggalKembali: tanggalKembali ?? this.tanggalKembali,
      status: status ?? this.status,
      catatan: catatan ?? this.catatan,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
