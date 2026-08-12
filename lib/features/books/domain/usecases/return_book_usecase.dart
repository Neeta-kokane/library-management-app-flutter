import 'package:library_app/core/error/failures.dart';
import 'package:library_app/core/usecase/usecase.dart';
import 'package:library_app/features/books/domain/repositories/book_repository.dart';

class ReturnBookParams {
  final int bookId;
  const ReturnBookParams(this.bookId);
}

class ReturnBookUseCase implements UseCase<void, ReturnBookParams> {
  final BookRepository repository;
  const ReturnBookUseCase(this.repository);

  @override
  Future<Result<void>> call(ReturnBookParams params) {
    return repository.returnBook(params.bookId);
  }
}
