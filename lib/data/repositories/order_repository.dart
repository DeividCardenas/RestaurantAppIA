import 'package:restaurant_app/data/api/order_api.dart';
import 'package:restaurant_app/domain/entities/order.dart' as domain;
import 'package:restaurant_app/domain/repositories/i_order_repository.dart';

class OrderRepository implements IOrderRepository {
  final OrderApi api;
  OrderRepository(this.api);

  @override
  Future<List<domain.Order>> getKitchenQueue({required List<String> statuses}) async {
    final rows = await api.getKitchenQueue(statuses);
    return rows.map((m) {
      final id = (m['id'] ?? m['id_uuid'] ?? m['uuid'] ?? '').toString();
      final status = (m['status'] ?? '').toString();
      final tableId = (m['table_id'] ?? m['tableId'])?.toString();
      final tableName = _extractTableName(m);
      final dishName = _extractDishName(m);
      final dishPrice = _extractDishPrice(m);
      final customerName = (m['customer_name'] ?? m['customerName'])?.toString();
      final createdAtStr = (m['created_at'] ?? m['createdAt'])?.toString();
      final createdAt = createdAtStr != null ? DateTime.tryParse(createdAtStr) : null;
      final startedAtStr = (m['started_at'] ?? m['startedAt'])?.toString();
      final startedAt = startedAtStr != null ? DateTime.tryParse(startedAtStr) : null;
      final completedAtStr = (m['completed_at'] ?? m['completedAt'])?.toString();
      final completedAt = completedAtStr != null ? DateTime.tryParse(completedAtStr) : null;
      final quantity = (m['quantity'] is num) ? (m['quantity'] as num).toInt() : int.tryParse('${m['quantity'] ?? ''}');
      return domain.Order(
        id: id,
        tableId: tableId,
        tableName: tableName,
        dishName: dishName,
        dishPrice: dishPrice,
        customerName: customerName,
        status: status,
        quantity: quantity,
        createdAt: createdAt,
        startedAt: startedAt,
        completedAt: completedAt,
      );
    }).toList();
  }

  @override
  Future<domain.Order> updateStatus({required String id, required String status}) async {
    final m = await api.updateStatus(id, status);
    final returnedId = (m['id'] ?? id).toString();
    final tableId = (m['table_id'] ?? m['tableId'])?.toString();
    final tableName = _extractTableName(m);
    final dishId = (m['dish_id'] ?? m['dishId'])?.toString();
    final dishName = _extractDishName(m);
    final dishPrice = _extractDishPrice(m);
    final customerName = (m['customer_name'] ?? m['customerName'])?.toString();
    final createdAtStr = (m['created_at'] ?? m['createdAt'])?.toString();
    final createdAt = createdAtStr != null ? DateTime.tryParse(createdAtStr) : null;
    final startedAtStr = (m['started_at'] ?? m['startedAt'])?.toString();
    final startedAt = startedAtStr != null ? DateTime.tryParse(startedAtStr) : null;
    final completedAtStr = (m['completed_at'] ?? m['completedAt'])?.toString();
    final completedAt = completedAtStr != null ? DateTime.tryParse(completedAtStr) : null;
    final quantity = (m['quantity'] is num) ? (m['quantity'] as num).toInt() : int.tryParse('${m['quantity'] ?? ''}');
    return domain.Order(id: returnedId, tableId: tableId, tableName: tableName, dishId: dishId, dishName: dishName, dishPrice: dishPrice, customerName: customerName, status: (m['status'] ?? status).toString(), quantity: quantity, createdAt: createdAt, startedAt: startedAt, completedAt: completedAt);
  }

