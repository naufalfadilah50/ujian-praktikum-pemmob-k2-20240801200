import 'package:flutter/foundation.dart';
import '../models/lost_item.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';

/// Pure business logic helpers for filtering and counting Lost vs Found items.
class LostItemFilterHelper {
  /// Returns items whose status is Lost (`isFound == false`).
  static List<LostItem> filterLost(List<LostItem> items) {
    return items.where((item) => !item.isFound).toList();
  }

  /// Returns items whose status is Found (`isFound == true`).
  static List<LostItem> filterFound(List<LostItem> items) {
    return items.where((item) => item.isFound).toList();
  }

  /// Counts items with Lost status (`isFound == false`).
  static int countLost(List<LostItem> items) => filterLost(items).length;

  /// Counts items with Found status (`isFound == true`).
  static int countFound(List<LostItem> items) => filterFound(items).length;

  /// Toggles an item's status (`Lost` <-> `Found`).
  static LostItem toggleFoundStatus(LostItem item) {
    return item.copyWith(isFound: !item.isFound);
  }
}

/// Manages [LostItem] state and syncs between `lost_items.json` & REST API.
class LostItemController extends ChangeNotifier {
  final ApiService _apiService;
  final LocalStorageService _storageService;

  List<LostItem> _items = [];
  bool _isLoading = false;
  bool _isInitialized = false;

  LostItemController({
    ApiService? apiService,
    LocalStorageService? storageService,
    List<LostItem>? initialItems,
  })  : _apiService = apiService ?? ApiService(),
        _storageService = storageService ?? LocalStorageService() {
    if (initialItems != null) {
      _items = List<LostItem>.from(initialItems);
      _isInitialized = true;
    }
  }

  List<LostItem> get items => List.unmodifiable(_items);
  List<LostItem> get lostItems => LostItemFilterHelper.filterLost(_items);
  List<LostItem> get foundItems => LostItemFilterHelper.filterFound(_items);
  bool get isLoading => _isLoading;
  int get totalCount => _items.length;
  int get lostCount => LostItemFilterHelper.countLost(_items);
  int get foundCount => LostItemFilterHelper.countFound(_items);

  /// Sync flow: load `lost_items.json` first; if empty, fetch 5 initial items from API GET and save.
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    _isLoading = true;
    notifyListeners();

    try {
      final localItems = await _storageService.loadItems();
      if (localItems.isNotEmpty) {
        _items = localItems;
        _isInitialized = true;
        return true;
      }

      final remoteItems = await _apiService.fetchInitialItems();
      _items = remoteItems;
      await _storageService.saveItems(_items);
      _isInitialized = true;
      return true;
    } catch (_) {
      if (_items.isEmpty) {
        _items = _apiService.fallbackInitialItems();
        await _storageService.saveItems(_items);
      }
      _isInitialized = true;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Forces a fresh sync of 5 initial reports from REST API and saves locally.
  Future<bool> syncFromApi() async {
    _isLoading = true;
    notifyListeners();

    try {
      final remoteItems = await _apiService.fetchInitialItems();
      _items = remoteItems;
      await _storageService.saveItems(_items);
      return true;
    } catch (_) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Submits a new item report via HTTP POST and persists locally.
  Future<bool> addItem({
    required String itemName,
    required String description,
    required double latitude,
    required double longitude,
  }) async {
    _isLoading = true;
    notifyListeners();

    final nextId = _items.isEmpty
        ? 1
        : _items.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;

    final newItem = LostItem(
      id: nextId,
      itemName: itemName.trim(),
      description: description.trim(),
      isFound: false,
      latitude: latitude,
      longitude: longitude,
    );

    bool apiSucceeded = false;
    LostItem itemToSave = newItem;

    try {
      try {
        final created = await _apiService.createItem(newItem);
        // Avoid duplicate IDs since JSONPlaceholder always returns id = 501.
        final hasDuplicateId = _items.any((item) => item.id == created.id);
        itemToSave = hasDuplicateId ? newItem : created;
        apiSucceeded = true;
      } catch (_) {
        apiSucceeded = false;
      }

      _items.insert(0, itemToSave);
      await _storageService.saveItems(_items);
      return apiSucceeded;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Toggles Lost/Found status (`isFound`) of item matching [id] and persists.
  Future<LostItem?> toggleItemStatus(int id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return null;

    final updated = LostItemFilterHelper.toggleFoundStatus(_items[index]);
    _items[index] = updated;
    notifyListeners();
    await _storageService.saveItems(_items);
    return updated;
  }

  /// Deletes the report matching [id] via HTTP DELETE and persists locally.
  Future<bool> deleteItem(int id) async {
    _isLoading = true;
    notifyListeners();

    bool apiSucceeded = false;
    try {
      try {
        apiSucceeded = await _apiService.deleteItem(id);
      } catch (_) {
        apiSucceeded = false;
      }

      _items.removeWhere((item) => item.id == id);
      await _storageService.saveItems(_items);
      return apiSucceeded;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  LostItem? findById(int id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }
}
