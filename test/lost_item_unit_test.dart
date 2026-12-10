import 'package:campus_lost_and_found/controllers/lost_item_controller.dart';
import 'package:campus_lost_and_found/models/lost_item.dart';
import 'package:campus_lost_and_found/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('1. Unit Test Model (LostItem.fromJson & toJson)', () {
    test('converts /comments JSON (name & body) into LostItem with default properties', () {
      final apiJson = <String, dynamic>{
        'postId': 1,
        'id': 1,
        'name': 'id labore ex et quam laborum',
        'email': 'Eliseo@gardner.biz',
        'body': 'laudantium enim quasi est quidem magnam voluptate',
      };

      final item = LostItem.fromJson(apiJson);

      expect(item.id, 1);
      expect(item.itemName, 'id labore ex et quam laborum');
      expect(item.description, 'laudantium enim quasi est quidem magnam voluptate');
      expect(item.isFound, isFalse);
      expect(item.latitude, 0.0);
      expect(item.longitude, 0.0);
    });

    test('parses local JSON and serializes POST payload with NIM in description (body)', () {
      const original = LostItem(
        id: 10,
        itemName: 'Flashdisk Kingston 32GB',
        description: 'Tertinggal di ruang Lab Komputer 3. NIM 20240801200',
        isFound: false,
        latitude: -6.1754,
        longitude: 106.8272,
      );

      final restored = LostItem.fromJson(original.toJson());
      final postJson = original.toPostJson();

      expect(restored, original);
      expect(postJson['name'], 'Flashdisk Kingston 32GB');
      expect(postJson['body'], contains(AppConstants.studentNim));
      expect(postJson['isFound'], isFalse);
      expect(postJson['latitude'], -6.1754);
      expect(postJson['longitude'], 106.8272);
      expect(postJson['postId'], 1);
    });
  });

  group('2. Unit Test Filter Status Barang (Lost vs Found)', () {
    test('separates and counts Lost (isFound == false) vs Found (isFound == true) items', () {
      final items = <LostItem>[
        const LostItem(
          id: 1,
          itemName: 'KTM Mahasiswa',
          description: 'Hilang di kantin kampus. NIM 20240801200',
          isFound: false,
        ),
        const LostItem(
          id: 2,
          itemName: 'Tumbler Corkcicle Hitam',
          description: 'Tertinggal di ruang kelas 302. NIM 20240801200',
          isFound: false,
        ),
        const LostItem(
          id: 3,
          itemName: 'Kunci Motor Honda',
          description: 'Ditemukan di parkiran gedung B. NIM 20240801200',
          isFound: true,
        ),
      ];

      final lostList = LostItemFilterHelper.filterLost(items);
      final foundList = LostItemFilterHelper.filterFound(items);

      expect(lostList.length, 2);
      expect(foundList.length, 1);
      expect(LostItemFilterHelper.countLost(items), 2);
      expect(LostItemFilterHelper.countFound(items), 1);
      expect(lostList.every((e) => !e.isFound), isTrue);
      expect(foundList.every((e) => e.isFound), isTrue);

      // Update item 1 status from Lost (false) to Found (true)
      items[0] = LostItemFilterHelper.toggleFoundStatus(items[0]);

      expect(items[0].isFound, isTrue);
      expect(LostItemFilterHelper.countLost(items), 1);
      expect(LostItemFilterHelper.countFound(items), 2);
    });
  });
}
