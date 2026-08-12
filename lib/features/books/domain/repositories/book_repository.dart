import 'package:library_app/core/error/failures.dart';
import 'package:library_app/features/books/domain/entities/book_entity.dart';
import 'package:library_app/features/books/domain/entities/issue_result_entity.dart';

abstract class BookRepository {
  /// Empty/null query returns the full catalog.
  Future<Result<List<BookEntity>>> searchBooks(String query);

  /// The backend is the single source of truth for availability — this
  /// call always hits the server rather than trusting a cached list, so
  /// two students racing for the last copy can't both "win" on stale data.
  Future<Result<IssueResultEntity>> issueBook(int bookId);

  Future<Result<void>> returnBook(int bookId);
}
