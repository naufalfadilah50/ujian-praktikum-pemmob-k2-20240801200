import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/lost_item.dart';

/// REST API client for Campus Lost & Found (JSONPlaceholder `/comments`).
class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/comments';

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Realistic campus Lost & Found items mapped to the 5 initial `/comments` records.
  static const List<Map<String, dynamic>> _campusSampleCatalog = [
    {
      'itemName': 'Flashdisk Kingston 32GB',
      'description':
          'Tertinggal di ruang Lab Komputer 3, warna hitam dengan gantungan biru.',
      'latitude': -6.1754,
      'longitude': 106.8272,
    },
    {
      'itemName': 'KTM Mahasiswa Fakultas Ilmu Komputer',
      'description':
          'Jatuh di sekitar area Kantin Kampus lantai 1 dekat meja kasir.',
      'latitude': -6.1756,
      'longitude': 106.8275,
    },
    {
      'itemName': 'Tumbler Stainless Hitam 500ml',
      'description':
          'Tertinggal di meja baca Perpustakaan lantai 2 bagian sudut jendela.',
      'latitude': -6.1751,
      'longitude': 106.8269,
    },
    {
      'itemName': 'Kunci Motor Honda Beat',
      'description':
          'Ditemukan dekat gerbang parkir motor Gedung B dengan gantungan kulit coklat.',
      'latitude': -6.1759,
      'longitude': 106.8278,
    },
    {
      'itemName': 'Charger Laptop USB-C 65W',
      'description':
          'Tertinggal di stopkontak ruang kelas 304 Gedung A setelah jam kuliah.',
      'latitude': -6.1752,
      'longitude': 106.8270,
    },
  ];

  /// GET: Fetch 5 initial lost item reports from `/comments?_limit=5`.
  Future<List<LostItem>> fetchInitialItems() async {
    final uri = Uri.parse('$baseUrl?_limit=5');
    final response = await _client.get(uri).timeout(const Duration(seconds: 12));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      final List<LostItem> parsed = [];
      for (int i = 0; i < data.length; i++) {
        final rawItem = LostItem.fromJson(data[i] as Map<String, dynamic>);
        if (i < _campusSampleCatalog.length) {
          final sample = _campusSampleCatalog[i];
          parsed.add(
            rawItem.copyWith(
              itemName: sample['itemName'] as String,
              description: sample['description'] as String,
              latitude: sample['latitude'] as double,
              longitude: sample['longitude'] as double,
            ),
          );
        } else {
          parsed.add(rawItem);
        }
      }
      return parsed;
    } else {
      throw Exception('Failed to load reports (HTTP ${response.statusCode})');
    }
  }

  /// Fallback realistic campus items if device is completely offline on first launch.
  List<LostItem> fallbackInitialItems() {
    return List<LostItem>.generate(_campusSampleCatalog.length, (index) {
      final sample = _campusSampleCatalog[index];
      return LostItem(
        id: index + 1,
        itemName: sample['itemName'] as String,
        description: sample['description'] as String,
        isFound: false,
        latitude: sample['latitude'] as double,
        longitude: sample['longitude'] as double,
      );
    });
  }

  /// POST: Submit a new lost/found item report.
  Future<LostItem> createItem(LostItem item) async {
    final uri = Uri.parse(baseUrl);
    final response = await _client
        .post(
          uri,
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(item.toPostJson()),
        )
        .timeout(const Duration(seconds: 12));

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;
      final returnedId = (data['id'] as num?)?.toInt();
      return item.copyWith(id: returnedId ?? item.id);
    } else {
      throw Exception('Failed to submit report (HTTP ${response.statusCode})');
    }
  }

  /// DELETE: Delete a lost item report by ID.
  Future<bool> deleteItem(int id) async {
    final uri = Uri.parse('$baseUrl/$id');
    final response =
        await _client.delete(uri).timeout(const Duration(seconds: 12));

    return response.statusCode == 200 || response.statusCode == 204;
  }
}
