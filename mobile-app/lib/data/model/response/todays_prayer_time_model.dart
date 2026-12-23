class PrayerTimeModel {
  bool? status;
  String? message;
  PrayerTimeData? data;

  PrayerTimeModel({this.status, this.message, this.data});

  PrayerTimeModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? PrayerTimeData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class MasjidTiming {
  final int id;
  final String trustId;
  final String name;
  final String displayName;
  final String city;
  final String state;
  final String address;
  final bool isFavourite;
  final Map<String, String> prayerTimings;
  final int showPrayerTime; // 0 = hide, 1 = show

  MasjidTiming({
    required this.id,
    required this.trustId,
    required this.name,
    required this.displayName,
    required this.city,
    required this.state,
    required this.address,
    required this.isFavourite,
    required this.prayerTimings,
    this.showPrayerTime = 1,
  });

  factory MasjidTiming.fromJson(Map<String, dynamic> json) {
    final timings = <String, String>{};
    if (json['prayer_timings'] is Map) {
      final m = Map<String, dynamic>.from(json['prayer_timings']);
      m.forEach((key, value) {
        timings[key.toString()] = value?.toString() ?? '';
      });
    }

    return MasjidTiming(
      id: json['id'] ?? 0,
      trustId: json['trust_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      isFavourite: json['is_favourite'] == true || json['is_favourite'] == 1,
      prayerTimings: timings,
      showPrayerTime: json['show_prayer_time'] == true
          ? 1
          : (json['show_prayer_time'] is int
              ? (json['show_prayer_time'] as int)
              : 1),
    );
  }
}

class PrayerTimeData {
  String? date;
  bool? isJumma;
  String? imsak;
  String? fajrStart;
  String? sunrise;
  String? zuhrStart;
  String? asrStart;
  String? maghribStart;
  String? ishaStart;
  List<MasjidTiming>? favouriteMasjidTimings;
  List<MasjidTiming>? membershipMasjidTimings;

  PrayerTimeData(
      {this.date,
      this.isJumma,
      this.imsak,
      this.fajrStart,
      this.sunrise,
      this.zuhrStart,
      this.asrStart,
      this.maghribStart,
      this.ishaStart,
      this.favouriteMasjidTimings,
      this.membershipMasjidTimings});

  PrayerTimeData.fromJson(Map<String, dynamic> json) {
    date = json['date'];
    isJumma = json['is_jumma'];
    imsak = json['imsak'];
    fajrStart = json['fajr_start'];
    sunrise = json['sunrise'];
    zuhrStart = json['zuhr_start'];
    asrStart = json['asr_start'];
    maghribStart = json['maghrib_start'];
    ishaStart = json['isha_start'];

    // API returns favourite_masjid_timings as a single Map object (not a list)
    final favRaw = json['favourite_masjid_timings'];
    if (favRaw is Map<String, dynamic>) {
      favouriteMasjidTimings = [MasjidTiming.fromJson(favRaw)];
    } else if (favRaw is List) {
      favouriteMasjidTimings = favRaw
          .map((e) => MasjidTiming.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // API returns membership_masjid_timings as a List (but guard for single Map too)
    final memRaw = json['membership_masjid_timings'];
    if (memRaw is List) {
      membershipMasjidTimings = memRaw
          .map((e) => MasjidTiming.fromJson(e as Map<String, dynamic>))
          .toList();
    } else if (memRaw is Map<String, dynamic>) {
      membershipMasjidTimings = [MasjidTiming.fromJson(memRaw)];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['date'] = date;
    data['is_jumma'] = isJumma;
    data['imsak'] = imsak;
    data['fajr_start'] = fajrStart;
    data['sunrise'] = sunrise;
    data['zuhr_start'] = zuhrStart;
    data['asr_start'] = asrStart;
    data['maghrib_start'] = maghribStart;
    data['isha_start'] = ishaStart;
    if (favouriteMasjidTimings != null) {
      data['favourite_masjid_timings'] =
          favouriteMasjidTimings!.map((e) => e.toJson()).toList();
    }
    if (membershipMasjidTimings != null) {
      data['membership_masjid_timings'] =
          membershipMasjidTimings!.map((e) => e.toJson()).toList();
    }
    return data;
  }
}

extension MasjidTimingExt on MasjidTiming {
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trust_id': trustId,
      'name': name,
      'display_name': displayName,
      'city': city,
      'state': state,
      'address': address,
      'is_favourite': isFavourite,
      'prayer_timings': prayerTimings,
      'show_prayer_time': showPrayerTime,
    };
  }
}
