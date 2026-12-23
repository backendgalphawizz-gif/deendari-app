// model/leaderboard_user.dart

class LeaderboardUser {
  final int userId;
  final String name;
  final String? profilePic;
  final int totalPoints;

  LeaderboardUser({
    required this.userId,
    required this.name,
    required this.profilePic,
    required this.totalPoints,
  });

  factory LeaderboardUser.fromJson(Map<String, dynamic> json) {
    return LeaderboardUser(
      userId: json['user_id'],
      name: json['name'],
      profilePic: json['pro_pic'],
      totalPoints: int.tryParse(json['total_points'].toString()) ?? 0,
    );
  }
}
