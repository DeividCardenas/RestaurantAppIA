import 'package:equatable/equatable.dart';

class Order extends Equatable {
  final String id;
  final String? tableId;
  final String? tableName;
  final String? dishId;
  final String? dishName;
  final double? dishPrice; // Precio del platillo
  final String? customerName;
  final String status; // pendiente | en preparación | listo | entregado | pagado
  final int? quantity;
  final DateTime? createdAt;
  final DateTime? startedAt;   // Cuando se marcó como "en preparación"
  final DateTime? completedAt; // Cuando se marcó como "listo"

  const Order({
    required this.id,
    this.tableId,
    this.tableName,
    this.dishId,
    this.dishName,
    this.dishPrice,
    this.customerName,
    required this.status,
    this.quantity,
    this.createdAt,
    this.startedAt,
    this.completedAt,
  });

  Order copyWith({String? status, int? quantity}) => Order(
        id: id,
        tableId: tableId,
        tableName: tableName,
        dishId: dishId,
        dishName: dishName,
        dishPrice: dishPrice,
        customerName: customerName,
        status: status ?? this.status,
        quantity: quantity ?? this.quantity,
        createdAt: createdAt,
        startedAt: startedAt,
        completedAt: completedAt,
      );

  /// Calcula el tiempo de preparación real (desde started_at hasta completed_at)
  Duration? get preparationTime {
    if (startedAt != null && completedAt != null) {
      return completedAt!.difference(startedAt!);
    }
    return null;
  }

  /// Calcula el total del pedido (precio * cantidad)
  double get totalPrice {
    final price = dishPrice ?? 0.0;
    final qty = quantity ?? 1;
    return price * qty;
  }

  @override
  List<Object?> get props => [id, tableId, tableName, dishId, dishName, dishPrice, customerName, status, quantity, createdAt, startedAt, completedAt];
}
