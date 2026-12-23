import 'package:deenverse/view/screens/Auth/Enter_mobile_number_screen.dart';
import 'package:deenverse/view/screens/calender/calender_screen.dart';
import 'package:deenverse/view/screens/contentlibrary/content_library.dart';
import 'package:deenverse/view/screens/familymember/add_family_member.dart';
import 'package:deenverse/view/screens/kids/kids_screen.dart';
import 'package:deenverse/view/screens/leaderboard/leaderboard_screen.dart';
import 'package:deenverse/view/screens/library/library_screen.dart';
import 'package:deenverse/view/screens/profile/edit_profile_screen.dart';
import 'package:deenverse/view/screens/profile/profile_screen.dart';
import 'package:deenverse/view/screens/profile/subscription_screen.dart';
import 'package:deenverse/view/screens/restourent_findar/restourent_finder_screen.dart';
import 'package:get/get.dart';
import 'package:deenverse/view/base/bottom_navbar.dart';
import 'package:deenverse/view/screens/audio/audio_list.dart';
import 'package:deenverse/view/screens/audio/reciters_screen.dart';
import 'package:deenverse/view/screens/compass/compass_screen.dart';
import 'package:deenverse/view/screens/dhikr/api%20dhikr/dhikr_count_screen.dart';
import 'package:deenverse/view/screens/dhikr/dhikr_screen.dart';
import 'package:deenverse/view/screens/dhikr/local%20stroge%20dhikr/local_dhikr_add_screen.dart';
import 'package:deenverse/view/screens/dua/api%20dua/api_dua_view_screen.dart';
import 'package:deenverse/view/screens/dua/dua_screen.dart';
import 'package:deenverse/view/screens/dua/local%20stroge%20dua/local_dhikr_add_screen.dart';
import 'package:deenverse/view/screens/hadith/all_hadith_screen.dart';
import 'package:deenverse/view/screens/hadith/hadis_book_name_screen.dart';
import 'package:deenverse/view/screens/hadith/hadith_chapters_screen.dart';
import 'package:deenverse/view/screens/hadith/hadith_details_screen.dart';
import 'package:deenverse/view/screens/haram_ingredients_food/haram_food_detaile_info.dart';
import 'package:deenverse/view/screens/haram_ingredients_food/haram_ingredients_food.dart';
import 'package:deenverse/view/screens/home/home_screen.dart';
import 'package:deenverse/view/screens/nearby_mosque/nearby_mosque_screen.dart';
import 'package:deenverse/view/screens/payment/donation_type_screen.dart';
import 'package:deenverse/view/screens/payment/payment_type_screen.dart';
import 'package:deenverse/view/screens/quran/sura_detaile_screen.dart';
import 'package:deenverse/view/screens/quran/sura_list_screen.dart';
import 'package:deenverse/view/screens/settings/settings_screen.dart';
import 'package:deenverse/view/screens/sifat_name/sifat_name_details_screen.dart';
import 'package:deenverse/view/screens/sifat_name/sifat_name_screen.dart';
import 'package:deenverse/view/screens/splash/splash_screen.dart';
import 'package:deenverse/view/screens/zakat/zakat_calculator.dart';
import 'package:deenverse/view/screens/zakat/zakat_detaile.dart';
import '../view/screens/Auth/otp_screen.dart';
import '../view/screens/Auth/register_account.dart';
import '../view/screens/Auth/select_lang.dart';
import '../view/screens/Auth/select_language_screen.dart';
import '../view/screens/dua/dua_category_creen.dart';
import '../view/screens/familymember/family_member_list.dart';
import '../view/screens/home/prayer_time.dart';
import '../view/screens/islamiccourses/islamic_courses.dart';
import '../view/screens/kids/kids_course_list_screen.dart';
import '../view/screens/kids/kids_islamic_video_screen.dart';
import '../view/screens/language/language_dw_widget.dart';
import '../view/screens/library/book_audio_screen.dart';
import '../view/screens/library/course_list_screen.dart';
import '../view/screens/nearby_mosque/donation_history.dart';
import '../view/screens/nearby_mosque/inquiry_form.dart';
import '../view/screens/nearby_mosque/inquiry_history.dart';
import '../view/screens/nearby_mosque/memberpayment_history.dart';
import '../view/screens/payment/donated_list.dart';
import '../view/screens/notification/notification_screen.dart';
import '../view/screens/profile/dawnload_duas.dart';
import '../view/screens/profile/duascreen_dawnload.dart';
import '../view/screens/profile/refr_and_earn_screen.dart';
import '../view/screens/settings/faq.dart';
import '../view/screens/settings/termspolicy.dart';
import '../view/screens/subscription/subscription_history.dart';

