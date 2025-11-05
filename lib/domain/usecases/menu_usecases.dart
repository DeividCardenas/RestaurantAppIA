import '../entities/dish.dart';
import '../repositories/i_dish_repository.dart';

class GetAllDishesUseCase {
  final IDishRepository repository;
  GetAllDishesUseCase(this.repository);
  Future<List<Dish>> call() => repository.getAllDishes();
}

class CreateDishUseCase {
  final IDishRepository repository;
  CreateDishUseCase(this.repository);
  Future<Dish> call({String? id, required String name, required String description, required double price}) =>
      repository.createDish(id: id, name: name, description: description, price: price);
}

class UpdateDishUseCase {
  final IDishRepository repository;
  UpdateDishUseCase(this.repository);
  Future<Dish> call({required String id, required String name, required String description, required double price}) =>
      repository.updateDish(id: id, name: name, description: description, price: price);
}

class DeleteDishUseCase {
  final IDishRepository repository;
  DeleteDishUseCase(this.repository);
  Future<void> call(String id) => repository.deleteDish(id);
}
