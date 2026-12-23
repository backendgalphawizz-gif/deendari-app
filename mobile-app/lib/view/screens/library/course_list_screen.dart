import 'dart:convert';
import 'package:deenverse/util/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../../../controller/course_contrller.dart';
import '../../../data/model/category_controller.dart';
import '../../../data/model/courseresponse.dart';
import '../../../data/repository/course_repo.dart';
import '../../../helper/route_helper.dart';
import '../../../theme/app_color.dart';
import '../../../theme/dark_theme.dart';
import '../../../util/shard_prefrences.dart';
import '../../base/custom_app_bar.dart';

class CourseListScreen extends StatefulWidget {
  final dynamic appBackButton;
  const CourseListScreen({super.key, required this.appBackButton});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  final CourseController controller = Get.put(
    CourseController(courseRepo: Get.put(CourseRepo())),
  );
  // late CourseController courseController;

  late List<CourseCategoryResponse> courseList;
  late CourseModel selectedCourse;

  @override
  void initState() {
    super.initState();

    final args = Get.arguments;
    final dynamic? categoryId = args['id'];
    // courseList = List<CourseCategoryResponse>.from(args['courseList']);
    // selectedCourse = args['selectedCourse'];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchCourses(categoryId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "All Course", isBackButtonExist: true),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.green));
        }

        if (controller.courseList.isEmpty) {
          return const Center(child: Text("No courses found"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.courseList.length,
          itemBuilder: (context, index) {
            final course = controller.courseList[index];
            return GestureDetector(
              onTap: () {
                print("vdfgdfgdfg${course.id}");
                Get.toNamed(
                  RouteHelper.islamicCourses,
                  arguments: {
                    'id': course.id,
                    // 'videoUrl': course.video,
                    'title': course.enShortName,
                    'author': course.arShortName,
                    'thumbnail_image': course.thumbnailImage,
                    // 'courseList': courseController.courseList,
                    'selectedCourse': course,
                  },
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: (course.thumbnailImage != null &&
                              course.thumbnailImage.toString().isNotEmpty)
                          ? Image.network(
                              course.thumbnailImage.toString(),
                              width: 80,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 80,
                                  height: 60,
                                  color: Colors.grey[200],
                                  child: const Icon(Icons.image,
                                      size: 32, color: Colors.grey),
                                );
                              },
                            )
                          : Container(
                              width: 80,
                              height: 60,
                              color: Colors.grey[200],
                              child: const Icon(Icons.image,
                                  size: 32, color: Colors.grey),
                            ),
                    ),
                    title: Text(
                      course.enShortName.toString(),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColor.primary,
                      ),
                    ),
                    subtitle: const Text("Tap to play video"),
                    onTap: () {
                      print("Tapped Course ID: ${course.id}");
                      Get.toNamed(
                        RouteHelper.islamicCourses,
                        arguments: {
                          'id': course.id,
                          'title': course.enShortName,
                          'author': course.arShortName,
                          'thumbnail_image': course.thumbnailImage,
                          'courseList': controller.courseList,
                          'selectedCourse': course,
                        },
                      );
                    }),
              ),
            );
          },
        );
      }),
    );
  }
}

Future<void> logCourseProgress({
  required int courseId,
  required int completed,
  required String completedAt,
}) async {
  final url = Uri.parse("${AppConstants.BASE_URL}/api/logCourseProgress");

  try {
    final token = await SharedPre.getStringValue(SharedPre.userToken);

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
      body: {
        'course_id': courseId.toString(),
        'completed': completed.toString(),
        'completed_at': completedAt,
      },
    );

    print('course completed respoinse ${{
      'course_id': courseId.toString(),
      'completed': completed.toString(),
      'completed_at': completedAt,
    }}');
    print('course completed respoinse ${response.body}');
    print("coursecompletd${completed}");
    if (response.statusCode == 200) {
      print("Course progress logged successfully.");
    } else {
      print("Failed to log progress: ${response.body}");
    }
  } catch (e) {
    print("Error logging course progress: $e");
  }
}
