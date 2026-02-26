class Book {
  final int? id;
  final String title;
  final String author;
  final String isbn;
  final String category;
  final int isAvailable; // 1 = ว่าง, 0 = ถูกยืม
  final String createdAt;

  Book({
    this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.category,
    this.isAvailable = 1,
    String? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isbn': isbn,
      'category': category,
      'is_available': isAvailable,
      'created_at': createdAt,
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as int?,
      title: map['title'] as String,
      author: map['author'] as String,
      isbn: map['isbn'] as String,
      category: map['category'] as String,
      isAvailable: map['is_available'] as int? ?? 1,
      createdAt: map['created_at'] as String?,
    );
  }
}
