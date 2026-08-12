import 'package:library_app/core/error/exceptions.dart';
import 'package:library_app/core/error/failures.dart';

/// Shared by every repository implementation's catch block — keeps the
/// statusCode -> FailureType mapping in one place instead of duplicated
/// per feature.
Failure mapExceptionToFailure(Object error) {
  if (error is ApiException) {
    final type = switch (error.statusCode) {
      401 => FailureType.unauthorized,
      404 => FailureType.notFound,
      409 => FailureType.conflict,
      400 => FailureType.validation,
      null => FailureType.network,
      >= 500 => FailureType.server,
      _ => FailureType.unknown,
    };
    return Failure(error.message, type: type);
  }
  return Failure(error.toString());
}
