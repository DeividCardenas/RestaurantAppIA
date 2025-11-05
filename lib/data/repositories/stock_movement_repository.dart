import 'package:restaurant_app/data/api/stock_movement_api.dart';
import 'package:restaurant_app/domain/entities/stock_movement.dart';
import 'package:restaurant_app/domain/repositories/i_stock_movement_repository.dart';

class StockMovementRepository implements IStockMovementRepository {
  final StockMovementApi api;
  StockMovementRepository(this.api);

  StockMovement _fromMap(Map<String, dynamic> m) {
    print('🔄 Mapping record: $m');
    // Extract ingredient name from joined data or use ingredient_id as fallback
    String ingredientName = '';
    if (m['ingredients'] != null && m['ingredients'] is Map) {
      ingredientName = (m['ingredients'] as Map)['name'] as String? ?? '';
    } else if (m['ingredient_name'] != null) {
      ingredientName = m['ingredient_name'] as String;
    } else if (m['ingredient_id'] != null) {
      // Fallback: use ingredient_id if no name available
      ingredientName = 'ID: ${(m['ingredient_id'] as String).substring(0, 8)}...';
    }

    return StockMovement(
      id: (m['id'] ?? m['id_uuid'] ?? m['uuid']) as String,
      ingredientName: ingredientName.isEmpty ? 'Sin nombre' : ingredientName,
      movementType: (m['movement_type'] ?? m['movementType'] ?? m['analysis_type'] ?? 'entrada') as String,
      quantityMoved: ((m['quantity_moved'] ?? m['quantityMoved'] ?? 0) as num).toDouble(),
      reason: (m['reason'] ?? m['insights'] ?? '') as String,
      userId: m['user_id'] as String?,
    );
  }

  @override
  Future<StockMovement> create({required String ingredientName, required String movementType, required double quantityMoved, required String reason, String? userId}) async {
    final m = await api.create(ingredientName: ingredientName, movementType: movementType, quantityMoved: quantityMoved, reason: reason, userId: userId);
    return _fromMap(m);
  }

  @override
  Future<void> delete(String id) async {
    await api.delete(id);
  }

  @override
  Future<List<StockMovement>> getAll() async {
    final list = await api.getAll();
    return list.map(_fromMap).toList();
  }

  @override
  Future<StockMovement> update({required String id, required String ingredientName, required String movementType, required double quantityMoved, required String reason, String? userId}) async {
    final m = await api.update(id: id, ingredientName: ingredientName, movementType: movementType, quantityMoved: quantityMoved, reason: reason, userId: userId);
    return _fromMap(m);
  }
}
