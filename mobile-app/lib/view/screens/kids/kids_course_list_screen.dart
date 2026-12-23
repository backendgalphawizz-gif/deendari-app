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
import '../../base/custom_app_bar.dart';

class KidsCourseListScreen extends StatefulWidget {
  final dynamic appBackButton;
  const KidsCourseListScreen({super.key, required this.appBackButton});

  @override
  State<KidsCourseListScreen> createState() => _KidsCourseListScreenState();
}

class _KidsCourseListScreenState extends State<KidsCourseListScreen> {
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
        // final filteredCourses = courseController.courseList
        //     .where((course) => course.isKid == 1)
        //     .toList();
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
                  RouteHelper.kidsislaiccoursevedioscreen,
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
                      child: Image.network(
                        course.thumbnailImage.toString(),
                        width: 80,
                        height: 60,
                        fit: BoxFit.cover,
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
