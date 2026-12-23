// ignore_for_file: constant_identifier_name, constant_identifier_names

import '../data/model/response/language_model.dart';
import 'images.dart';

class AppConstants {
  // Flutter SDK Version 3.29.0
  static const String APP_NAME = 'Deendari';
  static const String APP_VERSION = "4.0";

  // main base url
  static const String BASE_URL = "https://deendarinfo.com";

  /// App profile photos are stored as paths such as `assets/img/file.jpg`
  /// and are served from the site root, not from `/public`.
  static String profileImageUrl(String? path) {
    final value = (path ?? '').trim();
    if (value.isEmpty || value == 'null') return '';
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    var relative = value.replaceAll('\\', '/');
    while (relative.startsWith('/')) {
      relative = relative.substring(1);
    }
    if (relative.startsWith('public/')) {
      relative = relative.substring('public/'.length);
    }
    return '$BASE_URL/$relative';
  }

  // API's and API Kay's
  static const String HADITH_BASE_URL = 'https://www.hadithapi.com/public';
  static const String NEARBY_MOSQUE_URL =
      'https://maps.googleapis.com/maps/api/place/nearbysearch';

  //Endpoint url
  static const String SURA_LIST = "/api/chapters";
  static const String SURA_Detaile = "/api/verses/";
  static const String JUZ_LIST = "/api/juzes";
  static const String TRANSLATOR_ID = "?translator_id=";
  static const String DUA_LIST = "/api/dua-list";
  static const String DUA_CATEGORY_LIST = "/api/dua-category-list";
  static const String DUA_DETAILES = "/api/dua-details/";
  static const String DIKIR_LIST = "/api/dhikr-list";
  static const String DIKIR_DETAILES = "/api/dhikr-details/";
  static const String SIFAT_NAME_LIST = "/api/sifat-name-list";
  static const String SIFAT_NAME_DETAILES = "/api/sifat-name-details/";
  static const String HARAM_FOOD_LIST = "/api/haram-code-list";
  static const String TODAYS_PRAYER_TIME = "/api/today-prayer-time";
  static const String UPDATE_LAT_LNG = "/api/updateLatLong";
  static const String MOSQUE_SETTINGS = "/api/settings";
  static const String TRANSLATOR = "/api/translators";
  static const String DONATION_Category = "/api/donation-categories";
  static const String DONATED_LIST = "/api/donation-list";
  static const String DONATION_STORE = "/api/donation-store";
  static const String PAYMENT_METHODS = "/api/payment-methods";
  // Cashfree orders are created only by POST /api/cashfree/create-order.
  // The app must not call Cashfree /pg/orders with these keys. Split
  // (vendor trust{id}) is attached by the backend, not the client.
  // TEST keys below are unused by checkout and are not a fallback.
  static const String CASHFREE_CREATE_ORDER = "/api/cashfree/create-order";
  static const String CASHFREE_VERIFY_PAYMENT = "/api/cashfree/verify-payment";
  static const String CASHFREE_APP_ID =
      'YOUR_CASHFREE_APP_ID';
  static const String CASHFREE_SECRET_KEY =
      'YOUR_CASHFREE_SECRET_KEY';
  static const String CASHFREE_PAYMENT_MODE = 'sandbox';
  static const String CITY_LIST = "/api/get-cities";
  static const String RECITERS = "/api/reciters";
  static const String AUDIO_LIST = "/api/reciter-sura/";
  static const String DELETE_USER_BY_PHONE = "/api/deleteUserByPhone";

  //others key
  static const String HADITH_API_KEY =
      "\$2y\$10\$IpN2jMeSLbrGxZ6zwEu3KAEr1ZmUjwQCYhRbiReqscXswndm";
  static const String MAPS_API_KEY = 'AIzaSyCt2UJBERFWU0vnhNljV925Hi-OEArwras';

  // Shared Key
  static const String THEME = 'theme';
  static const String isPrayerTme = 'isPrayerTme';
  static const String saveCityName = 'saveCityName';

  // Language Key
  static const String LANGUAGE_CODE = 'language_code';
  static const String COUNTRY_CODE = 'country_code';

  // All Language model list section
  static List<LanguageModel> languages = [
    LanguageModel(
        imageUrl: Images.englishIcon,
        languageName: 'English',
        countryCode: 'US',
        languageCode: 'en',
        subtitle: 'Standard English version'),
    LanguageModel(
        imageUrl: Images.indiaIcon,
        languageName: 'Hindi (हिन्दी)',
        countryCode: 'IN',
        languageCode: 'hi',
        subtitle: 'हिंदी में उपलब्ध'),
    LanguageModel(
        imageUrl: Images.pakistanIcon,
        languageName: 'Urdu (اردو)',
        countryCode: 'PK',
        languageCode: 'ur',
        subtitle: 'اردو میں دستیاب'),
  ];
}
