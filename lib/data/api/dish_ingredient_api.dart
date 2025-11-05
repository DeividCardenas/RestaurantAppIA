import 'package:restaurant_app/data/api/supabase_api.dart';

class DishIngredientApi {
  final SupabaseApi client;
  DishIngredientApi(this.client);

  Future<List<Map<String, dynamic>>> getAll() async {
    try {
      final response = await client.client.from('dish_ingredients').select();
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      throw Exception('Error fetching dish_ingredients: ${e.toString()}');
    }
  }

  Future<List<Map<String, dynamic>>> getByDish(String dishId) async {
    try {
      final response = await client.client.from('dish_ingredients').select().eq('dish_id', dishId);
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      throw Exception('Error fetching dish_ingredients by dish: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> create({required String dishId, required String ingredientId, required num quantityUsed}) async {
    try {
      final response = await client.client
          .from('dish_ingredients')
          .insert({'dish_id': dishId, 'ingredient_id': ingredientId, 'quantity_used': quantityUsed})
          .select()
          .single();
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      throw Exception('Error creating dish_ingredient: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> update({required String dishId, required String ingredientId, required num quantityUsed}) async {
    try {
      final response = await client.client
          .from('dish_ingredients')
          .update({'quantity_used': quantityUsed})
          .match({'dish_id': dishId, 'ingredient_id': ingredientId})
          .select()
          .single();
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      throw Exception('Error updating dish_ingredient: ${e.toString()}');
    }
  }

  Future<void> delete({required String dishId, required String ingredientId}) async {
    try {
      await client.client.from('dish_ingredients').delete().match({'dish_id': dishId, 'ingredient_id': ingredientId});
    } catch (e) {
      throw Exception('Error deleting dish_ingredient: ${e.toString()}');
    }
  }
}
