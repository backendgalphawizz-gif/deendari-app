// To parse this JSON data, do
//
//     final mosqueTimeModel = mosqueTimeModelFromJson(jsonString);

import 'dart:convert';

MosqueTimeModel mosqueTimeModelFromJson(String str) =>
    MosqueTimeModel.fromJson(json.decode(str));

String mosqueTimeModelToJson(MosqueTimeModel data) =>
    json.encode(data.toJson());

class MosqueTimeModel {
  bool? status;
  String? message;
  MosqueTime? data;

  MosqueTimeModel({
    this.status,
    this.message,
    this.data,
  });

  factory MosqueTimeModel.fromJson(Map<String, dynamic> json) =>
      MosqueTimeModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : MosqueTime.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class MosqueTime {
  DateTime? date;
  String? imsak;
  String? sunrise;
  String? fajrStart;
  String? zuhrStart;
  String? asrStart;
  String? maghribStart;
  String? ishaStart;
  bool? isJumma;

  MosqueTime({
    this.date,
    this.imsak,
    this.sunrise,
    this.fajrStart,
    this.zuhrStart,
    this.asrStart,
    this.maghribStart,
    this.ishaStart,
    this.isJumma,
  });

  factory MosqueTime.fromJson(Map<String, dynamic> json) => MosqueTime(
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        imsak: json["imsak"],
        sunrise: json["sunrise"],
        fajrStart: json["fajr_start"],
        zuhrStart: json["zuhr_start"],
        asrStart: json["asr_start"],
        maghribStart: json["maghrib_start"],
        ishaStart: json["isha_start"],
        isJumma: json["is_jumma"],
      );

  Map<String, dynamic> toJson() => {
        "date":
            "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "imsak": imsak,
        "sunrise": sunrise,
        "fajr_start": fajrStart,
        "zuhr_start": zuhrStart,
        "asr_start": asrStart,
        "maghrib_start": maghribStart,
        "isha_start": ishaStart,
        "is_jumma": isJumma,
      };
}
