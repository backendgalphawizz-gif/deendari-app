import 'dart:async';
import 'dart:io';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:deenverse/controller/package_prayer_time_controller.dart';
import 'package:deenverse/helper/date_converter.dart';
import 'package:deenverse/util/app_constants.dart';
import 'package:deenverse/view/screens/notification/widgets/salat_waqt.dart';
import 'package:deenverse/view/screens/notification/widgets/salat_waqt_repository.dart';

import 'adhan_notification_service_helper.dart';

class SalatWaqtService {
  final SalatWaqtRepository _salatWaqtRepository;

  SalatWaqtService() : _salatWaqtRepository = SalatWaqtRepository();

  static const List<int> prayerNotificationIds = [1, 2, 3, 4, 5];

  Future<DateTime?> getPrayerTimeByWaqt(SalatWaqt salatWaqt) async {
    return _getPrayerTime(salatWaqt);
  }

  Future<DateTime?> _getPrayerTime(SalatWaqt salatWaqt) async {
    final prefs = await SharedPreferences.getInstance();
    final isPrayerTme = prefs.getBool(AppConstants.isPrayerTme);
    final saveCityName = prefs.getString(AppConstants.saveCityName);

    await Get.find<PrayerTimeController>().fetchPrayerTime(
        reload: false,
        isManualPrayerTme: isPrayerTme ?? false,
        manualCity: saveCityName ??
            Get.find<PrayerTimeController>().currentAddress.toString());

    final autometicPrayerTime =
        Get.find<PrayerTimeController>().prayerTimeModel;

    if (autometicPrayerTime == null || autometicPrayerTime.data == null) {
      Get.log("Automatic prayer time data is null");
      return null;
    }

    switch (salatWaqt.id) {
      case 1:
        return _parsePrayerTime(autometicPrayerTime.data!.fajrStart ?? "");
      case 2:
        return _parsePrayerTime(autometicPrayerTime.data!.zuhrStart ?? "");
      case 3:
        return _parsePrayerTime(autometicPrayerTime.data!.asrStart ?? "");
      case 4:
        return _parsePrayerTime(autometicPrayerTime.data!.maghribStart ?? "");
      case 5:
        return _parsePrayerTime(autometicPrayerTime.data!.ishaStart ?? "");
      default:
        throw UnimplementedError("Invalid salatWaqt id: ${salatWaqt.id}");
    }
  }

  DateTime _parsePrayerTime(String time) {
    final parsed = DateConverter.parsePrayerTimeOnBaseDate(time);
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, parsed.hour, parsed.minute);
  }

  Future<void> updateSalatWaqt() async {
    final salatWaqtList = await _salatWaqtRepository.getSalatWaqtList();

    for (final element in salatWaqtList) {
      try {
        element.time = (await getPrayerTimeByWaqt(element)) ?? element.time;
        await _salatWaqtRepository.saveSalatWaqt(element);
      } catch (e) {
        Get.log("Failed to update SalatWaqt ${element.id}: $e");
      }
    }
  }

  static Future<void> checkNotificationPermission() async {
    if (Platform.isAndroid || Platform.isIOS) {
      var status = await Permission.notification.status;
      if (!status.isGranted) {
        await Permission.notification.request();
      }
    }
  }

  static bool hasUsablePrayerTime(DateTime time) {
    return !(time.hour == 0 && time.minute == 0);
  }

  static Future<void> cancelAutomaticPrayerNotifications(
    AdhanNotificationService adhanNotificationServices,
  ) async {
    for (final id in prayerNotificationIds) {
      await adhanNotificationServices.cancelNotification(id);
    }
  }

  static Future<void> schedulePrayerReminder({
    required AdhanNotificationService adhanNotificationServices,
    required SalatWaqt salatWaqt,
  }) async {
    final time = salatWaqt.time.toLocal();
    if (!salatWaqt.isNotificationEnabled || !hasUsablePrayerTime(time)) {
      await adhanNotificationServices.cancelNotification(salatWaqt.id);
      return;
    }

    Get.log(
        'Notification for ${salatWaqt.name}: ${time.toIso8601String().split('T')[0]} => ${time.toIso8601String().split('T')[1]}');

    await adhanNotificationServices.scheduleNotification(
      id: salatWaqt.id,
      title: salatWaqt.name.toLowerCase().tr,
      body:
          '${'time_for'.tr} ${salatWaqt.name} ${'started_at'.tr} ${DateFormat.jm().format(time)}',
      dateTime: time,
      payload: time.toIso8601String(),
    );
  }

  static Future<void> stopAutomaticPrayerNotificationsOnLaunch() async {
    final adhanNotificationServices = AdhanNotificationServiceImpl();
    await adhanNotificationServices.initializeNotification();

    final salatWaqtRepository = SalatWaqtRepository();
    await salatWaqtRepository.stopAutomaticPrayerNotifications();

    final salatWaqtList = await salatWaqtRepository.getSalatWaqtList();
    if (salatWaqtList.isEmpty) {
      await cancelAutomaticPrayerNotifications(adhanNotificationServices);
      return;
    }

    for (final salatWaqt in salatWaqtList) {
      if (!salatWaqt.isNotificationEnabled) {
        await adhanNotificationServices.cancelNotification(salatWaqt.id);
      }
    }
  }

  static Future<void> initializeSalatWaqt() async {
    checkNotificationPermission();
    final adhanNotificationServices = AdhanNotificationServiceImpl();
    await adhanNotificationServices.initializeNotification();

    final salatWaqtRepository = SalatWaqtRepository();
    final stoppedAutomatic =
        await salatWaqtRepository.stopAutomaticPrayerNotifications();
    if (stoppedAutomatic) {
      await cancelAutomaticPrayerNotifications(adhanNotificationServices);
    }

    var salatWaqtList = await salatWaqtRepository.getSalatWaqtList();

    if (salatWaqtList.isEmpty) {
      await salatWaqtRepository.seedSalatWaqt();
    }

    final salatWaqtService = SalatWaqtService();
    await salatWaqtService.updateSalatWaqt();

    salatWaqtList = await salatWaqtRepository.getSalatWaqtList();
    for (final salatWaqt in salatWaqtList) {
      if (salatWaqt.isNotificationEnabled) {
        await schedulePrayerReminder(
          adhanNotificationServices: adhanNotificationServices,
          salatWaqt: salatWaqt,
        );
      } else {
        await adhanNotificationServices.cancelNotification(salatWaqt.id);
      }
    }
  }
}