  @override
  Future<domain.Order> createItem({String? tableId, required String dishId, required int quantity, required String createdBy, required String status}) async {
    final m = await api.createItem(tableId: tableId, dishId: dishId, quantity: quantity, createdBy: createdBy, status: status);
    final id = (m['id'] ?? m['uuid'] ?? m['id_uuid']).toString();
    final returnedTableId = (m['table_id'] ?? m['tableId'])?.toString();
    final tableName = _extractTableName(m);
    final createdAtStr = (m['created_at'] ?? m['createdAt'])?.toString();
    final createdAt = createdAtStr != null ? DateTime.tryParse(createdAtStr) : null;
    final qty = (m['quantity'] is num) ? (m['quantity'] as num).toInt() : quantity;
    return domain.Order(id: id, tableId: returnedTableId, tableName: tableName, dishId: (m['dish_id'] ?? m['dishId'])?.toString(), customerName: (m['customer_name'] ?? m['customerName'])?.toString(), status: (m['status'] ?? 'pendiente').toString(), quantity: qty, createdAt: createdAt);
  }

  @override
  Future<List<domain.Order>> getMyItems({required String createdBy, List<String>? statuses}) async {
    final rows = await api.getMyItems(createdBy: createdBy, statuses: statuses);
    return rows.map((m) {
      final id = (m['id'] ?? m['uuid'] ?? m['id_uuid']).toString();
      final status = (m['status'] ?? '').toString();
      final tableId = (m['table_id'] ?? m['tableId'])?.toString();
      final tableName = _extractTableName(m);
      final dishId = (m['dish_id'] ?? m['dishId'])?.toString();
      final createdAtStr = (m['created_at'] ?? m['createdAt'])?.toString();
      final createdAt = createdAtStr != null ? DateTime.tryParse(createdAtStr) : null;
      final quantity = (m['quantity'] is num) ? (m['quantity'] as num).toInt() : int.tryParse('${m['quantity'] ?? ''}');
      return domain.Order(id: id, tableId: tableId, tableName: tableName, dishId: dishId, customerName: (m['customer_name'] ?? m['customerName'])?.toString(), status: status, quantity: quantity, createdAt: createdAt);
    }).toList();
  }

  @override
  Future<void> deleteItem({required String id}) => api.deleteItem(id);

  String? _extractTableName(Map<String, dynamic> m) {
    // Extraer el número de la mesa del JOIN tables(number)
    if (m['tables'] is Map && m['tables']['number'] != null) {
      return 'Mesa ${m['tables']['number']}';
    }
    // Fallback: si viene en la raíz
    if (m['table_number'] != null) {
      return 'Mesa ${m['table_number']}';
    }
    // Si hay table_name directo
    if (m['table_name'] != null) {
      return (m['table_name'])?.toString();
    }
    // Si hay tableName directo
    if (m['tableName'] != null) {
      return (m['tableName'])?.toString();
    }
    return null;
  }

  String? _extractDishName(Map<String, dynamic> m) {
    // Extraer el nombre del platillo del JOIN dishes(name)
    if (m['dishes'] is Map && m['dishes']['name'] != null) {
      return m['dishes']['name'].toString();
    }
    // Fallback: si viene en la raíz
    if (m['dish_name'] != null) {
      return m['dish_name'].toString();
    }
    // Si hay dishName directo
    if (m['dishName'] != null) {
      return m['dishName'].toString();
    }
    return null;
  }

  double? _extractDishPrice(Map<String, dynamic> m) {
    // Extraer el precio del platillo del JOIN dishes(price)
    if (m['dishes'] is Map && m['dishes']['price'] != null) {
      final price = m['dishes']['price'];
      if (price is num) return price.toDouble();
      if (price is String) return double.tryParse(price);
    }
    // Fallback: si viene en la raíz
    if (m['dish_price'] != null) {
      final price = m['dish_price'];
      if (price is num) return price.toDouble();
      if (price is String) return double.tryParse(price);
    }
    // Si hay dishPrice directo
    if (m['dishPrice'] != null) {
      final price = m['dishPrice'];
      if (price is num) return price.toDouble();
      if (price is String) return double.tryParse(price);
    }
    return null;
  }
}
