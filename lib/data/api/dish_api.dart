import 'package:restaurant_app/data/api/supabase_api.dart';

class DishApi {
  final SupabaseApi client;
  DishApi(this.client);

  Future<List<Map<String, dynamic>>> getAllDishes() async {
    try {
      final response = await client.client.from('dishes').select();
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      // Wrap and rethrow so callers can show a useful message
      throw Exception('Error fetching dishes: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> createDish({String? id, required String name, required String description, required double price}) async {
    final payload = <String, dynamic>{
      'name': name,
      'description': description,
      'price': price,
    };
    if (id != null) payload['id'] = id;

    try {
      final response = await client.client.from('dishes').insert(payload).select().single();
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      throw Exception('Error creating dish: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> updateDish({required String id, required String name, required String description, required double price}) async {
    try {
      // Try updating by id column first
      final response = await client.client.from('dishes').update({
        'name': name,
        'description': description,
        'price': price,
      }).eq('id', id).select().single();
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      // Fallback: try id_uuid column
      try {
        final response = await client.client.from('dishes').update({
          'name': name,
          'description': description,
          'price': price,
        }).eq('id_uuid', id).select().single();
        return Map<String, dynamic>.from(response as Map);
      } catch (e2) {
        throw Exception('Error updating dish: ${e.toString()} / ${e2.toString()}');
      }
    }
  }

  Future<void> deleteDish(String id) async {
    try {
      await client.client.from('dishes').delete().eq('id', id);
      return;
    } catch (e) {
      // Try fallback column
      try {
        await client.client.from('dishes').delete().eq('id_uuid', id);
        return;
      } catch (e2) {
        throw Exception('Error deleting dish: ${e.toString()} / ${e2.toString()}');
      }
    }
  }
}
