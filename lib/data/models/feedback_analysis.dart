class FeedbackAnalysis {
  final String id;
  final String orderId;
  final String customerFeedback;
  final double? sentimentScore;
  final String? sentimentLabel;
  final List<String> keyPhrases;
  final double analysisConfidence;
  final DateTime createdAt;

  FeedbackAnalysis({
    required this.id,
    required this.orderId,
    required this.customerFeedback,
    this.sentimentScore,
    this.sentimentLabel,
    required this.keyPhrases,
    required this.analysisConfidence,
    required this.createdAt,
  });

  factory FeedbackAnalysis.fromJson(Map<String, dynamic> json) {
    return FeedbackAnalysis(
      id: json['id'] ?? '',
      orderId: json['order_id'] ?? '',
      customerFeedback: json['customer_feedback'] ?? '',
      sentimentScore: json['sentiment_score']?.toDouble(),
      sentimentLabel: json['sentiment_label'],
      keyPhrases: List<String>.from(json['key_phrases'] ?? []),
      analysisConfidence: (json['analysis_confidence'] ?? 0.0).toDouble(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'customer_feedback': customerFeedback,
      'sentiment_score': sentimentScore,
      'sentiment_label': sentimentLabel,
      'key_phrases': keyPhrases,
      'analysis_confidence': analysisConfidence,
      'created_at': createdAt.toIso8601String(),
    };
  }
}