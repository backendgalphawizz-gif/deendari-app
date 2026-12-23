import 'package:deenverse/util/app_data.dart' as appData;

class PaymentDetails {
  final double? amount;
  final double? totalDue;
  final String? feeType;
  final String? month;
  final String? year;
  final String? status;
  final String? nextPaymentDate;

  PaymentDetails({
    this.amount,
    this.totalDue,
    this.feeType,
    this.month,
    this.year,
    this.status,
    this.nextPaymentDate,
  });

  factory PaymentDetails.fromJson(Map<String, dynamic> json) {
    return PaymentDetails(
      amount: double.tryParse(json['amount']?.toString() ?? ''),
      totalDue: (json['total_due'] as num?)?.toDouble(),
      feeType: json['fee_type'],
      month: json['month'],
      year: json['year'],
      status: json['status'],
      nextPaymentDate: json['next_payment_date'],
    );
  }
}

class MosqueModel {
  final int id;
  final dynamic name;
  final dynamic address;
  final dynamic city;
  final dynamic latitude;
  final dynamic longitude;
  final dynamic phone;
  final dynamic imageUrl;
  final dynamic image_full_url;
  final dynamic description;
  final dynamic isRequested;
  final dynamic isMember;
  final String? distance;

  static String? resolveImageUrl(dynamic rawUrl) {
    if (rawUrl == null) return null;
    final String trimmed = rawUrl.toString().trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final String base = appData.imageUrl;

    String path = trimmed;
    if (!path.startsWith('/')) path = '/$path';

    if (path.startsWith('/storage')) return '$base$path';
    if (path.startsWith('/public')) return '$base$path';
    if (path.startsWith('/assets')) return '$base/public$path';
    if (trimmed.startsWith('storage')) return '$base/$trimmed';
    if (trimmed.startsWith('public')) return '$base/$trimmed';

    return '$base/public$path';
  }

  // ── Extra trust fields ────────────────────────────────────────────────────
  final String? trustId;
  final dynamic nextPaymentDate;
  final double? monthlyFee;
  final String? displayName;
  final String? pincode;
  final String? state;
  final String? registrationNo;
  final String? trustEmail;
  final String? trustCertificate;
  final String? letterHead;
  final String? lightBill;
  final String? panCard;
  final int? approvalStatus;
  final int? subscriptionStatus;

  // ── Root data fields ──────────────────────────────────────────────────────
  final bool? isRequest;
  final bool? isApproved;
  final bool? isRejected;
  final String? rejectionReason;

  // ── List API fields (trust_names, display_names, donation_types) ──────────
  final List<String> trustNames; // e.g. ["Masjid", "Madarsa"]
  final List<String> displayNames; // e.g. ["Jama Masjid", "Jama Madarsa"]
  final List<String> donationTypes; // e.g. ["Zakat", "Sadka"]

  // ── Detail API fields ─────────────────────────────────────────────────────
  final List<String> donationCategoryNames;
  final PaymentDetails? paymentDetails;

  // ── Fajr ──────────────────────────────────────────────────────────────────
  final String? fajrAzaan;
  final String? fajrJamaat;
  final String? fajrAkhiri;

  // ── Dhuhr ─────────────────────────────────────────────────────────────────
  final String? dhuhrAzaan;
  final String? dhuhrJamaat;
  final String? dhuhrAkhiri;

  // ── Asr ───────────────────────────────────────────────────────────────────
  final String? asrAzaan;
  final String? asrJamaat;
  final String? asrAkhiri;

  // ── Maghrib ───────────────────────────────────────────────────────────────
  final String? maghribAzaan;
  final String? maghribJamaat;
  final String? maghribAkhiri;

  // ── Isha ──────────────────────────────────────────────────────────────────
  final String? ishaAzaan;
  final String? ishaJamaat;
  final String? ishaAkhiri;

  // ── Jummah ────────────────────────────────────────────────────────────────
  final String? jummahAzaan;
  final String? jummahJamaat;
  final String? jummahAkhiri;

