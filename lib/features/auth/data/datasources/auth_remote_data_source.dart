import 'package:library_app/core/constants/api_constants.dart';
import 'package:library_app/core/network/api_client.dart';
import 'package:library_app/features/auth/data/models/auth_session_model.dart';

/// The ONLY class in the app that knows the login endpoint's exact shape.
/// Throws [ApiException] on failure — never catches it, that's the
/// repository's job.
class AuthRemoteDataSource {
  final ApiClient _apiClient;
  const AuthRemoteDataSource(this._apiClient);

  Future<AuthSessionModel> login({required String email, required String password}) async {
    final response = await _apiClient.post(
      ApiConstants.login,
      body: {'email': email, 'password': password},
      requiresAuth: false,
    );
    return AuthSessionModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  /// POST /auth/register — creates the user, returns the same
  /// { token, user } shape as login so the user is logged in immediately.
  Future<AuthSessionModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.register,
      body: {'name': name, 'email': email, 'password': password},
      requiresAuth: false,
    );
    return AuthSessionModel.fromJson(response['data'] as Map<String, dynamic>);
  }
}
