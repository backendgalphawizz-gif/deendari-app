class PersonalRank {
  final dynamic userId;
  final dynamic totalPoints;
  final dynamic referralPoints;
  final dynamic rank;

  PersonalRank({
    required this.userId,
    required this.totalPoints,
    required this.referralPoints,
    required this.rank,
  });

  factory PersonalRank.fromJson(Map<String, dynamic> json) {
    return PersonalRank(
      userId: json['user_id'],
      totalPoints: int.tryParse(json['total_points'].toString()) ?? 0,
      referralPoints: int.tryParse(json['referral_points'].toString()) ?? 0,
      rank: json['rank'],
    );
  }

  @override
  String toString() {
    return 'PersonalRank(userId: $userId, totalPoints: $totalPoints, referralPoints: $referralPoints, rank: $rank)';
  }
}