  // ── Special timings ───────────────────────────────────────────────────────
  final String? sadik;
  final String? ishraq;
  final String? sahari;
  final String? iftari;

  MosqueModel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.imageUrl,
    required this.image_full_url,
    required this.description,
    this.distance,
    this.isRequested,
    this.isMember,
    this.trustId,
    this.nextPaymentDate,
    this.monthlyFee,
    this.displayName,
    this.pincode,
    this.state,
    this.registrationNo,
    this.trustEmail,
    this.trustCertificate,
    this.letterHead,
    this.lightBill,
    this.panCard,
    this.approvalStatus,
    this.subscriptionStatus,
    this.isRequest,
    this.isApproved,
    this.isRejected,
    this.rejectionReason,
    this.trustNames = const [],
    this.displayNames = const [],
    this.donationTypes = const [],
    this.donationCategoryNames = const [],
    this.paymentDetails,
    this.fajrAzaan,
    this.fajrJamaat,
    this.fajrAkhiri,
    this.dhuhrAzaan,
    this.dhuhrJamaat,
    this.dhuhrAkhiri,
    this.asrAzaan,
    this.asrJamaat,
    this.asrAkhiri,
    this.maghribAzaan,
    this.maghribJamaat,
    this.maghribAkhiri,
    this.ishaAzaan,
    this.ishaJamaat,
    this.ishaAkhiri,
    this.jummahAzaan,
    this.jummahJamaat,
    this.jummahAkhiri,
    this.sadik,
    this.ishraq,
    this.sahari,
    this.iftari,
  });

  factory MosqueModel.fromJson(Map<String, dynamic> json) {
    // Detail API → data lives inside 'trust' key
    // List API  → data is the json itself
    final bool isDetailApi = json.containsKey('trust');
    final Map<String, dynamic> data =
        isDetailApi ? json['trust'] as Map<String, dynamic> : json;

    // ── Parse list-API arrays (present in both list and detail via 'data') ──
    List<String> parseTrustNames() {
      final raw = data['trust_names'];
      if (raw is List) return List<String>.from(raw.map((e) => e.toString()));
      return const [];
    }

    List<String> parseDisplayNames() {
      final raw = data['display_names'];
      if (raw is List) return List<String>.from(raw.map((e) => e.toString()));
      return const [];
    }

    List<String> parseDonationTypes() {
      final raw = data['donation_types'];
      if (raw is List) return List<String>.from(raw.map((e) => e.toString()));
      return const [];
    }

    return MosqueModel(
      id: data['id'] as int,
      name: data['name'],
      address: data['address'],
      city: data['city'],
      latitude: data['latitude'],
      longitude: data['longitude'],
      phone: data['phone'],
      image_full_url: data['image_full_url'],
      imageUrl: resolveImageUrl(
          data['image_url'] ?? data['image'] ?? data['imageUrl']),
      description: data['description'],
      isRequested: data['is_requested'],
      isMember: data['is_member'],
      distance: data['distance']?.toString(),

      // ── Trust fields ──────────────────────────────────────────────────
      trustId: data['trust_id'],
      monthlyFee: double.tryParse(data['monthly_fee']?.toString() ?? ''),
      displayName: data['display_name'],
      pincode: data['pincode'],
      state: data['state'],
      registrationNo: data['registration_no'],
      trustEmail: data['trust_email'],
      trustCertificate: data['trust_certificate'],
      letterHead: data['letter_head'],
      lightBill: data['light_bill'],
      panCard: data['pan_card'],
      approvalStatus: data['approval_status'] as int?,
      subscriptionStatus: data['subscription_status'] as int?,

      // ── Root-only fields (detail API) ─────────────────────────────────
      isRequest: json['is_request'],
      isApproved: json['is_approved'],
      isRejected: json['is_rejected'] == true || json['is_rejected'] == 1,
      rejectionReason: json['rejection_reason']?.toString(),

      // ── List-API array fields (parsed from 'data') ────────────────────
      trustNames: parseTrustNames(),
      displayNames: parseDisplayNames(),
      donationTypes: parseDonationTypes(),

      // ── Detail-API specific fields ────────────────────────────────────
      donationCategoryNames: json['donation_category_names'] is List
          ? List<String>.from((json['donation_category_names'] as List)
              .map((e) => e.toString()))
          : const [],
      paymentDetails: json['payment_details'] != null
          ? PaymentDetails.fromJson(
              json['payment_details'] as Map<String, dynamic>)
          : null,

      // ── next_payment_date: prefer payment_details, fallback to trust ──
      nextPaymentDate: json['payment_details']?['next_payment_date'] ??
          data['next_payment_date'],

      // ── Prayer timings ────────────────────────────────────────────────
      fajrAzaan: data['Fajr_azaan'],
      fajrJamaat: data['Fajr_jamaat'],
      fajrAkhiri: data['Fajr_akhiri'],
      dhuhrAzaan: data['Dhuhr_azaan'],
      dhuhrJamaat: data['Dhuhr_jamaat'],
      dhuhrAkhiri: data['Dhuhr_akhiri'],
      asrAzaan: data['Asr_azaan'],
      asrJamaat: data['Asr_jamaat'],
      asrAkhiri: data['Asr_akhiri'],
      maghribAzaan: data['Maghrib_azaan'],
      maghribJamaat: data['Maghrib_jamaat'],
      maghribAkhiri: data['Maghrib_akhiri'],
      ishaAzaan: data['Isha_azaan'],
      ishaJamaat: data['Isha_jamaat'],
      ishaAkhiri: data['Isha_akhiri'],
      jummahAzaan: data['Jummah_azaan'],
      jummahJamaat: data['Jummah_jamaat'],
      jummahAkhiri: data['Jummah_akhiri'],
      sadik: data['Sadik'],
      ishraq: data['Ishraq'],
      sahari: data['Sahari'],
      iftari: data['Iftari'],
    );
  }

  // ── Backward-compatible getters ───────────────────────────────────────────
  String? get fajrTime => fajrAzaan;
  String? get dhuhrTime => dhuhrAzaan;
  String? get asrTime => asrAzaan;
  String? get maghribTime => maghribAzaan;
  String? get ishaTime => ishaAzaan;

  /// Returns all searchable text joined — used for client-side filtering.
  String get searchableText {
    final parts = <String>[
      name?.toString() ?? '',
      address?.toString() ?? '',
      city?.toString() ?? '',
      description?.toString() ?? '',
      ...trustNames,
      ...displayNames,
      ...donationTypes,
    ];
    return parts.join(' ').toLowerCase();
  }

  /// Returns true if this mosque matches the given filters.
  bool matchesFilters({
    String searchQuery = '',
    String? cityFilter,
    String? trustNameFilter, // e.g. "Masjid"
    String? donationTypeFilter, // e.g. "Zakat"
  }) {
    // Text search across name, city, address, trust_names, display_names, donation_types
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase().trim();
      if (!searchableText.contains(q)) return false;
    }

    // City filter
    if (cityFilter != null && cityFilter.isNotEmpty) {
      final c = city?.toString().toLowerCase() ?? '';
      if (!c.contains(cityFilter.toLowerCase())) return false;
    }

    // Trust name filter (matches any entry in trustNames)
    if (trustNameFilter != null && trustNameFilter.isNotEmpty) {
      final filterLower = trustNameFilter.toLowerCase();
      final matched = trustNames.any((t) => t.toLowerCase() == filterLower);
      if (!matched) return false;
    }

    // Donation type filter (matches any entry in donationTypes)
    if (donationTypeFilter != null && donationTypeFilter.isNotEmpty) {
      final filterLower = donationTypeFilter.toLowerCase();
      final matched = donationTypes.any((d) => d.toLowerCase() == filterLower);
      if (!matched) return false;
    }

    return true;
  }
}
