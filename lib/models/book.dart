class Book {
  final int id;
  final String title;
  final String author;
  final bool isRead;
  final double latitude;
  final double longitude;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.isRead,
    required this.latitude,
    required this.longitude,
  });

  Book copyWith({
    int? id,
    String? title,
    String? author,
    bool? isRead,
    double? latitude,
    double? longitude,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      isRead: isRead ?? this.isRead,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    final int userId = (json['userId'] as num?)?.toInt() ?? 1;
    return Book(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?)?.trim().isNotEmpty == true
          ? json['title'] as String
          : 'Tanpa Judul',
      author: (json['author'] as String?)?.trim().isNotEmpty == true
          ? json['author'] as String
          : 'Penulis Demo $userId',
      isRead: json['isRead'] is bool ? json['isRead'] as bool : false,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isRead': isRead,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

int countReadBooks(List<Book> books) {
  return books.where((book) => book.isRead).length;
}