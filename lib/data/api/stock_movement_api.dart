import 'package:restaurant_app/data/api/supabase_api.dart';

class StockMovementApi {
  final SupabaseApi client;
  StockMovementApi(this.client);

  Future<List<Map<String, dynamic>>> getAll() async {
    try {
      print('🔍 Fetching stock_movements from Supabase...');
      final response = await client.client
          .from('stock_movements')
          .select()
          .order('created_at', ascending: false);
      print('✅ Got ${(response as List).length} stock_movements records');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error in stock_movements API: $e');
      throw Exception('Error fetching stock_movements: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> create({required String ingredientName, required String movementType, required num quantityMoved, required String reason, String? userId}) async {
    try {
      final payload = <String, dynamic>{
        'ingredient_name': ingredientName,
        'movement_type': movementType,
        'quantity_moved': quantityMoved,
        'reason': reason,
      };
      if (userId != null) payload['user_id'] = userId;

      final response = await client.client
          .from('stock_movements')
          .insert(payload)
          .select()
          .single();
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      throw Exception('Error creating stock_movements: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> update({required String id, required String ingredientName, required String movementType, required num quantityMoved, required String reason, String? userId}) async {
    try {
      final payload = <String, dynamic>{
        'ingredient_name': ingredientName,
        'movement_type': movementType,
        'quantity_moved': quantityMoved,
        'reason': reason,
      };
      if (userId != null) payload['user_id'] = userId;

      try {
        final response = await client.client
            .from('stock_movements')
            .update(payload)
            .eq('id', id)
            .select()
            .single();
        return Map<String, dynamic>.from(response as Map);
      } catch (innerE) {
        final response = await client.client
            .from('stock_movements')
            .update(payload)
            .eq('id_uuid', id)
            .select()
            .single();
        return Map<String, dynamic>.from(response as Map);
      }
    } catch (e) {
      throw Exception('Error updating stock_movements: ${e.toString()}');
    }
  }

  Future<void> delete(String id) async {
    try {
      await client.client.from('stock_movements').delete().eq('id', id);
    } catch (e) {
      try {
        await client.client.from('stock_movements').delete().eq('id_uuid', id);
      } catch (e2) {
        throw Exception('Error deleting stock_movements: ${e.toString()} / ${e2.toString()}');
      }
    }
  }
}
