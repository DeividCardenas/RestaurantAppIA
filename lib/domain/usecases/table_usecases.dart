import '../entities/dining_table.dart';
import '../repositories/i_table_repository.dart';

class GetAllTablesUseCase {
  final ITableRepository repository;
  GetAllTablesUseCase(this.repository);
  Future<List<DiningTable>> call() => repository.getAll();
}

class CreateTableUseCase {
  final ITableRepository repository;
  CreateTableUseCase(this.repository);
  Future<DiningTable> call({String? id, required String code, required int capacity, required String status}) =>
      repository.create(id: id, code: code, capacity: capacity, status: status);
}

class UpdateTableUseCase {
  final ITableRepository repository;
  UpdateTableUseCase(this.repository);
  Future<DiningTable> call({required String id, required String code, required int capacity, required String status}) =>
      repository.update(id: id, code: code, capacity: capacity, status: status);
}

class DeleteTableUseCase {
  final ITableRepository repository;
  DeleteTableUseCase(this.repository);
  Future<void> call(String id) => repository.delete(id);
}
