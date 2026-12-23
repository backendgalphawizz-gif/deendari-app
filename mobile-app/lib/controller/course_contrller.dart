// lib/controller/course_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/model/courseresponse.dart';
import '../data/repository/course_repo.dart';

class CourseController extends GetxController {
  final CourseRepo courseRepo;

  CourseController({required this.courseRepo});

  var isLoading = false.obs;
  var courseList = <CourseModel>[].obs;

  Future<void> fetchCourses(dynamic  categoryId) async {
    isLoading.value = true;
    final response = await courseRepo.getCourses(categoryId);
    if (response != null && response.status == true) {
      courseList.value = response.data ?? [];
    } else {
      courseList.value = [];
    }
    isLoading.value = false;
  }
  Future<void> fetchKidsCourses() async {
    print("bbbbbbbbbbbb");
    isLoading.value = true;
    final response = await courseRepo.getKidsCourses();
    if (response != null && response.status == true) {
      courseList.value = response.data ?? [];
    } else {
      courseList.value = [];
    }
    isLoading.value = false;
  }
}
