class MembershipModel {
  // ── Trust Details ─────────────────────────────────────────────────────────
  final int trustId;
  final String? trustCode;
  final String? name;
  final String? displayName;
  final String? imageUrl;
  final String? city;
  final String? state;
  final String? address;
  final double? monthlyFee;
  final String? planType;
  final int? subscriptionStatus;

  // ── Membership Details ────────────────────────────────────────────────────
  final String? membershipStatus;
  final String? requestedAt;
  final String? approvedAt;
  final String? trustMemberNo;
  final String? feeType;
  final String? ownershipType;
  final String? fullName;
  final String? phone;
  final String? areaName;
  final String? memberCity;
  final String? memberState;
  final String? pinCode;

  // ── Members ───────────────────────────────────────────────────────────────
  final int totalMembers;
  final MemberPerson? primaryMember;
  final List<MemberPerson> familyMembers;

  // ── Payment Details ───────────────────────────────────────────────────────
  final String? paymentFeeType;
  final double? monthlyContribution;
  final int? monthsCount;
  final double? totalAmountPaid;
  final double? totalAmountDue;
  final double? balanceAmount;
  final double? lifetimeContributions;
  final String? includesPendingFrom;
  final String? includesPendingTo;
  final List<DueMonth> dueMonths;
  final bool canPayNow;
  final bool customAmountAllowed;
  final double? nextSuggestedAmount;

  // ── Payment History ───────────────────────────────────────────────────────
  final List<dynamic> paymentHistory;

  MembershipModel({
    required this.trustId,
    this.trustCode,
    this.name,
    this.displayName,
    this.imageUrl,
    this.city,
    this.state,
    this.address,
    this.monthlyFee,
    this.planType,
    this.subscriptionStatus,
    this.membershipStatus,
    this.requestedAt,
    this.approvedAt,
    this.trustMemberNo,
    this.feeType,
    this.ownershipType,
    this.fullName,
    this.phone,
    this.areaName,
    this.memberCity,
    this.memberState,
    this.pinCode,
    this.totalMembers = 0,
    this.primaryMember,
    this.familyMembers = const [],
    this.paymentFeeType,
    this.monthlyContribution,
    this.monthsCount,
    this.totalAmountPaid,
    this.totalAmountDue,
    this.balanceAmount,
    this.lifetimeContributions,
    this.includesPendingFrom,
    this.includesPendingTo,
    this.dueMonths = const [],
    this.canPayNow = false,
    this.customAmountAllowed = false,
    this.nextSuggestedAmount,
    this.paymentHistory = const [],
  });

  factory MembershipModel.fromJson(Map<String, dynamic> json) {
    final trust = json['trust_details'] as Map<String, dynamic>? ?? {};
    final membership =
        json['membership_details'] as Map<String, dynamic>? ?? {};
    final members = json['members'] as Map<String, dynamic>? ?? {};
    final payment = json['payment_details'] as Map<String, dynamic>? ?? {};
    final history = json['payment_history'] as List? ?? [];

    // Primary member
    MemberPerson? primary;
    if (members['primary_member'] != null) {
      primary = MemberPerson.fromJson(
          members['primary_member'] as Map<String, dynamic>);
    }

    // Family members
    final family = (members['family_members'] as List? ?? [])
        .map((e) => MemberPerson.fromJson(e as Map<String, dynamic>))
        .toList();

    // Due months
    final dues = (payment['due_months'] as List? ?? [])
        .map((e) => DueMonth.fromJson(e as Map<String, dynamic>))
        .toList();

    return MembershipModel(
      // Trust
      trustId: trust['id'] ?? 0,
      trustCode: trust['trust_id'],
      name: trust['name'],
      displayName: trust['display_name'],
      imageUrl: trust['image_url'],
      city: trust['city'],
      state: trust['state'],
      address: trust['address'],
      monthlyFee: (trust['monthly_fee'] as num?)?.toDouble(),
      planType: trust['plan_type'],
      subscriptionStatus: trust['subscription_status'],
      // Membership
      membershipStatus: membership['status'],
      requestedAt: membership['requested_at'],
      approvedAt: membership['approved_at'],
      trustMemberNo: membership['trust_member_no'],
      feeType: membership['fee_type'],
      ownershipType: membership['ownership_type'],
      fullName: membership['full_name'],
      phone: membership['phone'],
      areaName: membership['area_name'],
      memberCity: membership['city'],
      memberState: membership['state'],
      pinCode: membership['pin_code'],
      // Members
      totalMembers: members['total_members'] ?? 0,
      primaryMember: primary,
      familyMembers: family,
      // Payment
      paymentFeeType: payment['fee_type'],
      monthlyContribution:
          (payment['monthly_contribution'] as num?)?.toDouble(),
      monthsCount: payment['months_count'],
      totalAmountPaid: (payment['total_amount_paid'] as num?)?.toDouble(),
      totalAmountDue: (payment['total_amount_due'] as num?)?.toDouble(),
      balanceAmount: (payment['balance_amount'] as num?)?.toDouble(),
      lifetimeContributions:
          (payment['lifetime_contributions'] as num?)?.toDouble(),
      includesPendingFrom: payment['includes_pending_from'],
      includesPendingTo: payment['includes_pending_to'],
      dueMonths: dues,
      canPayNow: payment['can_pay_now'] ?? false,
      customAmountAllowed: payment['custom_amount_allowed'] ?? false,
      nextSuggestedAmount:
          (payment['next_suggested_amount'] as num?)?.toDouble(),
      paymentHistory: history,
    );
  }
}

