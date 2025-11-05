import '../entities/dining_table.dart';

abstract class ITableRepository {
  Future<List<DiningTable>> getAll();
  Future<DiningTable> create({String? id, required String code, required int capacity, required String status});
  Future<DiningTable> update({required String id, required String code, required int capacity, required String status});
  Future<void> delete(String id);
}
