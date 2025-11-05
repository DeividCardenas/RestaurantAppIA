import 'package:restaurant_app/domain/entities/order.dart';

abstract class IOrderRepository {
  Future<List<Order>> getKitchenQueue({required List<String> statuses});
  Future<Order> updateStatus({required String id, required String status});
  Future<Order> createItem({String? tableId, required String dishId, required int quantity, required String createdBy, required String status});
  Future<List<Order>> getMyItems({required String createdBy, List<String>? statuses});
  Future<void> deleteItem({required String id});
}
