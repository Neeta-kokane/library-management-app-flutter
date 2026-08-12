import 'package:library_app/features/books/domain/entities/book_entity.dart';

class BookModel extends BookEntity {
  const BookModel({
    required super.id,
    required super.title,
    required super.author,
    required super.isbn,
    required super.totalCopies,
    required super.availableCopies,
  });

  /// Maps a single row from GET /books or GET /books/search.
  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] as int,
      title: json['title'] as String,
      author: json['author'] as String,
      isbn: json['isbn'] as String,
      totalCopies: json['total_copies'] as int,
      availableCopies: json['available_copies'] as int,
    );
  }
}
