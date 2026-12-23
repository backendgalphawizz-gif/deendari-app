// model/coin_history_model.dart

class CoinHistory {
  final int id;
  final String activityType;
  final int referenceId;
  final int points;
  final String createdAt;

  CoinHistory({
    required this.id,
    required this.activityType,
    required this.referenceId,
    required this.points,
    required this.createdAt,
  });

  factory CoinHistory.fromJson(Map<String, dynamic> json) {
    return CoinHistory(
      id: json['id'],
      activityType: json['activity_type'] ?? '',
      referenceId: json['reference_id'],
      points: json['points'],
      createdAt: json['created_at'],
    );
  }
}
