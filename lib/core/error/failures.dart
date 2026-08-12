/// A lightweight Either-style result type so the Domain layer never leaks
/// exceptions upward. Deliberately hand-rolled (no `dartz`/`fpdart` dep) to
/// keep the project buildable with zero extra packages during an interview.
///
/// Usage:
///   final result = await useCase(params);
///   result.when(
///     success: (data) => ...,
///     failure: (failure) => ...,
///   );
sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) {
    final self = this;
    if (self is Success<T>) return success(self.data);
    if (self is ResultFailure<T>) return failure(self.failure);
    throw StateError('Unreachable');
  }

  bool get isSuccess => this is Success<T>;
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

final class ResultFailure<T> extends Result<T> {
  final Failure failure;
  const ResultFailure(this.failure);
}

/// Domain-level failure — the Presentation layer only ever sees this,
/// never a raw SocketException/FormatException/etc.
class Failure {
  final String message;
  final FailureType type;

  const Failure(this.message, {this.type = FailureType.unknown});

  @override
  String toString() => message;
}

enum FailureType {
  network, // no connection / timeout
  unauthorized, // 401 — invalid credentials or expired token
  notFound, // 404
  conflict, // 409 — e.g. "Not Available", "already issued"
  validation, // 400
  server, // 5xx
  unknown,
}
