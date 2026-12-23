// membership_model.dart
// Covers full API response from /api/trust/my

class MyTrustsResponse {
  final bool status;
  final String message;
  final MyTrustsData data;

  MyTrustsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory MyTrustsResponse.fromJson(Map<String, dynamic> json) {
    return MyTrustsResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: MyTrustsData.fromJson(json['data'] ?? {}),
    );
  }
}

class MyTrustsData {
  final int userId;
  final String phone;
  final int? primaryTrustId;
  final List<TrustModel> trusts;

  MyTrustsData({
    required this.userId,
    required this.phone,
    this.primaryTrustId,
    required this.trusts,
  });

  factory MyTrustsData.fromJson(Map<String, dynamic> json) {
    return MyTrustsData(
      userId: json['user_id'] ?? 0,
      phone: json['phone'] ?? '',
      primaryTrustId: json['primary_trust_id'],
      trusts: (json['trusts'] as List<dynamic>? ?? [])
          .map((e) => TrustModel.fromJson(e))
          .toList(),
    );
  }
}

class TrustModel {
  final int id;
  final String trustId;
  final String name;
  final String originalName;
  final String displayName;
  final String? imageUrl;
  final bool isPrimary;
  final String? locationText;
  final double? distanceKm;
  final String? distanceText;
  final TrustLocation location;
  final TrustMembership membership;
  final int linkedMembersCount;
  final List<LinkedMember> linkedMembers;
  final List<PrayerTime> prayerTimes;
  final PaymentSummary paymentSummary;
  final List<String> trustTypes;

  TrustModel({
    required this.id,
    required this.trustId,
    required this.name,
    required this.originalName,
    required this.displayName,
    this.imageUrl,
    required this.isPrimary,
    this.locationText,
    this.distanceKm,
    this.distanceText,
    required this.location,
    required this.membership,
    required this.linkedMembersCount,
    required this.linkedMembers,
    required this.prayerTimes,
    required this.paymentSummary,
    required this.trustTypes,
  });

  factory TrustModel.fromJson(Map<String, dynamic> json) {
    return TrustModel(
      id: json['id'] ?? 0,
      trustId: json['trust_id'] ?? '',
      name: json['name'] ?? '',
      originalName: json['original_name'] ?? '',
      displayName: json['display_name'] ?? json['name'] ?? '',
      imageUrl: json['image_url'],
      isPrimary: json['is_primary'] ?? false,
      locationText: json['location_text'],
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      distanceText: json['distance_text'],
      location: TrustLocation.fromJson(json['location'] ?? {}),
      membership: TrustMembership.fromJson(json['membership'] ?? {}),
      linkedMembersCount: json['linked_members_count'] ?? 0,
      linkedMembers: (json['linked_members'] as List<dynamic>? ?? [])
          .map((e) => LinkedMember.fromJson(e))
          .toList(),
      prayerTimes: (json['prayer_times'] as List<dynamic>? ?? [])
          .map((e) => PrayerTime.fromJson(e))
          .toList(),
      paymentSummary: PaymentSummary.fromJson(json['payment_summary'] ?? {}),
      trustTypes: List<String>.from(json['trust_types'] ?? []),
    );
  }

  // Helper: get prayer time by title
  PrayerTime? getPrayerTime(String title) {
    try {
      return prayerTimes.firstWhere(
        (p) => p.title.toLowerCase() == title.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }
}

class TrustLocation {
  final String? address;
  final String? city;
  final String? district;
  final String? state;
  final String? pincode;
  final double? latitude;
  final double? longitude;

  TrustLocation({
    this.address,
    this.city,
    this.district,
    this.state,
    this.pincode,
    this.latitude,
    this.longitude,
  });

  factory TrustLocation.fromJson(Map<String, dynamic> json) {
    return TrustLocation(
      address: json['address'],
      city: json['city'],
      district: json['district'],
      state: json['state'],
      pincode: json['pincode'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }
}

class TrustMembership {
  final String status;
  final String? requestedAt;
  final String? approvedAt;
  final String? trustMemberNo;
  final String? feeType;
  final String? ownershipType;

  TrustMembership({
    required this.status,
    this.requestedAt,
    this.approvedAt,
    this.trustMemberNo,
    this.feeType,
    this.ownershipType,
  });

  factory TrustMembership.fromJson(Map<String, dynamic> json) {
    return TrustMembership(
      status: json['status'] ?? '',
      requestedAt: json['requested_at'],
      approvedAt: json['approved_at'],
      trustMemberNo: json['trust_member_no'],
      feeType: json['fee_type'],
      ownershipType: json['ownership_type'],
    );
  }
}

class LinkedMember {
  final int id;
  final String? name;
  final int? age;
  final String? gender;
  final String? relation;
  final String? photo;

  LinkedMember({
    required this.id,
    this.name,
    this.age,
    this.gender,
    this.relation,
    this.photo,
  });

  factory LinkedMember.fromJson(Map<String, dynamic> json) {
    return LinkedMember(
      id: json['id'] ?? 0,
      name: json['name'],
      age: json['age'],
      gender: json['gender'],
      relation: json['relation'],
      photo: json['photo'],
    );
  }

  String get displayName => name ?? 'Unknown';
  String get displayAge => age != null ? '$age yrs' : '--';
  String get displayGender => gender ?? '--';
  String get displayRelation => relation ?? '--';
}

class PrayerTime {
  final String title;
  final String? azaan;
  final String? jamaat;
  final String? akhiri;
  final String? time; // ← ADD THIS for Sadik, Ishraq, Sahari, Iftari

  PrayerTime({
    required this.title,
    this.azaan,
    this.jamaat,
    this.akhiri,
    this.time, // ← ADD THIS
  });

  factory PrayerTime.fromJson(Map<String, dynamic> json) {
    return PrayerTime(
      title: json['title'] ?? '',
      azaan: json['azaan'],
      jamaat: json['jamaat'],
      akhiri: json['akhiri'],
      time: json['time'], // ← ADD THIS
    );
  }

  // Helper: does this prayer use single-time format?
  bool get isSingleTime => time != null;
}

class PaymentSummary {
  final double monthlyFee;
  final int monthsCount;
  final double totalDue;
  final double totalPaid;
  final double dueAmount;
  final String totalPaidText;
  final String dueAmountText;

  PaymentSummary({
    required this.monthlyFee,
    required this.monthsCount,
    required this.totalDue,
    required this.totalPaid,
    required this.dueAmount,
    required this.totalPaidText,
    required this.dueAmountText,
  });

  factory PaymentSummary.fromJson(Map<String, dynamic> json) {
    return PaymentSummary(
      monthlyFee: (json['monthly_fee'] as num?)?.toDouble() ?? 0,
      monthsCount: json['months_count'] ?? 0,
      totalDue: (json['total_due'] as num?)?.toDouble() ?? 0,
      totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0,
      dueAmount: (json['due_amount'] as num?)?.toDouble() ?? 0,
      totalPaidText: json['total_paid_text'] ?? '₹0',
      dueAmountText: json['due_amount_text'] ?? '₹0',
    );
  }
}
