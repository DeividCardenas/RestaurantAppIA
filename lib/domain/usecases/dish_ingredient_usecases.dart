import '../entities/dish_ingredient.dart';
import '../repositories/i_dish_ingredient_repository.dart';

class GetAllDishIngredientsUseCase {
  final IDishIngredientRepository repository;
  GetAllDishIngredientsUseCase(this.repository);
  Future<List<DishIngredient>> call() => repository.getAll();
}

class GetDishIngredientsByDishUseCase {
  final IDishIngredientRepository repository;
  GetDishIngredientsByDishUseCase(this.repository);
  Future<List<DishIngredient>> call(String dishId) => repository.getByDish(dishId);
}

class CreateDishIngredientUseCase {
  final IDishIngredientRepository repository;
  CreateDishIngredientUseCase(this.repository);
  Future<DishIngredient> call({required String dishId, required String ingredientId, required double quantityUsed}) =>
      repository.create(dishId: dishId, ingredientId: ingredientId, quantityUsed: quantityUsed);
}

class UpdateDishIngredientUseCase {
  final IDishIngredientRepository repository;
  UpdateDishIngredientUseCase(this.repository);
  Future<DishIngredient> call({required String dishId, required String ingredientId, required double quantityUsed}) =>
      repository.update(dishId: dishId, ingredientId: ingredientId, quantityUsed: quantityUsed);
}

class DeleteDishIngredientUseCase {
  final IDishIngredientRepository repository;
  DeleteDishIngredientUseCase(this.repository);
  Future<void> call({required String dishId, required String ingredientId}) => repository.delete(dishId: dishId, ingredientId: ingredientId);
}
