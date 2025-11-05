class StockMovement {
  final String id;
  final String ingredientName;  // Changed from ingredientId to ingredientName
  final String movementType; // 'salida' | 'entrada'
  final double quantityMoved;
  final String reason;
  final String? userId;

  StockMovement({
    required this.id,
    required this.ingredientName,
    required this.movementType,
    required this.quantityMoved,
    required this.reason,
    this.userId,
  });
}
