import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/book.dart';

class BookService {
  static const String getUrl =
      'https://jsonplaceholder.typicode.com/posts?_limit=5';
  static const String postUrl = 'https://jsonplaceholder.typicode.com/posts';
  static const String deleteBaseUrl =
      'https://jsonplaceholder.typicode.com/posts';

  Future<File> _getLocalFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/books.json');
  }

  Future<List<Book>> loadLocalBooks() async {
    try {
      final file = await _getLocalFile();
      if (!await file.exists()) return [];
      final content = await file.readAsString();
      if (content.trim().isEmpty) return [];
      final List<dynamic> decoded = jsonDecode(content) as List<dynamic>;
      return decoded
          .map((item) => Book.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveLocalBooks(List<Book> books) async {
    final file = await _getLocalFile();
    await file.writeAsString(jsonEncode(books.map((b) => b.toJson()).toList()));
  }

  Future<List<Book>> fetchInitialBooksFromApi() async {
    final response = await http.get(Uri.parse(getUrl));
    if (response.statusCode != 200) {
      throw Exception(
          'Gagal mengambil data awal dari API (${response.statusCode})');
    }
    final List<dynamic> list = jsonDecode(response.body) as List<dynamic>;
    return list.map((raw) {
      final map = Map<String, dynamic>.from(raw as Map);
      final int userId = (map['userId'] as num?)?.toInt() ?? 1;
      return Book(
        id: (map['id'] as num?)?.toInt() ?? 0,
        title: (map['title'] as String?) ?? 'Judul Buku',
        author: 'Penulis Demo $userId',
        isRead: false,
        latitude: 0.0,
        longitude: 0.0,
      );
    }).toList();
  }

  Future<Book> createBook({
    required String title,
    required String author,
    required double latitude,
    required double longitude,
    required String nim,
  }) async {
    final String titleWithNim = title.contains(nim) ? title : '$title - $nim';

    final payload = {
      'title': titleWithNim,
      'author': author,
      'latitude': latitude,
      'longitude': longitude,
      'userId': 1,
    };

    final response = await http.post(
      Uri.parse(postUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(payload),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Gagal menambah buku ke API (${response.statusCode})');
    }

    final Map<String, dynamic> data =
    jsonDecode(response.body) as Map<String, dynamic>;
    final int newId =
        (data['id'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch;

    return Book(
      id: newId,
      title: titleWithNim,
      author: author,
      isRead: false,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<void> deleteBook(int id) async {
    final response = await http.delete(Uri.parse('$deleteBaseUrl/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Gagal menghapus buku di API (${response.statusCode})');
    }
  }
}