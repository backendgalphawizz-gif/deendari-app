import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../util/app_constants.dart';
import '../../util/shard_prefrences.dart';
import '../model/category_controller.dart';
import '../model/courseresponse.dart';

class CategoryRepo {
  Future<CourseResponse?> getCourses(dynamic categoryId) async {
    try {
      String token = await SharedPre.getStringValue(SharedPre.userToken);

      final url = Uri.parse('${AppConstants.BASE_URL}/api/course-list/$categoryId');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // 🔐 Token passed here
        },
      );
      print(response.body);
      print("bbbbbbbbbbbbbbbbbbbbbbbbbbbb");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return CourseResponse.fromJson(data);
      } else {
        print('❌ Failed to load courses: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Error fetching courses: $e');
      return null;
    }
  } Future<CourseCategoryResponse?> getKidsCourses() async {
    // try {
      String token = await SharedPre.getStringValue(SharedPre.userToken);

      final url = Uri.parse('${AppConstants.BASE_URL}/api/course-category-list');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // 🔐 Token passed here
        },
      );
print(response);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return CourseCategoryResponse.fromJson(data);
      } else {
        print('❌ Failed to load courses: ${response.statusCode}');
        return null;
      }
    // } catch (e) {
    //   print('❌ Error fetching courses: $e');
    //   return null;
    // }
  }
}
