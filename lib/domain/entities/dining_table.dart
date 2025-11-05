class DiningTable {
  final String id;
  final String code; // table identifier or number
  final int capacity;
  final String status; // available | occupied | reserved

  DiningTable({required this.id, required this.code, required this.capacity, required this.status});
}
