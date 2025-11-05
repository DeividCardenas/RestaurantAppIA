import '../entities/reservation.dart';
import '../repositories/i_reservation_repository.dart';

class GetReservationsByTableUseCase {
  final IReservationRepository repository;
  GetReservationsByTableUseCase(this.repository);
  Future<List<Reservation>> call(String tableId) => repository.getByTable(tableId);
}

class CreateReservationUseCase {
  final IReservationRepository repository;
  CreateReservationUseCase(this.repository);
  Future<Reservation> call({required String tableId, required String customerName, required DateTime reservedAt, required int partySize, required String status}) =>
      repository.create(tableId: tableId, customerName: customerName, reservedAt: reservedAt, partySize: partySize, status: status);
}

class UpdateReservationUseCase {
  final IReservationRepository repository;
  UpdateReservationUseCase(this.repository);
  Future<Reservation> call({required String id, required String tableId, required String customerName, required DateTime reservedAt, required int partySize, required String status}) =>
      repository.update(id: id, tableId: tableId, customerName: customerName, reservedAt: reservedAt, partySize: partySize, status: status);
}

class DeleteReservationUseCase {
  final IReservationRepository repository;
  DeleteReservationUseCase(this.repository);
  Future<void> call(String id) => repository.delete(id);
}
