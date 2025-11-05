class StockAnalysis {
  final String id;
  final String ingredientId;
  final String analysisType;
  final DateTime analysisDate;
  final int? predictedDaysUntilStockout;
  final double? recommendedReorderQuantity;
  final double confidenceLevel;
  final Map<String, dynamic> factors;
  final String insights;
  final bool isAlert;
  final String alertPriority;
  final DateTime createdAt;

  StockAnalysis({
    required this.id,
    required this.ingredientId,
    required this.analysisType,
    required this.analysisDate,
    this.predictedDaysUntilStockout,
    this.recommendedReorderQuantity,
    required this.confidenceLevel,
    required this.factors,
    required this.insights,
    required this.isAlert,
    required this.alertPriority,
    required this.createdAt,
  });

  factory StockAnalysis.fromJson(Map<String, dynamic> json) {
    return StockAnalysis(
      id: json['id'] ?? '',
      ingredientId: json['ingredient_id'] ?? '',
      analysisType: json['analysis_type'] ?? '',
      analysisDate: DateTime.parse(json['analysis_date']),
      predictedDaysUntilStockout: json['predicted_days_until_stockout'],
      recommendedReorderQuantity: json['recommended_reorder_quantity']?.toDouble(),
      confidenceLevel: (json['confidence_level'] ?? 0.0).toDouble(),
      factors: Map<String, dynamic>.from(json['factors'] ?? {}),
      insights: json['insights'] ?? '',
      isAlert: json['is_alert'] ?? false,
      alertPriority: json['alert_priority'] ?? 'baja',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}