import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logistikku/core/theme/app_theme.dart';
import 'package:logistikku/core/utils/validators.dart';
import 'package:logistikku/main.dart';
import 'package:logistikku/models/peminjaman.dart';
import 'package:logistikku/screens/auth/login_screen.dart';
import 'package:logistikku/screens/auth/register_screen.dart';
import 'package:logistikku/screens/loan_detail_screen.dart';
import 'package:logistikku/screens/loan_form_screen.dart';
import 'package:logistikku/services/auth_service.dart';

void main() {
  // Membuat area layar cukup besar agar elemen di bawah layar dapat ditekan.
  Future<WidgetTester> pumpLogin(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const LoginScreen(),
      ),
    );
    return tester;
  }

  testWidgets('App menampilkan pesan konfigurasi saat Supabase belum siap',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LogistikKUApp());

    expect(find.text('Konfigurasi belum lengkap'), findsOneWidget);
  });

  testWidgets('Validasi login menampilkan pesan error inline', (WidgetTester tester) async {
    await pumpLogin(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Email tidak boleh kosong'), findsOneWidget);
    expect(find.text('Kata sandi tidak boleh kosong'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'bukan-email');
    await tester.enterText(fields.at(1), '123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Format email tidak valid'), findsOneWidget);
    expect(find.text('Kata sandi minimal 6 karakter'), findsOneWidget);
  });

  testWidgets('Tab Daftar di login membuka halaman Register', (WidgetTester tester) async {
    await pumpLogin(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Daftar sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Kata Sandi'), findsOneWidget);
    expect(find.text('Daftar'), findsWidgets);
  });

  testWidgets('Validasi register menolak konfirmasi kata sandi yang berbeda',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const RegisterScreen(),
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'user@kampus.ac.id');
    await tester.enterText(fields.at(1), 'password123');
    await tester.enterText(fields.at(2), 'password456');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pump();

    expect(find.text('Konfirmasi kata sandi tidak cocok'), findsOneWidget);
  });

  test('friendlyAuthError memetakan error Supabase ke pesan Indonesia', () {
    final notFound = friendlyAuthError(
      const AuthException(
        'Invalid login credentials',
        statusCode: '400',
        code: 'invalid_credentials',
      ),
    );
    expect(notFound, 'Email atau kata sandi salah.');

    final already = friendlyAuthError(
      const AuthException(
        'User already registered',
        statusCode: '400',
        code: 'user_already_exists',
      ),
    );
    expect(already, 'Email sudah terdaftar. Silakan masuk menggunakan akun tersebut.');
  });

  test('Validasi tanggal kembali & status peminjaman', () {
    expect(
      Validators.tanggalKembali(DateTime(2026, 12, 12), DateTime(2026, 12, 15)),
      isNull,
    );
    expect(
      Validators.tanggalKembali(DateTime(2026, 12, 12), DateTime(2026, 12, 12)),
      isNull,
    );
    expect(
      Validators.tanggalKembali(DateTime(2026, 12, 15), DateTime(2026, 12, 12)),
      'Tanggal kembali tidak boleh lebih awal dari tanggal pinjam',
    );
    expect(Validators.status('Dipinjam'), isNull);
    expect(Validators.status('Jatuh Tempo'), isNull);
    expect(Validators.status('Hilang'), 'Status tidak valid');
  });

  testWidgets('Form peminjaman menampilkan validasi inline field wajib',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const LoanFormScreen(),
      ),
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan Peminjaman'));
    await tester.pump();

    expect(find.text('Nama barang tidak boleh kosong'), findsOneWidget);
    expect(find.text('Nama peminjam tidak boleh kosong'), findsOneWidget);
    expect(find.text('NIM / Kontak tidak boleh kosong'), findsOneWidget);
  });

  testWidgets('Detail peminjaman menampilkan kolom dan tombol aksi',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sample = Peminjaman(
      id: '12345678-1234-1234-1234-123456789012',
      userId: 'user-id',
      namaBarang: 'Proyektor Epson EB-X500',
      namaPeminjam: 'Nadia Kusuma',
      nimKontak: '2201948102 / 0813-4421-9088',
      tanggalPinjam: DateTime(2026, 12, 12),
      tanggalKembali: DateTime(2026, 12, 15),
      status: 'Dipinjam',
      catatan: 'Unit lengkap dengan remote.',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: LoanDetailScreen(peminjaman: sample),
      ),
    );

    expect(find.text('Detail Peminjaman'), findsOneWidget);
    expect(find.text('Proyektor Epson EB-X500'), findsOneWidget);
    expect(find.text('Nadia Kusuma'), findsOneWidget);
    expect(find.text('2201948102 / 0813-4421-9088'), findsOneWidget);
    expect(find.text('Unit lengkap dengan remote.'), findsOneWidget);
    expect(find.text('Tandai Kembali'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Hapus Peminjaman'), findsOneWidget);
  });
}
