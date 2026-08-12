import 'package:library_app/core/error/failures.dart';
import 'package:library_app/core/usecase/usecase.dart';
import 'package:library_app/features/auth/domain/entities/auth_session.dart';
import 'package:library_app/features/auth/domain/repositories/auth_repository.dart';

class LoginParams {
  final String email;
  final String password;
  const LoginParams({required this.email, required this.password});
}

/// Encapsulates the single "log a student in" business action.
/// On success it also persists the session — the Presentation layer
/// doesn't need to know that a login involves a save step.
class LoginUseCase implements UseCase<AuthSession, LoginParams> {
  final AuthRepository repository;
  const LoginUseCase(this.repository);

  @override
  Future<Result<AuthSession>> call(LoginParams params) async {
    final result = await repository.login(email: params.email, password: params.password);

    if (result is Success<AuthSession>) {
      await repository.saveSession(result.data);
      return result;
    }
    return result; // pass the Failure through unchanged
  }
}
