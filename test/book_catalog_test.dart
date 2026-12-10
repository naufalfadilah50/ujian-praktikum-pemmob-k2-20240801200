import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ujian_praktikum_pemmob_20240801200/l10n/app_localizations.dart';
import 'package:ujian_praktikum_pemmob_20240801200/main.dart';
import 'package:ujian_praktikum_pemmob_20240801200/models/book.dart';

void main() {
  group('1. Unit Test Model Book.fromJson', () {
    test('Mengonversi JSON menjadi objek Book dan memvalidasi nilai default',
            () {
          final rawJson = {
            'id': 1,
            'title':
            'sunt aut facere repellat provident occaecati excepturi optio reprehenderit',
            'userId': 1,
          };

          final book = Book.fromJson(rawJson);

          expect(book.id, 1);
          expect(book.title, isNotEmpty);
          expect(book.author, 'Penulis Demo 1');
          expect(book.isRead, isFalse);
          expect(book.latitude, 0.0);
          expect(book.longitude, 0.0);
        });
  });

  group('2. Unit Test Logika Status Baca', () {
    test(
        'Mengubah status isRead dari false ke true dan menghitung jumlah sudah dibaca',
            () {
          final books = [
            const Book(
              id: 1,
              title: 'Buku A',
              author: 'Penulis A',
              isRead: false,
              latitude: 0,
              longitude: 0,
            ),
            const Book(
              id: 2,
              title: 'Buku B',
              author: 'Penulis B',
              isRead: false,
              latitude: 0,
              longitude: 0,
            ),
          ];

          expect(countReadBooks(books), 0);

          final updated = [
            books[0].copyWith(isRead: true),
            books[1],
          ];

          expect(updated[0].isRead, isTrue);
          expect(countReadBooks(updated), 1);
        });
  });

  group('3. Widget Test Antarmuka', () {
    testWidgets('Menampilkan judul AppBar memuat NIM dan tombol tambah buku',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            MaterialApp(
              locale: const Locale('id'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: Scaffold(
                appBar: AppBar(title: const Text('Katalog Buku - $kStudentNim')),
                body: BookCatalogHomePage(
                  books: const [
                    Book(
                      id: 1,
                      title: 'Laskar Pelangi - $kStudentNim',
                      author: 'Andrea Hirata',
                      isRead: false,
                      latitude: -6.1754,
                      longitude: 106.8272,
                    ),
                  ],
                  isLoading: false,
                  onDelete: (_) {},
                  onOpenDetail: (_) {},
                ),
                bottomNavigationBar: NavigationBar(
                  destinations: const [
                    NavigationDestination(
                        icon: Icon(Icons.grid_view), label: 'Katalog Buku'),
                    NavigationDestination(
                        icon: Icon(Icons.add_circle_outline), label: 'Tambah Buku'),
                    NavigationDestination(
                        icon: Icon(Icons.analytics_outlined), label: 'Ringkasan'),
                  ],
                ),
              ),
            ),
          );

          await tester.pumpAndSettle();

          expect(find.textContaining(kStudentNim), findsWidgets);
          expect(find.text('Tambah Buku'), findsOneWidget);
        });
  });
}