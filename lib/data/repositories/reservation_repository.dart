import 'package:restaurant_app/data/api/reservation_api.dart';
import 'package:restaurant_app/domain/entities/reservation.dart';
import 'package:restaurant_app/domain/repositories/i_reservation_repository.dart';

class ReservationRepository implements IReservationRepository {
  final ReservationApi api;
  ReservationRepository(this.api);

  Reservation _fromMap(Map<String, dynamic> m) => Reservation(
        id: (m['id'] ?? m['id_uuid'] ?? m['uuid']) as String,
        tableId: (m['table_id'] ?? m['tableId']) as String,
        customerName: (m['customer_name'] ?? m['name'] ?? m['customerName'] ?? '') as String,
        reservedAt: DateTime.tryParse((m['reserved_at'] ?? m['datetime'] ?? m['date']) as String? ?? '') ?? DateTime.now(),
        partySize: (m['party_size'] ?? m['size'] ?? m['partySize'] ?? 0) is int
            ? (m['party_size'] ?? m['size'] ?? m['partySize'] ?? 0) as int
            : ((m['party_size'] ?? m['size'] ?? m['partySize'] ?? 0) as num).toInt(),
        status: (m['status'] ?? 'reserved') as String,
      );

  @override
  Future<Reservation> create({required String tableId, required String customerName, required DateTime reservedAt, required int partySize, required String status}) async {
    final m = await api.create(
      tableId: tableId,
      customerName: customerName,
      reservedAtIso: reservedAt.toIso8601String(),
      partySize: partySize,
      status: status,
    );
    return _fromMap(m);
  }

  @override
  Future<void> delete(String id) async {
    await api.delete(id);
  }

  @override
  Future<List<Reservation>> getByTable(String tableId) async {
    final list = await api.getByTable(tableId);
    return list.map(_fromMap).toList();
  }

  @override
  Future<Reservation> update({required String id, required String tableId, required String customerName, required DateTime reservedAt, required int partySize, required String status}) async {
    final m = await api.update(
      id: id,
      tableId: tableId,
      customerName: customerName,
      reservedAtIso: reservedAt.toIso8601String(),
      partySize: partySize,
      status: status,
    );
    return _fromMap(m);
  }
}
