import 'package:library_app/core/error/failure_mapper.dart';
import 'package:library_app/core/error/failures.dart';
import 'package:library_app/features/books/data/datasources/book_remote_data_source.dart';
import 'package:library_app/features/books/domain/entities/book_entity.dart';
import 'package:library_app/features/books/domain/entities/issue_result_entity.dart';
import 'package:library_app/features/books/domain/repositories/book_repository.dart';

class BookRepositoryImpl implements BookRepository {
  final BookRemoteDataSource _remoteDataSource;
  const BookRepositoryImpl(this._remoteDataSource);

  @override
  Future<Result<List<BookEntity>>> searchBooks(String query) async {
    try {
      final books = await _remoteDataSource.searchBooks(query);
      return Success(books);
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<IssueResultEntity>> issueBook(int bookId) async {
    try {
      final result = await _remoteDataSource.issueBook(bookId);
      return Success(result);
    } catch (e) {
      // A 409 here surfaces as Failure(message: "Not Available" or
      // "You already have this book issued", type: FailureType.conflict) —
      // exactly the backend's business rule, unchanged, ready for the UI.
      return ResultFailure(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> returnBook(int bookId) async {
    try {
      await _remoteDataSource.returnBook(bookId);
      return const Success(null);
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
