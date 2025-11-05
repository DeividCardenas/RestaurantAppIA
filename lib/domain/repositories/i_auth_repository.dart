import 'package:restaurant_app/domain/entities/user.dart';

/// Contrato abstracto para el repositorio de autenticación.
/// Define QUÉ se puede hacer, pero no CÓMO se hace.
abstract class IAuthRepository {

  /// Verifica si hay una sesión de usuario activa.
  /// Devuelve el [User] si existe, o [null] si no hay sesión.
  /// Lanza una [Exception] si hay un error al verificar.
  Future<User?> checkSession();

  /// Inicia sesión con email y contraseña.
  /// Devuelve el [User] autenticado.
  /// Lanza una [Exception] si las credenciales son incorrectas
  /// o si ocurre cualquier otro error.
  Future<User> login(String email, String password);

  /// Cierra la sesión del usuario actual.
  /// Lanza una [Exception] si ocurre un error.
  Future<void> logout();

  /// Registra un nuevo usuario con nombre, email, contraseña y rol.
  /// Devuelve el [User] creado.
  /// Lanza [Exception] si ocurre cualquier error (email en uso, RLS, etc.).
  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String role,
  });
}