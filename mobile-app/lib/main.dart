import 'package:deenverse/theme/light_theme.dart';
import 'package:deenverse/util/app_constants.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller/localization_controller.dart';
import 'controller/quran_settings_controller.dart';
import 'controller/theme_controller.dart';
import 'data/api/api_client.dart';
import 'data/repository/dikir_list_repo.dart';
import 'data/repository/donation_repo.dart';
import 'data/repository/dua_list_repo.dart';
import 'data/repository/quran_setting_repo.dart';
import 'data/repository/sifatname_list_repo.dart';
import 'data/repository/splash_repo.dart';
import 'helper/adhan_notification_service_helper.dart';
import 'helper/audio_service_helper.dart';
import 'helper/salat_waqt_service.dart';
import 'helper/fcm_helper.dart';
import 'helper/get_di.dart' as di;
import 'helper/route_helper.dart';
import 'theme/dark_theme.dart';
import 'util/messages.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("==== BACKGROUND MESSAGE RECEIVED ====");
  print("Data Payload: ${message.data}");

  await Firebase.initializeApp();

  // Admin pushes include an FCM `notification` payload. Android/iOS already
  // show that in the system tray. Showing another local notification here
  // duplicates the same message (e.g. "Assalamualaikum Testing" twice).
  // Only create a local notification for data-only messages.
  if (message.notification != null) {
    print(
      "Background -> skipping local notification; system already displayed FCM notification.",
    );
    return;
  }

  final service = AdhanNotificationServiceImpl();
  await service.initializeNotification();

  final String title =
      message.data['title'] ?? message.notification?.title ?? "Notification";
  final String body = message.data['body'] ?? message.notification?.body ?? "";

  final String? imageUrl =
      (message.data['image_url'] as String?)?.trim().isNotEmpty == true
          ? message.data['image_url']
          : null;

  print("Background -> title: $title | body: $body | imageUrl: $imageUrl");

  await service.sendNotification(
    title: title,
    body: body,
    imageUrl: imageUrl,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  await _requestLocationPermission();
  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  Map<String, Map<String, String>> languages = await di.init();

  await GetStorage.init();
  await init();
  await AudioServiceHelper.init();
  await initFCM();
  await SalatWaqtService.stopAutomaticPrayerNotificationsOnLaunch();

  runApp(MyApp(languages: languages));
}

Future<void> _requestLocationPermission() async {
  if (await Permission.location.isGranted) return;
  var status = await Permission.location.request();
  if (status.isGranted) {
    print("Location permission granted");
  } else {
    print("Location permission denied");
  }
}

Future<void> initFCM() async {
  try {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // ✅ KEY FIX: FCM ka default notification suppress karo foreground mein
    // Taaki hum image ke saath manually dikhayein
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: false,
      badge: true,
      sound: false,
    );

    await FcmHelper.requestNotificationPermissionIfNeeded();
    await FcmHelper.setupTokenRefreshListener();

    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final token = await FcmHelper.getToken();
    if (token != null) {
      debugPrint('FCM TOKEN: $token');
    } else {
      debugPrint(
        'FCM token unavailable at startup; listening for onTokenRefresh.',
      );
    }
  } catch (e) {
    debugPrint('FCM initialization failed: $e');
  }

  // ✅ Foreground handler — image_url data se lo
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    // 1. Title aur Body extract karein
    final title = message.notification?.title ?? 'Default Title';
    final body = message.notification?.body ?? 'Default Body';

    // 2. Data payload se image_url extract karein
    String? imageUrl;
    if (message.data.containsKey('image_url')) {
      imageUrl = message.data['image_url'];
    }
    // Agar kabhi admin panel notification object ke andar image bheje, toh fallback ke liye:
    else if (message.notification?.android?.imageUrl != null) {
      imageUrl = message.notification?.android?.imageUrl;
    }

    // 3. Apna sendNotification function call karein
    final adhanNotificationService = AdhanNotificationServiceImpl();
    adhanNotificationService.sendNotification(
      title: title,
      body: body,
      imageUrl: imageUrl,
    );
  });
}

class MyApp extends StatelessWidget {
  final Map<String, Map<String, String>> languages;
  const MyApp({super.key, required this.languages});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return GetBuilder<LocalizationController>(
          builder: (localizeController) {
            return GetMaterialApp(
              title: AppConstants.APP_NAME,
              debugShowCheckedModeBanner: false,
              navigatorKey: Get.key,
              theme: themeController.darkTheme ? dark : light,
              locale: localizeController.locale,
              supportedLocales: AppConstants.languages
                  .map((language) => Locale(
                        language.languageCode!,
                        language.countryCode,
                      ))
                  .toList(),
              localizationsDelegates: [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              initialRoute: RouteHelper.initial,
              getPages: RouteHelper.routes,
              defaultTransition: Transition.topLevel,
              translations: Messages(languages: languages),
              fallbackLocale: Locale(AppConstants.languages[0].languageCode!,
                  AppConstants.languages[0].countryCode),
              transitionDuration: const Duration(milliseconds: 500),
            );
          },
        );
      },
    );
  }
}

Future<void> init() async {
  final sharedPreferences = await SharedPreferences.getInstance();

  Get.lazyPut(() => sharedPreferences);
  Get.lazyPut(() => ApiClient(
      appBaseUrl: AppConstants.BASE_URL, sharedPreferences: Get.find()));
  Get.lazyPut(
      () => SplashRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.lazyPut(
      () => DuaRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.lazyPut(
      () => DhikrRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.lazyPut(
      () => QuranRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.lazyPut(() =>
      QuranSettingsRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.lazyPut(
      () => DonationRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
  Get.put(SettingsController(quranSettingRepo: Get.find()));
}
