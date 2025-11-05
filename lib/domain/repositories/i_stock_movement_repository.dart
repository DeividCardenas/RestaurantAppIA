import '../entities/stock_movement.dart';

abstract class IStockMovementRepository {
  Future<List<StockMovement>> getAll();
  Future<StockMovement> create({required String ingredientName, required String movementType, required double quantityMoved, required String reason, String? userId});
  Future<StockMovement> update({required String id, required String ingredientName, required String movementType, required double quantityMoved, required String reason, String? userId});
  Future<void> delete(String id);
}
