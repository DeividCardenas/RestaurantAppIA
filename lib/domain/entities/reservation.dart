class Reservation {
  final String id;
  final String tableId;
  final String customerName;
  final DateTime reservedAt;
  final int partySize;
  final String status; // reserved | cancelled | completed

  Reservation({
    required this.id,
    required this.tableId,
    required this.customerName,
    required this.reservedAt,
    required this.partySize,
    required this.status,
  });
}
