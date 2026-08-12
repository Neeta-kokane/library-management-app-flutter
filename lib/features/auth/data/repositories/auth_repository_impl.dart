import 'package:library_app/core/error/failure_mapper.dart';
import 'package:library_app/core/error/failures.dart';
import 'package:library_app/core/network/token_storage.dart';
import 'package:library_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:library_app/features/auth/domain/entities/auth_session.dart';
import 'package:library_app/features/auth/domain/repositories/auth_repository.dart';

/// Bridges the Domain layer's [AuthRepository] contract to the concrete
/// remote data source + local token storage. This is where exceptions
/// from the network layer get converted into domain [Failure]s.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  const AuthRepositoryImpl(this._remoteDataSource, this._tokenStorage);

  @override
  Future<Result<AuthSession>> login({required String email, required String password}) async {
    try {
      final session = await _remoteDataSource.login(email: email, password: password);
      return Success(session);
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<AuthSession>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final session = await _remoteDataSource.register(name: name, email: email, password: password);
      return Success(session);
    } catch (e) {
      // A 409 here surfaces as Failure("A user with this email already
      // exists", type: FailureType.conflict) — the backend's exact rule.
      return ResultFailure(mapExceptionToFailure(e));
    }
  }

  @override
  Future<void> saveSession(AuthSession session) => _tokenStorage.saveToken(session.token);

  @override
  Future<void> clearSession() => _tokenStorage.clearToken();

  @override
  Future<bool> hasActiveSession() async => (await _tokenStorage.getToken()) != null;
}
