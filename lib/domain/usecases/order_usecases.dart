import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/domain/entities/order.dart';
import 'package:restaurant_app/domain/repositories/i_order_repository.dart';

class GetKitchenQueueUseCase {
  final IOrderRepository repository;
  GetKitchenQueueUseCase(this.repository);
  Future<List<Order>> call({List<String>? statuses}) => repository.getKitchenQueue(
        statuses: statuses ?? const [AppConstants.statusPending, AppConstants.statusInProgress],
      );
}

class UpdateOrderStatusUseCase {
  final IOrderRepository repository;
  UpdateOrderStatusUseCase(this.repository);
  Future<Order> call({required String id, required String status}) => repository.updateStatus(id: id, status: status);
}

class CreateOrderItemUseCase {
  final IOrderRepository repository;
  CreateOrderItemUseCase(this.repository);
  Future<Order> call({String? tableId, required String dishId, required int quantity, required String createdBy, required String status}) =>
      repository.createItem(tableId: tableId, dishId: dishId, quantity: quantity, createdBy: createdBy, status: status);
}

class GetMyOrdersUseCase {
  final IOrderRepository repository;
  GetMyOrdersUseCase(this.repository);
  Future<List<Order>> call({required String createdBy, List<String>? statuses}) => repository.getMyItems(createdBy: createdBy, statuses: statuses);
}

class DeleteOrderItemUseCase {
  final IOrderRepository repository;
  DeleteOrderItemUseCase(this.repository);
  Future<void> call({required String id}) => repository.deleteItem(id: id);
}
