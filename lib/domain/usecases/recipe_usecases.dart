import '../entities/recipe.dart';
import '../repositories/i_recipe_repository.dart';

class GetAllRecipesUseCase {
  final IRecipeRepository repository;
  GetAllRecipesUseCase(this.repository);
  Future<List<Recipe>> call() => repository.getAll();
}

class CreateRecipeUseCase {
  final IRecipeRepository repository;
  CreateRecipeUseCase(this.repository);
  Future<Recipe> call({String? id, required String name, required String description, required String ingredients, required String steps}) =>
      repository.create(id: id, name: name, description: description, ingredients: ingredients, steps: steps);
}

class UpdateRecipeUseCase {
  final IRecipeRepository repository;
  UpdateRecipeUseCase(this.repository);
  Future<Recipe> call({required String id, required String name, required String description, required String ingredients, required String steps}) =>
      repository.update(id: id, name: name, description: description, ingredients: ingredients, steps: steps);
}

class DeleteRecipeUseCase {
  final IRecipeRepository repository;
  DeleteRecipeUseCase(this.repository);
  Future<void> call(String id) => repository.delete(id);
}
