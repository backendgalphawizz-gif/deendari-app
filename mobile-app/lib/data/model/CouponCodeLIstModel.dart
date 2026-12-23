import 'dart:convert';

CouponCodeListModel couponCodeListModelFromJson(String str) =>
    CouponCodeListModel.fromJson(json.decode(str));

String couponCodeListModelToJson(CouponCodeListModel data) =>
    json.encode(data.toJson());

class CouponCodeListModel {
  bool? status;
  String? message;
  Data? data;

  CouponCodeListModel({
    this.status,
    this.message,
    this.data,
  });

  factory CouponCodeListModel.fromJson(Map<String, dynamic> json) =>
      CouponCodeListModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  List<HaramCode>? haramCodes;
  String? referralCoupon;
  String? referralCode;

  Data({
    this.haramCodes,
    this.referralCoupon,
    this.referralCode,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        haramCodes: json["haram_codes"] == null
            ? []
            : List<HaramCode>.from(
                json["haram_codes"]!.map((x) => HaramCode.fromJson(x))),
        referralCoupon: json["referral_coupon"],
        referralCode: json["referral_code"],
      );

  Map<String, dynamic> toJson() => {
        "haram_codes": haramCodes == null
            ? []
            : List<dynamic>.from(haramCodes!.map((x) => x.toJson())),
        "referral_coupon": referralCoupon,
        "referral_code": referralCode,
      };
}

class HaramCode {
  int? id;
  String? code;
  String? name;
  String? description;
  String? statusInfo;
  int? userId;
  String? discountType;
  String? discountValue;

  HaramCode({
    this.id,
    this.code,
    this.name,
    this.description,
    this.statusInfo,
    this.userId,
    this.discountType,
    this.discountValue,
  });

  factory HaramCode.fromJson(Map<String, dynamic> json) => HaramCode(
        id: json["id"],
        code: json["code"],
        name: json["name"],
        description: json["description"],
        statusInfo: json["status_info"],
        userId: json["user_id"],
        discountType: json["discount_type"],
        discountValue: json["discount_value"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "code": code,
        "name": name,
        "description": description,
        "status_info": statusInfo,
        "user_id": userId,
        "discount_type": discountType,
        "discount_value": discountValue,
      };
}
