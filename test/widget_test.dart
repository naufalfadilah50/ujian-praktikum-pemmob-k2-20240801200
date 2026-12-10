import 'package:campus_lost_and_found/controllers/lost_item_controller.dart';
import 'package:campus_lost_and_found/main.dart';
import 'package:campus_lost_and_found/models/lost_item.dart';
import 'package:campus_lost_and_found/services/local_storage_service.dart';
import 'package:campus_lost_and_found/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryStorageService extends LocalStorageService {
  List<LostItem> _stored = [];

  @override
  Future<List<LostItem>> loadItems() async => List<LostItem>.from(_stored);

  @override
  Future<void> saveItems(List<LostItem> items) async {
    _stored = List<LostItem>.from(items);
  }
}

void main() {
  LostItemController createTestController() {
    return LostItemController(
      storageService: _InMemoryStorageService(),
      initialItems: const [
        LostItem(
          id: 1,
          itemName: 'Flashdisk Kingston 32GB',
          description: 'Tertinggal di ruang Lab Komputer 3. NIM 20240801200',
          isFound: false,
          latitude: -6.1754,
          longitude: 106.8272,
        ),
        LostItem(
          id: 2,
          itemName: 'Tumbler Hitam',
          description: 'Ditemukan di Perpustakaan Lt 2. NIM 20240801200',
          isFound: true,
          latitude: -6.1754,
          longitude: 106.8272,
        ),
      ],
    );
  }

  group('3. Widget Test Antarmuka (AppBar #200 & Interaksi Ubah Status Barang)', () {
    testWidgets(
      'Main page displays AppBar with (#200), ListView with Card, BottomNavigationBar, and toggles item status',
      (WidgetTester tester) async {
        final controller = createTestController();

        await tester.pumpWidget(
          CampusLostAndFoundApp(
            controller: controller,
            initialRoute: '/main',
          ),
        );
        await tester.pumpAndSettle();

        // AppBar title contains (#200) and defaults to English (NIM Genap)
        expect(find.text('Campus Lost & Found (#200)'), findsOneWidget);

        // Required NIM Genap layout components
        expect(find.byKey(const Key('lost_item_list_view')), findsOneWidget);
        expect(find.byType(Card), findsWidgets);
        expect(find.byType(BottomNavigationBar), findsOneWidget);
        expect(find.byKey(const Key('report_item_button')), findsOneWidget);

        // Initial status counts: 1 Lost, 1 Found
        expect(controller.lostCount, 1);
        expect(controller.foundCount, 1);
        expect(find.text('Lost (1)'), findsOneWidget);
        expect(find.text('Found (1)'), findsOneWidget);

        // Tap status toggle button on item 1 (Lost -> Found)
        await tester.tap(find.byKey(const Key('toggle_status_button_1')));
        await tester.pumpAndSettle();

        expect(controller.findById(1)?.isFound, isTrue);
        expect(controller.lostCount, 0);
        expect(controller.foundCount, 2);
        expect(find.text('Lost (0)'), findsOneWidget);
        expect(find.text('Found (2)'), findsOneWidget);
      },
    );

    testWidgets(
      'Splash screen shows NIM 20240801200 and navigates to Main screen',
      (WidgetTester tester) async {
        final controller = createTestController();

        await tester.pumpWidget(
          CampusLostAndFoundApp(
            controller: controller,
            initialRoute: '/',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppConstants.studentNim), findsOneWidget);
        expect(find.text(AppConstants.studentName), findsOneWidget);

        await tester.ensureVisible(find.byKey(const Key('enter_system_button')));
        await tester.tap(find.byKey(const Key('enter_system_button')));
        await tester.pumpAndSettle();

        expect(find.text('Campus Lost & Found (#200)'), findsOneWidget);
      },
    );

    testWidgets(
      'Language switcher switches UI from English (default) to Indonesian',
      (WidgetTester tester) async {
        final controller = createTestController();

        await tester.pumpWidget(
          CampusLostAndFoundApp(
            controller: controller,
            initialRoute: '/main',
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.bar_chart_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Summary & Settings (#200)'), findsOneWidget);

        await tester.tap(find.byKey(const Key('lang_id_chip')));
        await tester.pumpAndSettle();

        expect(find.text('Rekapitulasi & Pengaturan (#200)'), findsOneWidget);
      },
    );
  });
}