class RouteHelper {
  static String initial = "/";
  static String home = "/home";
  static String profile = "/profile_screen";
  static String subscription = "/subscription_screen";
  static String subscriptionHistory = "/subscription_history";
  static String reftAndE = "/refr_and_earn_screen";
  static String editProfile = "/edit_profile_screen";
  static String dawnloads = "/dawnload_duas";
  static String donationHistory = "/donation_history_screen";
  static const String PaymentHistory = '/payment-history';
  static const String inquiryForm = "/inquiry_form";
  static const String InquiryHistory = "/inquiry-history";
  static String faq = "/faq_screen";
  static String privacyPolicy = "/privacy_policy_screen";
  static String termsConditions = "/terms_conditions_screen";
  static String mobilenumber = "/Enter_mobile_number_screen";
  static String bottomNavbar = "/bottomNavbar";
  static String dhikr = "/dhikr";
  static String dhikrCount = "/dhikrCount";
  static String addDhikr = "/addDhikr";
  static String compass = "/Compass";
  static String nearByMosque = "/nearByMosque";
  static String familymember = "/add_family_member";
  static String familymemberlist = "/add_family_member";
  static String dua = "/dua";
  static String duaCategory = "/dua_category_creen";
  static String restourent = "/restourent_finder_screen";
  static String duaView = "/duaView";
  static String sifatName = "/sifatName";
  static String sifatNameDetaile = "/sifatNameDetaile";
  static String hadithChapters = "/hadithChapters";
  static String allHadith = "/allHadith";
  static String hadithDetails = "/hadithDetails";
  static String hadithBookName = "/hadithBookName";
  static String haramIngredientsFood = "/haramIngredientsFood";
  static String haramFoodDetaile = "/haramFoodDetaile";
  static String zakatCalculator = "/zakatCalculator";
  static String zakatDetaile = "/zakatDetaile";
  static String suraList = "/suraList";
  static String calenderS = "/calender_screen";
  static String library = "/content_library";
  static String kids = "/kids_screen";
  static String suraDetaile = "/suraDetaile";
  static String duaAdd = "/duaAdd";
  static String settings = "/settings";
  static String LanguageScreen = "/select_language_screen";
  static String userDonatedList = "/userDonatedList";
  static String donationTypeList = "/donationTypeList";
  static String paymentType = "/paymentType";
  static String recters = "/recters";
  // static String prayertime = "/recters";
  static String audioList = "/audioList";
  static String verify = "/otp_screen";
  static String register = "/register_account";
  static String laguage1 = "/select_lang";
  static String BookAudioPlayer = "/book_audio_screen";
  static String duacreen = "/duascreen_dawnload";
  static String leaderboard = "/leaderboard_screen";
  static String islamicCourses = "/islamic_courses";
  static String kidscourselist = "/kids_course_list_screen";
  static String courselists = "/course_list_screen";
  static String kidsislaiccoursevedioscreen = "/kids_islamic_video_screen";
  static const String notificationScreen = "/notifications";

