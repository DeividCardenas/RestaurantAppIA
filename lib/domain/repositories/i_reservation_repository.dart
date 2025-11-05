import '../entities/reservation.dart';

abstract class IReservationRepository {
  Future<List<Reservation>> getByTable(String tableId);
  Future<Reservation> create({required String tableId, required String customerName, required DateTime reservedAt, required int partySize, required String status});
  Future<Reservation> update({required String id, required String tableId, required String customerName, required DateTime reservedAt, required int partySize, required String status});
  Future<void> delete(String id);
}
