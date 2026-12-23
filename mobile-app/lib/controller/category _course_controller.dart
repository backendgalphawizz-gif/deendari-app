// lib/controller/course_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/model/category_controller.dart';
import '../data/model/courseresponse.dart';
import '../data/repository/category_repo.dart';

class CategoryController extends GetxController {
  final CategoryRepo categoryRepo;

  CategoryController({required this.categoryRepo});

  var isLoading = false.obs;
  var courseList = <Data>[].obs;

 Future<void> fetchKidsCourses() async {
    print("bbbbbbbbbbbb");
    isLoading.value = true;
    final response = await categoryRepo.getKidsCourses();
    if (response != null && response.status == true) {
      courseList.value = response.data ?? [];
    } else {
      courseList.value = [];
    }
    isLoading.value = false;
  }
}
