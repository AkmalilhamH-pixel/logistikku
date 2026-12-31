// Widget test untuk root aplikasi LogistikKU.
// Memastikan tema dark purple terpasang dan elemen utama tampil.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:logistikku/core/theme/app_theme.dart';
import 'package:logistikku/main.dart';

void main() {
  testWidgets('LogistikKUApp menampilkan halaman awal dengan tema gelap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LogistikKUApp());

    // Judul aplikasi tampil
    expect(find.text('LogistikKU'), findsWidgets);

    // Tombol utama "Masuk" tersedia
    expect(find.widgetWithText(ElevatedButton, 'Masuk'), findsOneWidget);

    // Scaffold memakai warna background dark purple
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, isNull);
    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme.scaffoldBackgroundColor, AppTheme.background);
    expect(theme.colorScheme.primary, AppTheme.primary);
  });
}
