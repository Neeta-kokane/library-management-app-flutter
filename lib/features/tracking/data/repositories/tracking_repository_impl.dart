import 'package:library_app/core/error/failure_mapper.dart';
import 'package:library_app/core/error/failures.dart';
import 'package:library_app/features/tracking/data/datasources/tracking_remote_data_source.dart';
import 'package:library_app/features/tracking/domain/entities/issued_book_entity.dart';
import 'package:library_app/features/tracking/domain/repositories/tracking_repository.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  final TrackingRemoteDataSource _remoteDataSource;
  const TrackingRepositoryImpl(this._remoteDataSource);

  @override
  Future<Result<List<IssuedBookEntity>>> getBorrowedBooks() async {
    try {
      final books = await _remoteDataSource.getBorrowedBooks();
      return Success(books);
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
