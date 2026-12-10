import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/lost_item.dart';

/// Persistent local JSON storage service saving reports into `lost_items.json`.
/// Safely falls back to in-memory storage when running on Flutter Web (`kIsWeb`).
class LocalStorageService {
  static const String fileName = 'lost_items.json';

  final Future<Directory> Function()? directoryProvider;
  List<LostItem> _webMemoryCache = [];

  LocalStorageService({this.directoryProvider});

  Future<File> _getLocalFile() async {
    final directory = directoryProvider != null
        ? await directoryProvider!()
        : await getApplicationDocumentsDirectory();
    return File('${directory.path}${Platform.pathSeparator}$fileName');
  }

  /// Loads saved reports from `lost_items.json` (or memory cache on Web).
  Future<List<LostItem>> loadItems() async {
    if (kIsWeb && directoryProvider == null) {
      return List<LostItem>.from(_webMemoryCache);
    }

    try {
      final file = await _getLocalFile();
      if (!await file.exists()) {
        return [];
      }
      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        return [];
      }
      final List<dynamic> decoded = jsonDecode(content) as List<dynamic>;
      return decoded
          .map((item) => LostItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return List<LostItem>.from(_webMemoryCache);
    }
  }

  /// Persists the entire list of [LostItem] reports to `lost_items.json`.
  Future<void> saveItems(List<LostItem> items) async {
    _webMemoryCache = List<LostItem>.from(items);
    if (kIsWeb && directoryProvider == null) {
      return;
    }

    try {
      final file = await _getLocalFile();
      final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
      await file.writeAsString(encoded, flush: true);
    } catch (_) {
      // Keep in-memory cache if filesystem is unavailable.
    }
  }
}
