import 'package:library_app/core/error/failures.dart';
import 'package:library_app/features/tracking/domain/entities/issued_book_entity.dart';

abstract class TrackingRepository {
  /// The logged-in user's currently borrowed books — the "user
  /// profile/dashboard" requirement.
  Future<Result<List<IssuedBookEntity>>> getBorrowedBooks();
}
