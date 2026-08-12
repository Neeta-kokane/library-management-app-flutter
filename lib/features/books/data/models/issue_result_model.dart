import 'package:library_app/features/books/domain/entities/issue_result_entity.dart';

class IssueResultModel extends IssueResultEntity {
  const IssueResultModel({
    required super.issuedBookId,
    required super.bookTitle,
    required super.dueDate,
  });

  /// Maps the `data` field of POST /books/issue:
  /// { "issuedBookId", "book": { "title", ... }, "issueDate", "dueDate" }
  factory IssueResultModel.fromJson(Map<String, dynamic> json) {
    return IssueResultModel(
      issuedBookId: json['issuedBookId'] as int,
      bookTitle: (json['book'] as Map<String, dynamic>)['title'] as String,
      dueDate: DateTime.parse(json['dueDate'] as String),
    );
  }
}
