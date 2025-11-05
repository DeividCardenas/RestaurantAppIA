import 'package:restaurant_app/data/api/supabase_api.dart';
import 'package:restaurant_app/data/models/user.dart';
import 'package:restaurant_app/domain/entities/user.dart' as entity;
import 'package:restaurant_app/domain/repositories/i_auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class AuthRepository implements IAuthRepository {
  final SupabaseApi supabaseApi;

  AuthRepository({required this.supabaseApi});

  @override
  Future<entity.User?> checkSession() async {
    final supabaseAuthUser = supabaseApi.currentUser;

    if (supabaseAuthUser == null) {
      return null; // No hay sesión
    }

    // Si hay sesión, buscamos su perfil
    // Si esto falla (lanza Exception), será capturado por el BLoC
    final appUser = await supabaseApi.getUserProfile(supabaseAuthUser.id);

    // Mapeamos y devolvemos la entidad de dominio
    return _mapAppUserToEntity(appUser, supabaseAuthUser.email!);
  }

  @override
  Future<entity.User> login(String email, String password) async {
    // 1. Autenticar con Supabase Auth
    final supabaseAuthUser = await supabaseApi.login(
      email: email,
      password: password,
    );

    // 2. Obtener el perfil de la base de datos
    final appUser = await supabaseApi.getUserProfile(supabaseAuthUser.id);

    // 3. Mapear AppUser (Data) -> User (Domain) y devolver
    return _mapAppUserToEntity(appUser, supabaseAuthUser.email!);
  }

  @override
  Future<void> logout() async {
    return supabaseApi.logout();
  }

  @override
  Future<entity.User> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    // 1. Crear usuario en Auth y perfil en la tabla users
    // register() ahora devuelve {authUser, profile} para evitar getUserProfile()
    final result = await supabaseApi.register(
      name: name,
      email: email,
      password: password,
      role: role,
    );

    // 2. Extraer authUser y profile del resultado
    final supabaseAuthUser = result['authUser'] as supabase.User;
    final appUser = result['profile'] as AppUser;

    // 3. Mapear a entidad de dominio
    return _mapAppUserToEntity(appUser, supabaseAuthUser.email ?? email);
  }

  /// Función de Mapeo PRIVADA.
  /// Convierte el modelo de la capa de Datos [AppUser]
  /// a la entidad de la capa de Dominio [User].
  entity.User _mapAppUserToEntity(AppUser model, String email) {
    return entity.User(
      id: model.id,
      email: email, // El email viene de Supabase Auth
      name: model.name, // El nombre viene de tu tabla 'profiles'
      role: model.role, // El rol viene de tu tabla 'profiles'
    );
  }
}