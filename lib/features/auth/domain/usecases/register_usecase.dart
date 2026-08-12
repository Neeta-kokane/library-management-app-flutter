import 'package:library_app/core/error/failures.dart';
import 'package:library_app/core/usecase/usecase.dart';
import 'package:library_app/features/auth/domain/entities/auth_session.dart';
import 'package:library_app/features/auth/domain/repositories/auth_repository.dart';

class RegisterParams {
  final String name;
  final String email;
  final String password;
  const RegisterParams({required this.name, required this.email, required this.password});
}

/// Registers a new user and, on success, persists the returned session so
/// the user is logged in immediately (same behaviour as LoginUseCase).
class RegisterUseCase implements UseCase<AuthSession, RegisterParams> {
  final AuthRepository repository;
  const RegisterUseCase(this.repository);

  @override
  Future<Result<AuthSession>> call(RegisterParams params) async {
    final result = await repository.register(
      name: params.name,
      email: params.email,
      password: params.password,
    );

    if (result is Success<AuthSession>) {
      await repository.saveSession(result.data);
      return result;
    }
    return result; // pass the Failure through unchanged
  }
}
