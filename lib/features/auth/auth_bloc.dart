import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:restaurant_app/domain/entities/user.dart' as domain;
import 'package:restaurant_app/domain/usecases/auth_usecases.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// --- 1. EVENTOS (Events) ---
// (Sin cambios)
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object> get props => [];
}

class CheckAuthStatus extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}

class LogoutRequested extends AuthEvent {}


// --- 2. ESTADOS (States) ---
// (Sin cambios)
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final domain.User user;
  const Authenticated(this.user);
  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override
  List<Object?> get props => [message];
}


// --- 3. BLoC (Business Logic Component) ---
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final CheckSessionUseCase _checkSessionUseCase;
  final LogoutUseCase _logoutUseCase;

  AuthBloc({
    required LoginUseCase loginUseCase,
    required CheckSessionUseCase checkSessionUseCase,
    required LogoutUseCase logoutUseCase,
  })  : _loginUseCase = loginUseCase,
        _checkSessionUseCase = checkSessionUseCase,
        _logoutUseCase = logoutUseCase,
        super(AuthInitial()) {

    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LoginRequested>(_onLoginRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  /// Manejador para el evento [CheckAuthStatus]
  Future<void> _onCheckAuthStatus(
      CheckAuthStatus event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _checkSessionUseCase();
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(Unauthenticated());
      }
    } catch (e) {
      emit(Unauthenticated());
    }
  }

  /// Manejador para el evento [LoginRequested]
  Future<void> _onLoginRequested(
      LoginRequested event, Emitter<AuthState> emit) async {
    print('🔐 Attempting login for: ${event.email}');
    emit(AuthLoading());
    try {
      final user = await _loginUseCase(event.email, event.password);
      print('✅ Login successful for: ${user.email} (role: ${user.role})');
      emit(Authenticated(user));
    } catch (e) {
      // --- 2. BLOQUE CATCH ACTUALIZADO ---
      // Ahora identifica el tipo de error para dar un mensaje más limpio.
      print('❌ Login error: $e');
      String errorMessage = 'Ocurrió un error desconocido.';
      if (e is AuthException) {
        // Error de Supabase Auth (ej. "Invalid login credentials")
        errorMessage = e.message;
        print('   AuthException: ${e.message}');
      } else if (e is PostgrestException) {
        // Error de la base de datos (ej. el 500 que tuviste, o un RLS)
        errorMessage = 'Error de base de datos: ${e.message}';
        print('   PostgrestException: ${e.message}');
      } else {
        // Cualquier otro error
        errorMessage = e.toString();
        print('   Generic error: $e');
      }
      emit(AuthError(errorMessage));
      // --- FIN DE LA ACTUALIZACIÓN ---
    }
  }

  /// Manejador para el evento [LogoutRequested]
  Future<void> _onLogoutRequested(
      LogoutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _logoutUseCase();
      emit(Unauthenticated());
    } catch (e) {
      emit(Unauthenticated());
    }
  }
}