import 'package:library_app/features/tracking/domain/entities/issued_book_entity.dart';

class IssuedBookModel extends IssuedBookEntity {
  const IssuedBookModel({
    required super.issuedBookId,
    required super.bookId,
    required super.title,
    required super.author,
    required super.issueDate,
    required super.dueDate,
  });

  /// Maps a single row from GET /user/borrowed-books:
  /// { "issued_book_id", "issue_date", "due_date", "book_id", "title", "author", "isbn" }
  factory IssuedBookModel.fromJson(Map<String, dynamic> json) {
    return IssuedBookModel(
      issuedBookId: json['issued_book_id'] as int,
      bookId: json['book_id'] as int,
      title: json['title'] as String,
      author: json['author'] as String,
      issueDate: DateTime.parse(json['issue_date'] as String),
      dueDate: DateTime.parse(json['due_date'] as String),
    );
  }
}
