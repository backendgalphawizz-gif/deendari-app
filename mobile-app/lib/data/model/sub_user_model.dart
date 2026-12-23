// model/subuser_model.dart
class SubUserModel {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String city;
  final String gender;
  final String relation;
  final String fullName;

  SubUserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.city,
    required this.gender,
    required this.relation,
    required this.fullName,
  });

  factory SubUserModel.fromJson(Map<String, dynamic> json) {
    return SubUserModel(
      id: json['id'],
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      city: json['city'] ?? '',
      gender: json['gender'] ?? '',
      relation: json['relation_with_user'] ?? '',
      fullName: json['full_name'] ?? '',
    );
  }
}