  static String getInitialRoute() => initial;
  static String getNotificationRoute() => notificationScreen;
  static String kidsRoute() => kids;
  static String restourentRoute() => restourent;
  static String kidsislamicvedioRoute() => kidsislaiccoursevedioscreen;
  static String kidsCourseRoute() => kidscourselist;
  static String familymemberRoute() => familymemberlist;
  static String EditProfileRoute() => editProfile;
  static String dawnloadsRoute() => dawnloads;
  static String leaderbaordRoute() => leaderboard;
  static String islamicCoursesRoute() => islamicCourses;
  static String BookRoute() => BookAudioPlayer;
  static String Calender() => calenderS;
  static String SubscriptionHistory() => subscriptionHistory;
  // static String PrayerTimes() => prayertime;
  static String DuaCategory() => duaCategory;
  static String SubscriptionRoute() => subscription;
  static String RefrAndE() => reftAndE;
  static String ProfileRoute() => profile;
  static String familyRoute() => familymember;
  static String Languagescreen() => LanguageScreen;
  static String getInquiryFormRoute() => inquiryForm;
  static String registerAccount() => register;
  static String getHomeRoute() => home;
  static String Otpscreen() => verify;
  static String EnterMobile() => mobilenumber;
  static String getBottomNavbarRoute() => bottomNavbar;
  static String getDhikrRoute() => dhikr;
  static String getDhikrCountRoute() => dhikrCount;
  static String getAddDhikrRoute() => addDhikr;
  static String getCompassRoute() => compass;
  static String getNearByMosqueRoute() => nearByMosque;
  static String getDuaRoute() => dua;
  static String getDuaViewRoute() => duaView;
  static String getSifatNameRoute() => sifatName;
  static String getSifatNameDetaileRoute() => sifatNameDetaile;
  static String getHadithChaptersRoute() => hadithChapters;
  static String getAllHadithRoute() => allHadith;
  static String getHadithDetailsRoute() => hadithDetails;
  static String getHadithBookNameRoute() => hadithBookName;
  static String libraryRoute() => library;
  static String getHaramIngredientsFoodPageRoute() => haramIngredientsFood;
  static String getHaramFoodDetailepageRoute() => haramFoodDetaile;
  static String getZakatCalculatorPageRoute() => zakatCalculator;
  static String getZakatDetailePageRoute() => zakatDetaile;
  static String getSuraListPageRoute() => suraList;
  static String getSuraDetailePageRoute() => suraDetaile;
  static String getDuaAddPageRoute() => duaAdd;
  static String LanguagePageRoute() => laguage1;
  static String getSettingsPageRoute() => settings;
  static String getDonationListPageRoute(String value) =>
      "$userDonatedList?value=$value";
  static String getDonationTypeListPageRoute() => donationTypeList;
  static String getPaymentTypeListPageRoute() => paymentType;
  static String getRectersPageRoute() => recters;
  static String getAudioListPageRoute() => audioList;
  static String getCouseRoute() => courselists;
  static String DRoute() => duacreen;

