import 'package:library_app/core/error/failures.dart';
import 'package:library_app/core/usecase/usecase.dart';
import 'package:library_app/features/tracking/domain/entities/issued_book_entity.dart';
import 'package:library_app/features/tracking/domain/repositories/tracking_repository.dart';

class GetBorrowedBooksUseCase implements UseCase<List<IssuedBookEntity>, NoParams> {
  final TrackingRepository repository;
  const GetBorrowedBooksUseCase(this.repository);

  @override
  Future<Result<List<IssuedBookEntity>>> call(NoParams params) {
    return repository.getBorrowedBooks();
  }
}
