import 'package:restaurant_app/domain/entities/user.dart';

abstract class IUserRepository {
  /// Crea un perfil de usuario con email y contraseña.
  Future<User> createUser({
    required String id,
    required String name,
    required String role,
    required String email,
    required String password,
    String? phone,
  });

  /// Obtiene todos los usuarios
  Future<List<User>> getAllUsers();

  /// Actualiza un perfil de usuario
  Future<User> updateUser({
    required String id,
    String? name,
    String? role,
    String? phone,
  });

  /// Elimina un usuario (perfil). Si aplica, también eliminar credenciales Auth.
  Future<void> deleteUser(String id);
}
