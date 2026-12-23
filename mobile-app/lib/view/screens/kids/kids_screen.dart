import 'package:deenverse/helper/route_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../controller/category _course_controller.dart';
import '../../../controller/hadith_controller.dart';
import '../../../data/repository/category_repo.dart';
import '../../../data/repository/course_repo.dart';
import '../../../shimmer/all_shimmer_loder.dart';
import '../../../util/dimensions.dart';
import '../../../util/images.dart';
import '../../../util/styles.dart';

class KidsSection extends StatefulWidget {
  const KidsSection({super.key});

  @override
  State<KidsSection> createState() => _KidsSectionState();
}

class _KidsSectionState extends State<KidsSection> {
  List<bool> isSelected = [true, false];
  late CategoryController courseController;

  @override
  void initState() {
    super.initState();
    courseController =
        Get.put(CategoryController(categoryRepo: CategoryRepo()));
    courseController.fetchKidsCourses();
  }

  @override
  Widget build(BuildContext context) {
    // final filteredBooks = isSelected[0] ? books : ;

    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: const Text(
            'Kids',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/icon/appbarbackground.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            const SizedBox(height: 12),

            /// Toggle Buttons

            const SizedBox(height: 12),

            Expanded(child: _buildAllBooksView()),
          ],
        ));
  }

  Widget _buildAllBooksView() {
    return Obx(() {
      if (courseController.isLoading.value) {
        return const Center(
            child: CircularProgressIndicator(color: Colors.green));
      }

      // Filter courses where is_kid == 1
      final filteredCourses = courseController.courseList
          .where((course) => course.isKid == 1)
          .toList();

      if (filteredCourses.isEmpty) {
        return const Center(child: Text("No kid-friendly courses found"));
      }

      return GridView.builder(
        itemCount: filteredCourses.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemBuilder: (context, index) {
          final course = filteredCourses[index];
          return InkWell(
            onTap: () {
              Get.toNamed(
                RouteHelper.kidscourselist,
                arguments: {
                  'id': course.id,
                  // 'videoUrl': course.video,
                  'title': course.enShortName,
                  'author': course.arShortName,
                  'thumbnail_image': course.thumbnailImage,
                  'courseList': filteredCourses,
                  'selectedCourse': course,
                },
              );
            },
            child: BookCard(
              title: course.enShortName ?? '',
              author: course.arShortName ?? '',
              imagePath: course.thumbnailImage ?? '',
            ),
          );
        },
      );
    });
  }

  /// ❤️ Favorites View (HadithController)
  Widget _buildFavoritesView() {
    return GetBuilder<HadithController>(
      init: HadithController(),
      builder: (hadithController) {
        return hadithController.isLoadingHadithChapter.value
            ? const Center(child: HadisBookShimmer())
            : SingleChildScrollView(
                child: Column(
                  children: [
                    ListView.builder(
                      primary: false,
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.PADDING_SIZE_SMALL),
                      itemCount: 6,
                      itemBuilder: (context, index) {
                        final book =
                            hadithController.hadisBookModel!.books![index];
                        return GestureDetector(
                          onTap: () {
                            Get.toNamed(RouteHelper.hadithChapters, arguments: [
                              book.bookSlug,
                              book.bookName,
                            ]);
                          },
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            color: Theme.of(context).cardColor,
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal:
                                    Dimensions.PADDING_SIZE_EXTRA_SMALL + 2,
                                vertical: Dimensions.PADDING_SIZE_EXTRA_SMALL,
                              ),
                              horizontalTitleGap: 0,
                              leading: SvgPicture.asset(
                                Images.Icon_Hadith,
                                color: Theme.of(context).primaryColor,
                                height: 50,
                              ),
                              title: Text(
                                book.bookName!,
                                style: robotoMedium.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_LARGE,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 5),
                                  Text(
                                    book.writerName!,
                                    style: robotoMedium.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    "${"hadiths".tr}: ${book.hadithsCount!}",
                                    style: robotoMedium.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_SMALL,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
      },
    );
  }
}

/// A reusable toggle button widget
class ToggleExample extends StatefulWidget {
  @override
  _ToggleExampleState createState() => _ToggleExampleState();
}

class _ToggleExampleState extends State<ToggleExample> {
  List<bool> isSelected = [true, false];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ToggleButtons(
        borderWidth: 1,
        isSelected: isSelected,
        onPressed: (int index) {
          setState(() {
            for (int i = 0; i < isSelected.length; i++) {
              isSelected[i] = i == index;
            }
          });
        },
        renderBorder: false, // Hide default borders
        children: List.generate(2, (index) {
          final selected = isSelected[index];
          return Container(
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF1A5D2B) : Colors.transparent,
              borderRadius: BorderRadius.circular(30), // FULLY ROUNDED
              border: Border.all(
                color:
                    selected ? const Color(0xFF1A5D2B) : Colors.grey.shade400,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Text(
              index == 0 ? 'All Books' : 'Favorites',
              style: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class BookCard extends StatelessWidget {
  final String title;
  final String author;
  final String imagePath;

  const BookCard({
    required this.title,
    required this.author,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      // color: Colors.red,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AspectRatio(
            aspectRatio: 4 / 4,
            child: Padding(
              padding: const EdgeInsets.only(top: 16.0, left: 10, right: 10),
              child: ClipRRect(
                // borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  imagePath,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(2.0),
            child: Text(
              title,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 14),
            ),
          ),
          Text(
            author,
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
