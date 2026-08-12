import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:library_app/features/auth/domain/entities/user_entity.dart';
import 'package:library_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:library_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:library_app/features/auth/domain/usecases/register_usecase.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Owns all authentication state. Screens dispatch events
/// (AuthLoginRequested, AuthRegisterRequested, AuthLogoutRequested) and
/// rebuild off the emitted AuthState — they never call the use case directly.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final AuthRepository _authRepository;

  AuthBloc({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required AuthRepository authRepository,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _authRepository = authRepository,
        super(const AuthState.unknown()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onCheckRequested(AuthCheckRequested event, Emitter<AuthState> emit) async {
    final hasSession = await _authRepository.hasActiveSession();
    if (hasSession) {
      // Placeholder user — a real app would rehydrate via GET /me.
      emit(const AuthState.authenticated(UserEntity(id: -1, name: '', email: '')));
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  Future<void> _onLoginRequested(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthState.loading());
    final result = await _loginUseCase(
      LoginParams(email: event.email, password: event.password),
    );
    result.when(
      success: (session) => emit(AuthState.authenticated(session.user)),
      failure: (f) => emit(AuthState.unauthenticated(error: f.message)),
    );
  }

  Future<void> _onRegisterRequested(AuthRegisterRequested event, Emitter<AuthState> emit) async {
    emit(const AuthState.loading());
    final result = await _registerUseCase(
      RegisterParams(name: event.name, email: event.email, password: event.password),
    );
    result.when(
      success: (session) => emit(AuthState.authenticated(session.user)),
      failure: (f) => emit(AuthState.unauthenticated(error: f.message)),
    );
  }

  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _authRepository.clearSession();
    emit(const AuthState.unauthenticated());
  }
}