// ── Member Person ─────────────────────────────────────────────────────────────
class MemberPerson {
  final int id;
  final String? name;
  final String? gender;
  final int? age;
  final String? relation;
  final int? relationId;
  final String? phone;
  final String? dob;
  final String? photo;
  final String? areaName;
  final String? pinCode;
  final String? city;
  final String? district;
  final String? state;
  final String? profileType;
  final String? education;
  final String? docName;
  final String? ownershipType;
  final String? docFileFront;
  final String? docFileBack;

  MemberPerson({
    required this.id,
    this.name,
    this.gender,
    this.age,
    this.relation,
    this.relationId,
    this.phone,
    this.dob,
    this.photo,
    this.areaName,
    this.pinCode,
    this.city,
    this.district,
    this.state,
    this.profileType,
    this.education,
    this.docName,
    this.ownershipType,
    this.docFileFront,
    this.docFileBack,
  });

  factory MemberPerson.fromJson(Map<String, dynamic> json) {
    // Check if photo comes relative, prepend base url
    String? photoUrl = json['photo'] ?? json['pro_pic'];
    if (photoUrl != null &&
        !photoUrl.startsWith('http') &&
        photoUrl.isNotEmpty) {
      photoUrl = 'https://deendarinfo.com/$photoUrl';
    }

    String? docFront;
    String? docBack;
    final rawDoc = json['document_file'];
    if (rawDoc != null) {
      List<String> urls = [];
      if (rawDoc is List) {
        urls = rawDoc
            .map((e) {
              final s = e.toString();
              return s.startsWith('http') ? s : 'https://deendarinfo.com/$s';
            })
            .where((s) => s.isNotEmpty)
            .toList();
      } else if (rawDoc is String && rawDoc.isNotEmpty) {
        urls = [
          rawDoc.startsWith('http') ? rawDoc : 'https://deendarinfo.com/$rawDoc'
        ];
      }
      if (urls.isNotEmpty) docFront = urls[0];
      if (urls.length > 1) docBack = urls[1];
    }

    return MemberPerson(
      id: json['id'] ?? 0,
      name: json['name'] ?? json['full_name'],
      gender: json['gender'],
      age: json['age'],
      relation: json['relation'] ?? json['relation_with_user'],
      relationId: json['relation_id'],
      phone: json['phone'],
      dob: json['dob'],
      photo: photoUrl,
      areaName: json['area_name'],
      pinCode: json['pin_code'],
      city: json['city'],
      district: json['district'],
      state: json['state'],
      profileType: json['profile_type'],
      education: json['education'],
      docName: json['document_name'],
      ownershipType: json['ownership_type'],
      docFileFront: docFront,
      docFileBack: docBack,
    );
  }
}

// ── Due Month ─────────────────────────────────────────────────────────────────
class DueMonth {
  final String? month;
  final String? year;
  final String? label;

  DueMonth({this.month, this.year, this.label});

  factory DueMonth.fromJson(Map<String, dynamic> json) {
    return DueMonth(
      month: json['month'],
      year: json['year'],
      label: json['label'],
    );
  }
}
