import 'dart:convert';

class Book {
  final String id;
  final String title;
  final String author;
  final String publisher;
  final int year;
  final String synopsis;
  final String coverUrl;
  final int availableCopies;
  final List<String> categories;
  final List<String> keywords;
  final String isbn;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.publisher,
    required this.year,
    required this.synopsis,
    required this.coverUrl,
    required this.availableCopies,
    required this.categories,
    required this.keywords,
    required this.isbn,
  });

  // Constructor desde JSON
  factory Book.fromJson(Map<String, dynamic> json) {
    // Manejar categorías y palabras clave que pueden venir como strings JSON o listas
    List<String> parseStringList(dynamic value) {
      if (value is String) {
        try {
          return List<String>.from(jsonDecode(value));
        } catch (e) {
          return [];
        }
      } else if (value is List) {
        return List<String>.from(value);
      }
      return [];
    }

    return Book(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      publisher: json['publisher'] ?? '',
      year: json['year'] ?? 0,
      synopsis: json['synopsis'] ?? '',
      coverUrl: json['cover_url'] ?? '',
      availableCopies: json['available_copies'] ?? 0,
      categories: parseStringList(json['categories']),
      keywords: parseStringList(json['keywords']),
      isbn: json['isbn'] ?? '',
    );
  }

  // Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'publisher': publisher,
      'year': year,
      'synopsis': synopsis,
      'cover_url': coverUrl,
      'available_copies': availableCopies,
      'categories': jsonEncode(categories),
      'keywords': jsonEncode(keywords),
      'isbn': isbn,
    };
  }

  bool get isAvailable => availableCopies > 0;

  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? publisher,
    int? year,
    String? synopsis,
    String? coverUrl,
    int? availableCopies,
    List<String>? categories,
    List<String>? keywords,
    String? isbn,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      publisher: publisher ?? this.publisher,
      year: year ?? this.year,
      synopsis: synopsis ?? this.synopsis,
      coverUrl: coverUrl ?? this.coverUrl,
      availableCopies: availableCopies ?? this.availableCopies,
      categories: categories ?? this.categories,
      keywords: keywords ?? this.keywords,
      isbn: isbn ?? this.isbn,
    );
  }

  @override
  String toString() {
    return 'Book(id: $id, title: $title, author: $author, availableCopies: $availableCopies)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Book && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
