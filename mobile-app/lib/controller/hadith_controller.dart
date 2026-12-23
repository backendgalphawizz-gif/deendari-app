import 'dart:convert';

import 'package:deenverse/data/model/response/hadis_book_model.dart';
import 'package:deenverse/data/model/response/hadith_chapter_model.dart';
import 'package:deenverse/data/model/response/hadith_model.dart';
import 'package:deenverse/util/app_constants.dart';
import 'package:deenverse/view/base/custom_snackbar.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HadithController extends GetxController {
  // local variable
  RxBool isLoadingHadithChapter = false.obs;
  RxBool isLoadingHadith = false.obs;

// hadith api key
  String hadithApiKey =
      "\$2y\$10\$IpN2jMeSLbrGxZ6zwEu3KAEr1ZmUjwQCYhRbiReqscXswndm";

  @override
  void onInit() {
    getHadishBookNameData();

    super.onInit();
  }

  HadisBookModel? hadisBookModel;
  HadithChapterModel? hadithChapterModel;
  HadithModel? hadithModel;

// get hadith book list api call here
  getHadishBookNameData() async {
    isLoadingHadithChapter(true);
    var sharedPreferences = Get.find<SharedPreferences>();
    String languageCode =
        sharedPreferences.getString(AppConstants.LANGUAGE_CODE) ?? 'en';

    try {
      const hadithApiKey =
          "\$2y\$10\$IpN2jMeSLbrGxZ6zwEu3KAEr1ZmUjwQCYhRbiReqscXswndm";
      print(
          "${AppConstants.HADITH_BASE_URL}/api/books?apiKey=$hadithApiKey&language=$languageCode haidth book api herre");
      final response = await http.get(Uri.parse(
          "${AppConstants.HADITH_BASE_URL}/api/books?apiKey=$hadithApiKey&language=$languageCode"));

      var data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        hadisBookModel = HadisBookModel.fromJson(data);
        update();
      }
    } catch (error) {
      rethrow;
    } finally {
      isLoadingHadithChapter(false);
    }

    update();
  }

// get hadith chaptar here
  getHadithBookChaptersData(arguments) async {
    isLoadingHadithChapter(true);
    try {
      final response = await http.get(Uri.parse(
          "${AppConstants.HADITH_BASE_URL}/api/$arguments/chapters?apiKey=$hadithApiKey"));
      print(
          "${AppConstants.HADITH_BASE_URL}/api/$arguments/chapters?apiKey=$hadithApiKey herere haidth book chapert api");
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        hadithChapterModel = HadithChapterModel.fromJson(data);
        update();
      }
    } catch (error) {
      rethrow;
    } finally {
      isLoadingHadithChapter(false);
    }
  }

// get hadith data here
  getAllHadithData(bookName, chapter) async {
    isLoadingHadith(true);
    try {
      final response = await http.get(Uri.parse(
          "${AppConstants.HADITH_BASE_URL}/api/hadiths/?apiKey=$hadithApiKey&book=$bookName&chapter=$chapter&paginate=500"));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        hadithModel = HadithModel.fromJson(data);
        update();
      } else {
        showCustomSnackBarWithTitle(
            "message".tr, "no_hadith_found_in_this_chapter".tr);
      }
    } catch (error) {
      rethrow;
    } finally {
      isLoadingHadith(false);
    }
  }
}
