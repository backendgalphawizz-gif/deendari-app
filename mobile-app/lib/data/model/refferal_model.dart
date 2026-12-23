class CoinHistoryModel {
  final dynamic referrerName;
  final dynamic refereeName;
  final dynamic referrerEmail;
  final dynamic date;

  CoinHistoryModel({
    required this.referrerName,
    required this.refereeName,
    required this.referrerEmail,
    required this.date,
  });

  factory CoinHistoryModel.fromJson(Map<String, dynamic> json) {
    return CoinHistoryModel(
      referrerName: json['referrer']['full_name'] ?? '',
      referrerEmail: json['referee']['email'] ?? '',
      refereeName: json['referee']['full_name'] ?? '',
      date: json['date'] ?? '',
    );
  }
}
