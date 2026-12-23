// ── MemberPerson — REPLACE in membership_model.dart ──────────────────────────
//
// Correct API field mapping (from /api/family/list response):
//   id, full_name, phone, gender, relation_with_user,
//   dob, pro_pic, area_name, pin_code, city, district, state,
//   profile_type, education, document_name, ownership_type
// ─────────────────────────────────────────────────────────────────────────────
class MemberPerson {
  final int id;
  final String? name; // full_name or name
  final String? gender; // lowercase: "male"/"female"
  final int? age;
  final String? relation; // relation_with_user — lowercase: "brother"
  final String? phone;
  final String? dob; // "yyyy-MM-dd"
  final String? photo; // pro_pic
  // Address
  final String? areaName;
  final String? pinCode;
  final String? memberCity;
  final String? district;
  final String? memberState;
  // Extra fields (used for edit prefill)
  final String? profileType;
  final String? education;
  final String? docName;
  final String? ownershipType;

  MemberPerson({
    required this.id,
    this.name,
    this.gender,
    this.age,
    this.relation,
    this.phone,
    this.dob,
    this.photo,
    this.areaName,
    this.pinCode,
    this.memberCity,
    this.district,
    this.memberState,
    this.profileType,
    this.education,
    this.docName,
    this.ownershipType,
  });

  factory MemberPerson.fromJson(Map<String, dynamic> json) {
    return MemberPerson(
      id: json['id'] ?? 0,
      name: json['full_name'] ?? json['name'],
      gender: json['gender'],
      age: json['age'],
      relation: json['relation_with_user'] ?? json['relation'], // ← correct key
      phone: json['phone'],
      dob: json['dob'],
      photo: json['pro_pic'] ?? json['photo'], // ← correct key
      areaName: json['area_name'],
      pinCode: json['pin_code'],
      memberCity: json['city'],
      district: json['district'],
      memberState: json['state'],
      profileType: json['profile_type'],
      education: json['education'],
      docName: json['document_name'],
      ownershipType: json['ownership_type'],
    );
  }
}
