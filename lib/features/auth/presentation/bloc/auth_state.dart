part of 'auth_bloc.dart';

enum AuthStatus { unknown, authenticated, unauthenticated, loading }

class AuthState extends Equatable {
  final AuthStatus status;
  final UserEntity? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.errorMessage,
  });

  const AuthState.unknown() : this();
  const AuthState.loading() : this(status: AuthStatus.loading);
  const AuthState.authenticated(UserEntity user)
      : this(status: AuthStatus.authenticated, user: user);
  const AuthState.unauthenticated({String? error})
      : this(status: AuthStatus.unauthenticated, errorMessage: error);

  @override
  List<Object?> get props => [status, user, errorMessage];
}
