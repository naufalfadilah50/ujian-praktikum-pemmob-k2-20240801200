import 'package:flutter_test/flutter_test.dart';
import 'package:ujian_praktikum_pemmob_20240801200/main.dart';

void main() {
  testWidgets('Halaman Splash menampilkan NIM dan tombol masuk',
          (WidgetTester tester) async {
        await tester.pumpWidget(const BookCatalogApp());
        await tester.pumpAndSettle();

        expect(find.textContaining('20240801200'), findsOneWidget);
        expect(find.text('Masuk ke Aplikasi'), findsOneWidget);
      });
}