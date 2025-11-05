import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:restaurant_app/core/constants.dart';

class UserApi {
  final SupabaseClient client;
  UserApi({required this.client});

  // Cliente temporal para operaciones que no deben afectar la sesión actual
  SupabaseClient? _tempClient;

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final response = await client.from('users').select();
    // `.select()` in the project's usage returns a dynamic that can be cast to List
    return List<Map<String, dynamic>>.from(response as List);
  }

  Future<Map<String, dynamic>> createUser({
    required String id,
    required String name,
    required String role,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      // Crear un cliente temporal para no afectar la sesión actual
      _tempClient = SupabaseClient(
        AppConstants.supabaseUrl,
        AppConstants.supabaseAnonKey,
      );

      // 1. Crear usuario en Supabase Auth usando el cliente temporal
      final authResponse = await _tempClient!.auth.signUp(
        email: email,
        password: password,
      );

      if (authResponse.user == null) {
        throw Exception('No se pudo crear el usuario en Auth');
      }

      final userId = authResponse.user!.id;

      // 2. Crear registro en la tabla users usando el cliente principal
      // (que tiene la sesión del gerente)
      final response = await client.from('users').upsert({
        'id': userId,
        'name': name,
        'role': role,
        'email': email,
        'phone': phone,
        'created_at': DateTime.now().toIso8601String(),
      }).select().single();

      // 3. Limpiar el cliente temporal
      await _tempClient!.dispose();
      _tempClient = null;

      return Map<String, dynamic>.from(response);
    } catch (e) {
      // Limpiar cliente temporal en caso de error
      try {
        await _tempClient?.dispose();
        _tempClient = null;
      } catch (_) {}
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateUser({
    required String id,
    String? name,
    String? role,
    String? phone,
  }) async {
    final toUpdate = <String, dynamic>{};
    if (name != null) toUpdate['name'] = name;
    if (role != null) toUpdate['role'] = role;
    if (phone != null) toUpdate['phone'] = phone;

    final response = await client.from('users').update(toUpdate).eq('id', id).select().single();
    return Map<String, dynamic>.from(response);
  }

  Future<void> deleteUser(String id) async {
    await client.from('users').delete().eq('id', id);
  }
}
