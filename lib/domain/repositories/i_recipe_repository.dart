import '../entities/recipe.dart';

abstract class IRecipeRepository {
  Future<List<Recipe>> getAll();
  Future<Recipe> create({String? id, required String name, required String description, required String ingredients, required String steps});
  Future<Recipe> update({required String id, required String name, required String description, required String ingredients, required String steps});
  Future<void> delete(String id);
}
