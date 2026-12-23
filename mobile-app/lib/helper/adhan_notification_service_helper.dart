import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

abstract class AdhanNotificationService {
  Future<void> initializeNotification();
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
    String? payload,
  });
  Future<void> cancelNotification(int id);
  Future<List<PendingNotificationRequest>> getPendingNotifications();
  Future<List<ActiveNotification>> getActiveNotifications();
  Future<void> cancelAllNotifications();
  Future<void> sendNotification({
    required String title,
    required String body,
    String? imageUrl,
  });
}

class AdhanNotificationServiceImpl implements AdhanNotificationService {
  // Must match FirebaseService::SILENT_CHANNEL_ID on the backend. Android
  // channels cannot change their sound once created, so keep this id silent.
  static const String silentChannelId = 'silent_notifications';
  static const String silentChannelName = 'Notifications';

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

  AdhanNotificationServiceImpl()
      : _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin() {
    tz.initializeTimeZones();
  }

  Future<void> _checkNotificationPermission() async {
    if (Platform.isAndroid || Platform.isIOS) {
      var status = await Permission.notification.status;
      if (!status.isGranted) {
        await Permission.notification.request();
      }
    }
  }

  @override
  Future<void> initializeNotification() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings("@drawable/ic_notification");

    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      onDidReceiveLocalNotification: _onDidReceiveLocalNotification,
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      defaultPresentAlert: true,
      defaultPresentBadge: true,
      defaultPresentSound: true,
    );

    const LinuxInitializationSettings initializationSettingsLinux =
        LinuxInitializationSettings(
      defaultActionName: 'Open notification',
    );

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
      linux: initializationSettingsLinux,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: _notificationTapBackground,
    );

    if (Platform.isAndroid) {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              silentChannelId,
              silentChannelName,
              importance: Importance.high,
              playSound: false,
            ),
          );

      final androidVersion = int.tryParse(Platform.operatingSystemVersion
              .replaceAll(RegExp(r'[^0-9.]'), '')
              .split('.')
              .first) ??
          0;

      if (androidVersion >= 13) {
        final status = await Permission.notification.status;
        if (!status.isGranted) {
          await Permission.notification.request();
        }
      }
    } else if (Platform.isIOS) {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    }
  }

  Future<void> checkAndRequestPermissions() async {
    await _checkNotificationPermission();
  }

  @override
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
    String? payload,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final selectedSound = prefs.getString('selectedSoundName') ?? 'azan_1';

    final scheduledDate = await _nextInstance(dateTime);
    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      _getNotificationDetails(sound: selectedSound, channel: selectedSound),
      androidScheduleMode: AndroidScheduleMode.exact,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  Future<tz.TZDateTime> _nextInstance(DateTime dateTime) async {
    final String timeZoneName = await FlutterTimezone.getLocalTimezone();
    final tz.TZDateTime scheduledDateTime = tz.TZDateTime.from(
      dateTime,
      tz.getLocation(timeZoneName),
    );

    final tzNow = tz.TZDateTime.now(tz.getLocation(timeZoneName));

    if (scheduledDateTime.isBefore(tzNow)) {
      return scheduledDateTime.add(const Duration(days: 1));
    }
    return scheduledDateTime;
  }

  @override
  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  @override
  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  @override
  Future<List<ActiveNotification>> getActiveNotifications() async {
    return _flutterLocalNotificationsPlugin.getActiveNotifications();
  }

  @override
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  void _onDidReceiveLocalNotification(
    int id,
    String? title,
    String? body,
    String? payload,
  ) async {}

  void _onDidReceiveNotificationResponse(
    NotificationResponse notificationResponse,
  ) async {}

  @pragma('vm:entry-point')
  static void _notificationTapBackground(
    NotificationResponse notificationResponse,
  ) {}

  // ─── Download image and save to temp file ────────────────────────────────
  Future<String?> _downloadAndSaveImage(String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        // Use a fixed filename so we don't accumulate files
        final file = File('${tempDir.path}/notif_image.png');
        await file.writeAsBytes(response.bodyBytes);
        return file.path;
      }
    } catch (e) {
      print('Image download failed: $e');
    }
    return null;
  }

  // ─── Build NotificationDetails (with optional image) ─────────────────────
  NotificationDetails _getNotificationDetails({
    String? channel,
    String? sound,
    StyleInformation? styleInformation,
  }) {
    final iosSound = '${sound ?? 'azan_1'}.aiff';
    final androidSound = sound;
    return NotificationDetails(
      // <-- Yahan opening bracket '(' missing tha
      android: AndroidNotificationDetails(
        channel ?? 'channelId',
        channel ?? 'channelName',
        importance: Importance.max,
        priority: Priority.max,
        sound: RawResourceAndroidNotificationSound(androidSound),
        playSound: true,
        enableVibration: true,
        ticker: 'ticker',
        fullScreenIntent: false,
        styleInformation: styleInformation,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
        sound: iosSound,
      ),
    );
  }
  // NotificationDetails _getNotificationDetails({
  //   String? channel,
  //   String? sound,
  //   StyleInformation? styleInformation,
  // }) {
  //   final iosSound = '${sound ?? 'azan_1'}.aiff';
  //   final androidSound = sound;
  //
  //   return NotificationDetails(
  //     android: AndroidNotificationDetails(
  //       channel ?? 'channelId',
  //       channel ?? 'channelName',
  //       importance: Importance.max,
  //       priority: Priority.max,
  //       sound: RawResourceAndroidNotificationSound(androidSound),
  //       playSound: true,
  //       enableVibration: true,
  //       ticker: 'ticker',
  //       fullScreenIntent: false,
  //       // Attach BigPictureStyle when image is present
  //       styleInformation: styleInformation,
  //     ),
  //     iOS: DarwinNotificationDetails(
  //       presentAlert: true,
  //       presentSound: true,
  //       presentBadge: true,
  //       sound: iosSound,
  //       // attachments are set separately for iOS (see sendNotification)
  //     ),
  //   );
  // }

  // ─── sendNotification: supports optional image URL ────────────────────────
  @override
  Future<void> sendNotification({
    required String title,
    required String body,
    String? imageUrl,
  }) async {
    print('sendNotification called — title: $title | imageUrl: $imageUrl');

    StyleInformation? styleInformation;
    List<DarwinNotificationAttachment> iosAttachments = [];

    // Download image if URL is provided and not empty
    if (imageUrl != null && imageUrl.trim().isNotEmpty) {
      final imagePath = await _downloadAndSaveImage(imageUrl.trim());

      if (imagePath != null) {
        // Android: BigPicture style
        styleInformation = BigPictureStyleInformation(
          FilePathAndroidBitmap(imagePath),
          largeIcon: FilePathAndroidBitmap(imagePath),
          contentTitle: title,
          summaryText: body,
          hideExpandedLargeIcon: false,
        );

        // iOS: attachment
        iosAttachments = [DarwinNotificationAttachment(imagePath)];
      }
    }

    final androidDetails = AndroidNotificationDetails(
      silentChannelId,
      silentChannelName,
      importance: Importance.high,
      priority: Priority.high,
      playSound: false,
      enableVibration: true,
      ticker: 'ticker',
      fullScreenIntent: false,
      styleInformation: styleInformation,
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: false,
      presentBadge: true,
      attachments: iosAttachments,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      0,
      title,
      body,
      details,
    );
  }
}
