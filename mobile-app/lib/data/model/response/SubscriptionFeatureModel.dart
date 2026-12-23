class SubscriptionFeatureModel {
  bool? status;
  String? message;
  SubFeatureData? data;

  SubscriptionFeatureModel({this.status, this.message, this.data});

  SubscriptionFeatureModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data =
        json['data'] != null ? new SubFeatureData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class SubFeatureData {
  int? course;
  int? audioQuran;
  int? hadith;
  int? islamicCalendar;
  int? dua;
  int? dhikr;
  int? nearbyMasjid;
  int? customLibrary;
  int? nearbyRestaurant;
  int? courses;

  SubFeatureData(
      {this.course,
      this.audioQuran,
      this.hadith,
      this.islamicCalendar,
      this.dua,
      this.dhikr,
      this.nearbyMasjid,
      this.customLibrary,
      this.nearbyRestaurant,
      this.courses});

  SubFeatureData.fromJson(Map<String, dynamic> json) {
    course = json['Course'];
    audioQuran = json['Audio Quran'];
    hadith = json['Hadith'];
    islamicCalendar = json['Islamic Calendar'];
    dua = json['Dua'];
    dhikr = json['Dhikr'];
    nearbyMasjid = json['Nearby Masjid'];
    customLibrary = json['Custom Library'];
    nearbyRestaurant = json['Nearby Restaurant'];
    courses = json['Courses'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Course'] = this.course;
    data['Audio Quran'] = this.audioQuran;
    data['Hadith'] = this.hadith;
    data['Islamic Calendar'] = this.islamicCalendar;
    data['Dua'] = this.dua;
    data['Dhikr'] = this.dhikr;
    data['Nearby Masjid'] = this.nearbyMasjid;
    data['Custom Library'] = this.customLibrary;
    data['Nearby Restaurant'] = this.nearbyRestaurant;
    data['Courses'] = this.courses;
    return data;
  }
}
