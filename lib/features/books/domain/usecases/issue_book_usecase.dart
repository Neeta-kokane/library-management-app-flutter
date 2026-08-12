import 'package:library_app/core/error/failures.dart';
import 'package:library_app/core/usecase/usecase.dart';
import 'package:library_app/features/books/domain/entities/book_entity.dart';
import 'package:library_app/features/books/domain/entities/issue_result_entity.dart';
import 'package:library_app/features/books/domain/repositories/book_repository.dart';

class IssueBookParams {
  final BookEntity book;
  const IssueBookParams(this.book);
}

/// Issues [book] to the currently logged-in user (identity comes from the
/// JWT server-side — this use case never takes a userId).
///
/// Availability is checked in two places by design:
///  1. Here, against the entity already in memory — fails fast with no
///     network round trip if the list the user is looking at is current.
///  2. On the server, inside a DB transaction — the authoritative check,
///     since the in-memory list could be stale (another user just took
///     the last copy). The server returns 409 "Not Available" in that case.
class IssueBookUseCase implements UseCase<IssueResultEntity, IssueBookParams> {
  final BookRepository repository;
  const IssueBookUseCase(this.repository);

  @override
  Future<Result<IssueResultEntity>> call(IssueBookParams params) async {
    if (!params.book.isAvailable) {
      return const ResultFailure(Failure('Not Available', type: FailureType.conflict));
    }
    return repository.issueBook(params.book.id);
  }
}
