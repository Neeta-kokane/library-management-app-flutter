import 'package:library_app/core/error/failures.dart';
import 'package:library_app/core/usecase/usecase.dart';
import 'package:library_app/features/books/domain/entities/book_entity.dart';
import 'package:library_app/features/books/domain/repositories/book_repository.dart';

class SearchBooksParams {
  final String query;
  const SearchBooksParams(this.query);
}

class SearchBooksUseCase implements UseCase<List<BookEntity>, SearchBooksParams> {
  final BookRepository repository;
  const SearchBooksUseCase(this.repository);

  @override
  Future<Result<List<BookEntity>>> call(SearchBooksParams params) {
    return repository.searchBooks(params.query);
  }
}
