class SubscriptionModel {
  bool? status;
  String? message;
  Data? data;

  SubscriptionModel({this.status, this.message, this.data});

  SubscriptionModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  int? userId;
  int? planId;
  String? startDate;
  String? endDate;
  Null? renewedAt;
  Null? cancelledAt;
  String? status;
  String? createdAt;
  String? updatedAt;
  String? price;
  String? transactionId;
  String? paymentMethod;
  Plan? plan;
  SubPlan? subPlan;

  Data({
    this.id,
    this.userId,
    this.planId,
    this.startDate,
    this.endDate,
    this.renewedAt,
    this.cancelledAt,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.price,
    this.transactionId,
    this.paymentMethod,
    this.plan,
    this.subPlan,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    planId = json['plan_id'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    renewedAt = json['renewed_at'];
    cancelledAt = json['cancelled_at'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    price = json['price'];
    transactionId = json['transaction_id'];
    paymentMethod = json['payment_method'];
    plan = json['plan'] != null ? new Plan.fromJson(json['plan']) : null;
    subPlan = json['sub_plan'] != null
        ? new SubPlan.fromJson(json['sub_plan'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['plan_id'] = this.planId;
    data['start_date'] = this.startDate;
    data['end_date'] = this.endDate;
    data['renewed_at'] = this.renewedAt;
    data['cancelled_at'] = this.cancelledAt;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['price'] = this.price;
    data['transaction_id'] = this.transactionId;
    data['payment_method'] = this.paymentMethod;
    if (this.plan != null) {
      data['plan'] = this.plan!.toJson();
    }
    if (this.subPlan != null) {
      data['sub_plan'] = this.subPlan!.toJson();
    }
    return data;
  }
}

class Plan {
  int? id;
  String? name;
  String? price;
  int? durationInDays;
  String? description;
  String? createdAt;
  String? updatedAt;
  int? courses;
  int? audioQuran;
  int? hadith;
  int? islamicCalendar;
  int? dua;
  int? dikir;
  int? nearbyMasjid;
  int? qiblaDirection;
  int? customLibrary;
  int? quran;
  int? leaderboard;
  int? kids;
  int? familyMember;
  int? zakatCalculator;
  int? settings;
  int? prayerTiming;
  int? islamicCourses;

  Plan(
      {this.id,
      this.name,
      this.price,
      this.durationInDays,
      this.description,
      this.createdAt,
      this.updatedAt,
      this.courses,
      this.audioQuran,
      this.hadith,
      this.islamicCalendar,
      this.dua,
      this.dikir,
      this.nearbyMasjid,
      this.qiblaDirection,
      this.customLibrary,
      this.quran,
      this.leaderboard,
      this.kids,
      this.familyMember,
      this.zakatCalculator,
      this.settings,
      this.prayerTiming,
      this.islamicCourses});

  Plan.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    price = json['price'];
    durationInDays = json['duration_in_days'];
    description = json['description'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    courses = json['courses'];
    audioQuran = json['audio_quran'];
    hadith = json['hadith'];
    islamicCalendar = json['islamic_calendar'];
    dua = json['dua'];
    dikir = json['dikir'];
    nearbyMasjid = json['nearby_masjid'];
    qiblaDirection = json['qibla_direction'];
    customLibrary = json['custom_library'];
    quran = json['quran'];
    leaderboard = json['leaderboard'];
    kids = json['kids'];
    familyMember = json['family_member'];
    zakatCalculator = json['zakat_calculator'];
    settings = json['settings'];
    prayerTiming = json['prayer_timing'];
    islamicCourses = json['islamic_courses'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['price'] = this.price;
    data['duration_in_days'] = this.durationInDays;
    data['description'] = this.description;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['courses'] = this.courses;
    data['audio_quran'] = this.audioQuran;
    data['hadith'] = this.hadith;
    data['islamic_calendar'] = this.islamicCalendar;
    data['dua'] = this.dua;
    data['dikir'] = this.dikir;
    data['nearby_masjid'] = this.nearbyMasjid;
    data['qibla_direction'] = this.qiblaDirection;
    data['custom_library'] = this.customLibrary;
    data['quran'] = this.quran;
    data['leaderboard'] = this.leaderboard;
    data['kids'] = this.kids;
    data['family_member'] = this.familyMember;
    data['zakat_calculator'] = this.zakatCalculator;
    data['settings'] = this.settings;
    data['prayer_timing'] = this.prayerTiming;
    data['islamic_courses'] = this.islamicCourses;
    return data;
  }
}

class SubPlan {
  int? id;
  int? planId;
  String? name;
  String? price;
  String? discount;
  String? type;
  List<String>? itemsIncluded;

  SubPlan(
      {this.id,
      this.planId,
      this.name,
      this.price,
      this.discount,
      this.type,
      this.itemsIncluded});

  SubPlan.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    planId = json['plan_id'];
    name = json['name'];
    price = json['price'];
    discount = json['discount'];
    type = json['type'];
    itemsIncluded = json['items_included'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['plan_id'] = this.planId;
    data['name'] = this.name;
    data['price'] = this.price;
    data['discount'] = this.discount;
    data['type'] = this.type;
    data['items_included'] = this.itemsIncluded;
    return data;
  }
}
