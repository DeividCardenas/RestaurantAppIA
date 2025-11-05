import 'package:restaurant_app/data/api/dish_ingredient_api.dart';
import 'package:restaurant_app/domain/entities/dish_ingredient.dart';
import 'package:restaurant_app/domain/repositories/i_dish_ingredient_repository.dart';

class DishIngredientRepository implements IDishIngredientRepository {
  final DishIngredientApi api;
  DishIngredientRepository(this.api);

  DishIngredient _fromMap(Map<String, dynamic> m) => DishIngredient(
        dishId: (m['dish_id'] ?? m['dishId']) as String,
        ingredientId: (m['ingredient_id'] ?? m['ingredientId']) as String,
        quantityUsed: ((m['quantity_used'] ?? m['quantityUsed']) as num).toDouble(),
      );

  @override
  Future<DishIngredient> create({required String dishId, required String ingredientId, required double quantityUsed}) async {
    final m = await api.create(dishId: dishId, ingredientId: ingredientId, quantityUsed: quantityUsed);
    return _fromMap(m);
  }

  @override
  Future<void> delete({required String dishId, required String ingredientId}) async {
    await api.delete(dishId: dishId, ingredientId: ingredientId);
  }

  @override
  Future<List<DishIngredient>> getAll() async {
    final list = await api.getAll();
    return list.map(_fromMap).toList();
  }

  @override
  Future<List<DishIngredient>> getByDish(String dishId) async {
    final list = await api.getByDish(dishId);
    return list.map(_fromMap).toList();
  }

  @override
  Future<DishIngredient> update({required String dishId, required String ingredientId, required double quantityUsed}) async {
    final m = await api.update(dishId: dishId, ingredientId: ingredientId, quantityUsed: quantityUsed);
    return _fromMap(m);
  }
}
