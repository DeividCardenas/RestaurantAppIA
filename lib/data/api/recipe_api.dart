import 'package:restaurant_app/data/api/supabase_api.dart';

class RecipeApi {
  final SupabaseApi client;
  RecipeApi(this.client);

  Future<List<Map<String, dynamic>>> getAll() async {
    try {
      final response = await client.client.from('recipes').select();
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      throw Exception('Error fetching recipes: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> create({String? id, required String name, required String description, required String ingredients, required String steps}) async {
    final payload = <String, dynamic>{
      'name': name,
      'description': description,
      'ingredients': ingredients,
      'steps': steps,
    };
    if (id != null) payload['id'] = id;
    try {
      final response = await client.client.from('recipes').insert(payload).select().single();
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      throw Exception('Error creating recipe: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> update({required String id, required String name, required String description, required String ingredients, required String steps}) async {
    try {
      final response = await client.client.from('recipes').update({
        'name': name,
        'description': description,
        'ingredients': ingredients,
        'steps': steps,
      }).eq('id', id).select().single();
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      try {
        final response = await client.client.from('recipes').update({
          'name': name,
          'description': description,
          'ingredients': ingredients,
          'steps': steps,
        }).eq('id_uuid', id).select().single();
        return Map<String, dynamic>.from(response as Map);
      } catch (e2) {
        throw Exception('Error updating recipe: ${e.toString()} / ${e2.toString()}');
      }
    }
  }

  Future<void> delete(String id) async {
    try {
      await client.client.from('recipes').delete().eq('id', id);
    } catch (e) {
      try {
        await client.client.from('recipes').delete().eq('id_uuid', id);
      } catch (e2) {
        throw Exception('Error deleting recipe: ${e.toString()} / ${e2.toString()}');
      }
    }
  }
}
