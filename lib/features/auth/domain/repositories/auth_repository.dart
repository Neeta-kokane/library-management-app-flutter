import 'package:library_app/core/error/failures.dart';
import 'package:library_app/features/auth/domain/entities/auth_session.dart';

/// Domain-layer contract. The Presentation layer depends on this
/// interface, never on [AuthRepositoryImpl] directly — that's what makes
/// the data source swappable (e.g. mock repo in widget tests).
abstract class AuthRepository {
  Future<Result<AuthSession>> login({required String email, required String password});

  Future<Result<AuthSession>> register({
    required String name,
    required String email,
    required String password,
  });

  /// Persists (or clears) the session locally. Called by the login use
  /// case after a successful login, and by a future logout use case.
  Future<void> saveSession(AuthSession session);
  Future<void> clearSession();
  Future<bool> hasActiveSession();
}
