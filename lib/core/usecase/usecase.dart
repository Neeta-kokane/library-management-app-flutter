import 'package:library_app/core/error/failures.dart';

/// Every use case is a single callable class with one public method: `call`.
/// This is the core Clean Architecture convention — it makes use cases
/// trivially composable, mockable, and testable in isolation from Flutter.
abstract class UseCase<Type, Params> {
  Future<Result<Type>> call(Params params);
}

/// Marker for use cases that take no parameters (e.g. GetBorrowedBooks).
class NoParams {
  const NoParams();
}
