/// Model class representing a Campus Lost & Found item report (Paket 3 Set B).
class LostItem {
  final int id;
  final String itemName;
  final String description;
  final bool isFound;
  final double latitude;
  final double longitude;

  const LostItem({
    required this.id,
    required this.itemName,
    required this.description,
    this.isFound = false,
    this.latitude = 0.0,
    this.longitude = 0.0,
  });

  /// Creates a [LostItem] from REST API (/comments) or local JSON storage (`lost_items.json`).
  factory LostItem.fromJson(Map<String, dynamic> json) {
    return LostItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      itemName: (json['itemName'] ?? json['name'] ?? '').toString(),
      description: (json['description'] ?? json['body'] ?? '').toString(),
      isFound: json['isFound'] is bool ? json['isFound'] as bool : false,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Serializes [LostItem] to JSON for local storage persistence (`lost_items.json`).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': itemName,
      'itemName': itemName,
      'body': description,
      'description': description,
      'isFound': isFound,
      'latitude': latitude,
      'longitude': longitude,
      'postId': 1,
    };
  }

  /// Serializes [LostItem] to the HTTP POST payload structure for `/comments`.
  Map<String, dynamic> toPostJson() {
    return {
      'name': itemName,
      'body': description,
      'isFound': isFound,
      'latitude': latitude,
      'longitude': longitude,
      'postId': 1,
    };
  }

  LostItem copyWith({
    int? id,
    String? itemName,
    String? description,
    bool? isFound,
    double? latitude,
    double? longitude,
  }) {
    return LostItem(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      description: description ?? this.description,
      isFound: isFound ?? this.isFound,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LostItem &&
        other.id == id &&
        other.itemName == itemName &&
        other.description == description &&
        other.isFound == isFound &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode => Object.hash(
        id,
        itemName,
        description,
        isFound,
        latitude,
        longitude,
      );
}
