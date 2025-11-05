import 'package:restaurant_app/data/api/recipe_api.dart';
import 'package:restaurant_app/domain/entities/recipe.dart';
import 'package:restaurant_app/domain/repositories/i_recipe_repository.dart';

class RecipeRepository implements IRecipeRepository {
  final RecipeApi api;
  RecipeRepository(this.api);

  @override
  Future<Recipe> create({String? id, required String name, required String description, required String ingredients, required String steps}) async {
    final m = await api.create(id: id, name: name, description: description, ingredients: ingredients, steps: steps);
    final returnedId = (m['id'] ?? m['id_uuid'] ?? m['uuid']) as String;
    return Recipe(
      id: returnedId,
      name: m['name'] as String,
      description: m['description'] as String,
      ingredients: m['ingredients'] as String,
      steps: m['steps'] as String,
    );
  }

  @override
  Future<void> delete(String id) async {
    await api.delete(id);
  }

  @override
  Future<List<Recipe>> getAll() async {
    final list = await api.getAll();
    return list.map((m) {
      final id = (m['id'] ?? m['id_uuid'] ?? m['uuid']) as String;
      return Recipe(
        id: id,
        name: m['name'] as String,
        description: m['description'] as String,
        ingredients: m['ingredients'] as String,
        steps: m['steps'] as String,
      );
    }).toList();
  }

  @override
  Future<Recipe> update({required String id, required String name, required String description, required String ingredients, required String steps}) async {
    final m = await api.update(id: id, name: name, description: description, ingredients: ingredients, steps: steps);
    final returnedId = (m['id'] ?? m['id_uuid'] ?? m['uuid']) as String;
    return Recipe(
      id: returnedId,
      name: m['name'] as String,
      description: m['description'] as String,
      ingredients: m['ingredients'] as String,
      steps: m['steps'] as String,
    );
  }
}
