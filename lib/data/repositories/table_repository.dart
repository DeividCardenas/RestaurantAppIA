import 'package:restaurant_app/data/api/table_api.dart';
import 'package:restaurant_app/domain/entities/dining_table.dart';
import 'package:restaurant_app/domain/repositories/i_table_repository.dart';

class TableRepository implements ITableRepository {
  final TableApi api;
  TableRepository(this.api);

  @override
  Future<DiningTable> create({String? id, required String code, required int capacity, required String status}) async {
    final m = await api.create(id: id, code: code, capacity: capacity, status: status);
    final returnedId = (m['id'] ?? m['id_uuid'] ?? m['uuid']) as String;
    final returnedCode = (m['code'] ?? m['number'])?.toString() ?? '';
    return DiningTable(id: returnedId, code: returnedCode, capacity: (m['capacity'] as num).toInt(), status: m['status'] as String);
  }

  @override
  Future<void> delete(String id) async {
    await api.delete(id);
  }

  @override
  Future<List<DiningTable>> getAll() async {
    final list = await api.getAll();
    return list.map((m) {
      final id = (m['id'] ?? m['id_uuid'] ?? m['uuid']) as String;
      final code = (m['code'] ?? m['number'])?.toString() ?? '';
      return DiningTable(id: id, code: code, capacity: (m['capacity'] as num).toInt(), status: (m['status'] as String));
    }).toList();
  }

  @override
  Future<DiningTable> update({required String id, required String code, required int capacity, required String status}) async {
    final m = await api.update(id: id, code: code, capacity: capacity, status: status);
    final returnedId = (m['id'] ?? m['id_uuid'] ?? m['uuid']) as String;
    final returnedCode = (m['code'] ?? m['number'])?.toString() ?? '';
    return DiningTable(id: returnedId, code: returnedCode, capacity: (m['capacity'] as num).toInt(), status: m['status'] as String);
  }
}
