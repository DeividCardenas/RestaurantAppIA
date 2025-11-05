import 'package:restaurant_app/domain/entities/user.dart';
import 'package:restaurant_app/domain/repositories/i_auth_repository.dart';

// --- Caso de uso para Iniciar Sesión ---
class LoginUseCase {
  final IAuthRepository repository;
  LoginUseCase(this.repository);

  /// Llama al método login del repositorio.
  /// Propagará el [User] o la [Exception] que devuelva el repositorio.
  Future<User> call(String email, String password) async {
    return repository.login(email, password);
  }
}

// --- Caso de uso para Verificar Sesión ---
class CheckSessionUseCase {
  final IAuthRepository repository;
  CheckSessionUseCase(this.repository);

  /// Llama al método checkSession del repositorio.
  Future<User?> call() async {
    return repository.checkSession();
  }
}

// --- Caso de uso para Cerrar Sesión ---
class LogoutUseCase {
  final IAuthRepository repository;
  LogoutUseCase(this.repository);

  /// Llama al método logout del repositorio.
  Future<void> call() async {
    return repository.logout();
  }
}

// --- Caso de uso para Registrar un usuario con rol ---
class RegisterUseCase {
  final IAuthRepository repository;
  RegisterUseCase(this.repository);

  /// Registra un usuario (crea cuenta en Auth y perfil en la tabla 'users').
  Future<User> call({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    return repository.register(name: name, email: email, password: password, role: role);
  }
}