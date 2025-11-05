import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:restaurant_app/data/models/user.dart';

class SupabaseApi {
  final SupabaseClient client;

  SupabaseApi({required this.client});

  /// Obtiene el usuario de autenticación actual de Supabase.
  User? get currentUser => client.auth.currentUser;

  /// Inicia sesión usando el SDK de Supabase Auth.
  /// Devuelve el [User] de Supabase si tiene éxito.
  /// Lanza [AuthException] si las credenciales son incorrectas.
  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) {
        throw const AuthException('Error desconocido: El usuario es nulo.');
      }
      return response.user!;
    } on AuthException {
      rethrow; // Propaga el error de autenticación
    }
  }

  /// Cierra la sesión en el SDK de Supabase.
  Future<void> logout() async {
    await client.auth.signOut();
  }

  /// Registra un usuario en Supabase Auth y crea su perfil en la tabla 'users'.
  /// Retorna el usuario de Supabase (Auth) si todo sale bien.
  /// Registra un nuevo usuario en Supabase Auth y crea su perfil en la tabla users.
  /// Devuelve un Map con 'authUser' y 'profile' para evitar consultas adicionales.
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      print('🔵 Iniciando registro para: $email');
      
      // 1) Crear en Auth
      final response = await client.auth.signUp(
        email: email,
        password: password,
      );

      final created = response.user;
      if (created == null) {
        print('❌ signUp falló: no devolvió usuario');
        throw const AuthException('No se pudo crear el usuario en Auth.');
      }

      print('✅ Usuario creado en Auth con ID: ${created.id}');

      // 2) Crear perfil en la tabla 'users' (tu tabla de perfiles)
      try {
        print('🔵 Intentando insertar en tabla users...');
        
        final createdProfile = await client
            .from('users')
            .insert({
              'id': created.id,
              'name': name,
              'email': email,
              'password': password,
              'role': role,
              'phone': null,
              'created_at': DateTime.now().toIso8601String(),
            })
            .select()
            .single();

        print('✅ Perfil creado en users table: $createdProfile');

        // Si la inserción no contiene id, lanzamos
        if (createdProfile['id'] == null) {
          try {
            await client.auth.admin.deleteUser(created.id);
          } catch (_) {}
          throw Exception('Error al crear el perfil del usuario.');
        }

        // ✅ Devolver AMBOS: el user de Auth y el profile de la tabla
        // Así evitamos tener que hacer getUserProfile() que puede fallar por RLS
        return {
          'authUser': created,
          'profile': AppUser.fromJson(createdProfile),
        };
      } catch (e) {
        print('❌ Error al insertar en users table: $e');
        // Intentamos limpiar el usuario de Auth
        try {
          await client.auth.admin.deleteUser(created.id);
        } catch (_) {}
        rethrow;
      }
    } on AuthException {
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  /// Obtiene los datos del perfil del usuario desde tu tabla 'users'.
  /// coincide con el 'id' del usuario de 'auth.users'.
  /// Devuelve tu modelo [AppUser] (de /data/models/user.dart).
  Future<AppUser> getUserProfile(String userId) async {
    try {
      final response = await client
          .from('users') //
          .select()
          .eq('id', userId)
          .single(); // Lanza error si no encuentra exactamente 1

      // Tu factory AppUser.fromJson se encarga de mapear el JSON
      return AppUser.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        // No se encontró el perfil - más claro para el usuario
        throw Exception('El usuario no tiene un perfil registrado. Por favor contacta al administrador para crear tu perfil con rol asignado.');
      }
      throw Exception('Error de base de datos al obtener perfil: ${e.message}');
    } catch (e) {
      // Si falla (ej. perfil no existe, error de RLS)
      throw Exception('Error al obtener el perfil del usuario: ${e.toString()}');
    }
  }
}