  static List<GetPage> routes = [
    GetPage(
        name: initial,
        page: () => const SplashScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: subscriptionHistory,
        page: () => SubscriptionHistoryScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: restourent,
        page: () => RestaurantScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: kidscourselist,
        page: () => const KidsCourseListScreen(
              appBackButton: true,
            ),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: inquiryForm,
        page: () => const InquiryFormScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: leaderboard,
        page: () => LeaderboardScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: familymemberlist,
        page: () => SubUserListScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: kids,
        page: () => KidsSection(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: kidsislaiccoursevedioscreen,
        page: () => KidsEducationScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: familymember,
        page: () => AddFamilyMember(
              appBackButton: true,
            ),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: islamicCourses,
        page: () => EducationScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: courselists,
        page: () => const CourseListScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: duaCategory,
        page: () => const DuasScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: duacreen,
        page: () => const Duacreen(
              appBackButton: true,
            ),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: calenderS,
        page: () => DynamicCalendarScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: BookAudioPlayer,
        page: () => AudioPlayerScreen(
              id: Get.arguments,
              audio: Get.arguments,
            ),
        transition: Transition.cupertinoDialog),

    GetPage(
        name: subscription,
        page: () => const SubscriptionScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: dawnloads,
        page: () => const CachedDuaListWidgets(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: donationHistory,
        page: () => const DonationHistoryScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
      name: PaymentHistory,
      page: () => const PaymentHistoryScreen(),
    ),
    GetPage(
      name: InquiryHistory,
      page: () => const InquiryHistoryScreen(),
    ),
    GetPage(
        name: faq,
        page: () => FaqScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: privacyPolicy,
        page: () => PrivacyPolicyScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: termsConditions,
        page: () => TermsConditionsScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: editProfile,
        page: () => const EditProfileScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: reftAndE,
        page: () => EarnCoinScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: profile,
        page: () => ProfileScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: LanguageScreen,
        page: () => const LanguageSelectionScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: laguage1,
        page: () => const LanguageSelectionScreen1(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: register,
        page: () => Register(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: mobilenumber,
        page: () => const EnterMobileNumberScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: home,
        page: () => const HomeScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: bottomNavbar,
        page: () => const BottomNavbarScreen(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: verify,
        page: () => VerifyOtp(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: dhikr,
        page: () => const DhikrScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    // GetPage(
    //   name: dhikrCount,
    //   page: () {
    //     final args = Get.arguments;
    //     print("DhikrCount args: $args");
    //     return DhikrCountScreen(
    //       appBackButton: true,
    //       dhikrId: int.tryParse(args['dhikrId'].toString()) ?? 1,
    //       title: args['title'],
    //     );
    //   },
    //   transition: Transition.cupertinoDialog,
    // ),

/*    GetPage(
        name: dhikrCount,
        page: () => const DhikrCountScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),*/
    GetPage(
        name: addDhikr,
        page: () => LocalDhikrAddScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: compass,
        page: () => const CompassScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: nearByMosque,
        page: () => NearbyMosque(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
      name: dua,
      page: () {
        final args = Get.arguments;
        return DuaScreen(
          appBackButton: true,
          id: args['id'],
          title: args['title'],
        );
      },
      transition: Transition.cupertinoDialog,
    ),

    // GetPage(
    //     name: dua,
    //     page: () => const DuaScreen(appBackButton: true, id: true, title: true,),
    //     transition: Transition.cupertinoDialog),
    GetPage(
        name: duaView,
        page: () => const DuasViewScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: sifatName,
        page: () => const SifatNameScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: sifatNameDetaile,
        page: () => const SifatNameDetailsScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: hadithChapters,
        page: () => const HadithChaptersScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: allHadith,
        page: () => const AllHadithScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: hadithDetails,
        page: () => HadithDetailsScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: hadithBookName,
        page: () => HadisBookNameScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: library,
        page: () => ContentLibrary(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: haramIngredientsFood,
        page: () => const HaramIngredientsFood(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: haramFoodDetaile,
        page: () => const HaramFoodDetaileInfoScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: zakatCalculator,
        page: () => const ZakatCalculator(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: zakatDetaile,
        page: () => const ZakatDetaile(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: suraList,
        page: () => const SuraList(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: suraDetaile,
        page: () => SuraDetaileScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: duaAdd,
        page: () => LocalDuaAddScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: settings,
        page: () => const SettingsScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: userDonatedList,
        page: () => UserDonateScreen(
            appBackButton: true, value: Get.parameters['value'] ?? '1'),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: donationTypeList,
        page: () => const DonationTypeScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: paymentType,
        page: () => PaymentTypeScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: recters,
        page: () => ReciterScreen(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: audioList,
        page: () => AudioPlayerView(appBackButton: true),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: notificationScreen,
        page: () => const NotificationScreen(),
        transition: Transition.cupertinoDialog),
  ];
}
