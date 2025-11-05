import '../entities/stock_movement.dart';
import '../repositories/i_stock_movement_repository.dart';

class GetAllStockMovementsUseCase {
  final IStockMovementRepository repository;
  GetAllStockMovementsUseCase(this.repository);
  Future<List<StockMovement>> call() => repository.getAll();
}

class CreateStockMovementUseCase {
  final IStockMovementRepository repository;
  CreateStockMovementUseCase(this.repository);
  Future<StockMovement> call({required String ingredientName, required String movementType, required double quantityMoved, required String reason, String? userId}) =>
      repository.create(ingredientName: ingredientName, movementType: movementType, quantityMoved: quantityMoved, reason: reason, userId: userId);
}

class UpdateStockMovementUseCase {
  final IStockMovementRepository repository;
  UpdateStockMovementUseCase(this.repository);
  Future<StockMovement> call({required String id, required String ingredientName, required String movementType, required double quantityMoved, required String reason, String? userId}) =>
      repository.update(id: id, ingredientName: ingredientName, movementType: movementType, quantityMoved: quantityMoved, reason: reason, userId: userId);
}

class DeleteStockMovementUseCase {
  final IStockMovementRepository repository;
  DeleteStockMovementUseCase(this.repository);
  Future<void> call(String id) => repository.delete(id);
}
