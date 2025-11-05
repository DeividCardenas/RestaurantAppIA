import 'package:restaurant_app/domain/entities/dish.dart';
import 'package:restaurant_app/domain/repositories/i_dish_repository.dart';
import 'package:restaurant_app/data/api/dish_api.dart';

class DishRepository implements IDishRepository {
  final DishApi api;
  DishRepository(this.api);

  @override
  Future<Dish> createDish({String? id, required String name, required String description, required double price}) async {
    final m = await api.createDish(id: id, name: name, description: description, price: price);
    final returnedId = (m['id'] ?? m['id_uuid'] ?? m['uuid']) as String;
    return Dish(id: returnedId, name: m['name'] as String, description: m['description'] as String, price: (m['price'] as num).toDouble());
  }

  @override
  Future<Dish> updateDish({required String id, required String name, required String description, required double price}) async {
    final m = await api.updateDish(id: id, name: name, description: description, price: price);
    final returnedId = (m['id'] ?? m['id_uuid'] ?? m['uuid']) as String;
    return Dish(id: returnedId, name: m['name'] as String, description: m['description'] as String, price: (m['price'] as num).toDouble());
  }

  @override
  Future<void> deleteDish(String id) async {
    await api.deleteDish(id);
  }

  @override
  Future<List<Dish>> getAllDishes() async {
    final list = await api.getAllDishes();
    return list.map((m) {
      final id = (m['id'] ?? m['id_uuid'] ?? m['uuid']) as String;
      return Dish(id: id, name: m['name'] as String, description: m['description'] as String, price: (m['price'] as num).toDouble());
    }).toList();
  }
}
