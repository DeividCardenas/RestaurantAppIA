import '../entities/dish_ingredient.dart';

abstract class IDishIngredientRepository {
  Future<List<DishIngredient>> getAll();
  Future<List<DishIngredient>> getByDish(String dishId);
  Future<DishIngredient> create({required String dishId, required String ingredientId, required double quantityUsed});
  Future<DishIngredient> update({required String dishId, required String ingredientId, required double quantityUsed});
  Future<void> delete({required String dishId, required String ingredientId});
}
