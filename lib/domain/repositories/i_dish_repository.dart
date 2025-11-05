import '../entities/dish.dart';

abstract class IDishRepository {
  Future<List<Dish>> getAllDishes();
  Future<Dish> createDish({String? id, required String name, required String description, required double price});
  Future<Dish> updateDish({required String id, required String name, required String description, required double price});
  Future<void> deleteDish(String id);
}
