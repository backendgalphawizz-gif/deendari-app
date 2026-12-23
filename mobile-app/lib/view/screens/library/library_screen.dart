// import 'package:deenverse/helper/route_helper.dart';
// import 'package:deenverse/util/app_constants.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:get/get.dart';
//
// import '../../../controller/category _course_controller.dart';
// import '../../../controller/hadith_controller.dart';
// import '../../../controller/quran_settings_controller.dart';
// import '../../../controller/subscription_controller.dart';
// import '../../../data/repository/category_repo.dart';
// import '../../../data/repository/subcription_repo.dart';
// import '../../../shimmer/all_shimmer_loder.dart';
// import '../../../util/dimensions.dart';
// import '../../../util/images.dart';
// import '../../../util/styles.dart';
//
// class LibraryScreen extends StatefulWidget {
//   const LibraryScreen({super.key});
//
//   @override
//   State<LibraryScreen> createState() => _LibraryScreenState();
// }
//
// class _LibraryScreenState extends State<LibraryScreen>
//     with TickerProviderStateMixin, WidgetsBindingObserver {
//   List<bool> isSelected = [true, false]; // First toggle selected by default
//   late CategoryController courseController;
//   final SubscriptionController subscriptionController =
//       Get.put(SubscriptionController(subscriptionRepo: SubscriptionRepo()));
//   late AnimationController _rotationController;
//   late Animation<double> _rotationAnimation;
//   final SettingsController settingsController = Get.find<SettingsController>();
//
//   @override
//   void initState() {
//     super.initState();
//     print("fgghfghhhhhhhhhhhh");
//     settingsController.fetchMosqueSettingsData();
//     _rotationController = AnimationController(
//       vsync: this,
//       duration: const Duration(days: 1),
//     ); // Repeat for continuous spinning
//
//     _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _rotationController, curve: Curves.linear),
//     );
// //
//     courseController =
//         Get.put(CategoryController(categoryRepo: CategoryRepo()));
//     courseController.fetchKidsCourses();
//     subscriptionController.fetchSubscription();
//     subscriptionController.subscribeFeature();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // final filteredBooks = isSelected[0] ? books : ;
//
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         title: Text(
//           'Courses'.tr,
//           style:
//               const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//         ),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             image: DecorationImage(
//               image: AssetImage('assets/icon/appbarbackground.png'),
//               fit: BoxFit.cover,
//             ),
//           ),
//         ),
//       ),
// //         body: Column(
// //           children: [
// //             const SizedBox(height: 12),
// // if(subscriptionController.name != "")
// //             /// Toggle Buttons
// //             Center(
// //                     child: ToggleButtons(
// //                       isSelected: isSelected,
// //                       onPressed: (int index) {
// //                         setState(() {
// //                           for (int i = 0; i < isSelected.length; i++) {
// //                             isSelected[i] = i == index;
// //                           }
// //                         });
// //                       },
// //                       borderRadius: BorderRadius.circular(30), // Rounds all corners
// //                       selectedBorderColor: Colors.teal.shade800,
// //                       selectedColor: Colors.white,
// //                       fillColor: const Color(0xFF1A5D2B),
// //                       color: Colors.black,
// //                       borderColor: Colors.grey.shade400,
// //                       constraints: const BoxConstraints(minHeight: 42, minWidth: 120),
// //                       children: [
// //                         Container(
// //                           decoration: BoxDecoration(
// //                             borderRadius: BorderRadius.circular(30),
// //                             color: isSelected[0] ? const Color(0xFF1A5D2B) : Colors.transparent,
// //                           ),
// //                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
// //                           child: const Text("Islamic Courses"),
// //                         ),
// //                         Container(
// //                           decoration: BoxDecoration(
// //                             borderRadius: BorderRadius.circular(30),
// //                             color: isSelected[1] ? const Color(0xFF1A5D2B) : Colors.transparent,
// //                           ),
// //                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
// //                           child: const Text("Hadith Library"),
// //                         ),
// //                       ],
// //                     )
// //
// //                   ),
// //
// //             const SizedBox(height: 12),
// //
// //
// //             Expanded(
// //               child: isSelected[0]
// //                   ? _buildAllBooksView()
// //                   : _buildFavoritesView(),
// //             ),
// //           ],
// //         )
//       body: Obx(() {
//         print("fgvxfd");
//         print(subscriptionController.isSubscribed.value);
//         if (subscriptionController.isLoading.value) {
//           return const Center(
//               child: CircularProgressIndicator(color: Colors.green));
//         }
//
//         if (!subscriptionController.isSubscribed.value) {
//           return Center(
//             child: Text(
//               "Only for subscribed users".tr,
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.red,
//               ),
//             ),
//           );
//         }
//
//         // User is subscribed – show toggle + content
//         return Column(
//           children: [
//             const SizedBox(height: 12),
//             AnimatedContainer(
//               duration: Duration(milliseconds: 500),
//               curve: Curves.easeInOut,
//               margin: const EdgeInsets.symmetric(vertical: 10),
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//               decoration: BoxDecoration(
//                 color: Colors.amber.shade200,
//                 borderRadius: BorderRadius.circular(20),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.amber.shade300.withOpacity(0.6),
//                     blurRadius: 10,
//                     spreadRadius: 2,
//                   ),
//                 ],
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   RotationTransition(
//                     turns: _rotationAnimation,
//                     child: Icon(Icons.emoji_events_rounded,
//                         color: Colors.deepOrange, size: 30),
//                   ),
//                   const SizedBox(width: 10),
//                   SizedBox(
//                     width: MediaQuery.of(context).size.width * 70 / 100,
//                     child: Text(
//                       "You’ve earned ${settingsController.mosqueSettingsApiData?.data?.points_course ?? 0} points by completing 1 course",
//                       maxLines: 2,
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.brown.shade800,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Center(
//               child: ToggleButtons(
//                 isSelected: isSelected,
//                 onPressed: (int index) {
//                   setState(() {
//                     for (int i = 0; i < isSelected.length; i++) {
//                       isSelected[i] = i == index;
//                     }
//                   });
//                 },
//                 borderRadius: BorderRadius.circular(30),
//                 selectedBorderColor: Colors.teal.shade800,
//                 selectedColor: Colors.white,
//                 fillColor: const Color(0xFF1A5D2B),
//                 color: Colors.black,
//                 borderColor: Colors.grey.shade400,
//                 constraints: const BoxConstraints(minHeight: 42, minWidth: 120),
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(30),
//                       color: isSelected[0]
//                           ? const Color(0xFF1A5D2B)
//                           : Colors.transparent,
//                     ),
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                     child: const Text("Islamic Courses"),
//                   ),
//                   Container(
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(30),
//                       color: isSelected[1]
//                           ? const Color(0xFF1A5D2B)
//                           : Colors.transparent,
//                     ),
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                     child: const Text("Hadith Library"),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 12),
//             Expanded(
//               child:
//                   isSelected[0] ? _buildAllBooksView() : _buildFavoritesView(),
//             ),
//           ],
//         );
//       }),
//     );
//   }
//
//   // Widget _buildAllBooksView() {
//   //   return GridView.builder(
//   //     itemCount: books.length,
//   //     gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//   //       crossAxisCount: 2,
//   //       childAspectRatio: 0.75,
//   //       crossAxisSpacing: 10,
//   //       mainAxisSpacing: 10,
//   //     ),
//   //     itemBuilder: (context, index) {
//   //       final book = books[index];
//   //       return InkWell(
//   //         onTap: () => Get.toNamed(RouteHelper.islamicCourses),
//   //         child: BookCard(
//   //           title: book['title']!,
//   //           author: book['author']!,
//   //           imagePath: book['image']!,
//   //         ),
//   //       );
//   //     },
//   //   );
//   // }
//   // Widget _buildAllBooksView() {
//   //   final CourseController courseController = Get.put(CourseController(courseRepo: CourseRepo()));
//   //
//   //   return Obx(() {
//   //     if (courseController.isLoading.value) {
//   //       return Center(child: CircularProgressIndicator(color:Colors.green));
//   //     }
//   //
//   //     if (courseController.courseList.isEmpty) {
//   //       return Center(child: Text("No courses found"));
//   //     }
//   //
//   //     return GridView.builder(
//   //       itemCount: courseController.courseList.length,
//   //       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//   //         crossAxisCount: 2,
//   //         childAspectRatio: 0.75,
//   //         crossAxisSpacing: 10,
//   //         mainAxisSpacing: 10,
//   //       ),
//   //       itemBuilder: (context, index) {
//   //         final course = courseController.courseList[index];
//   //         return InkWell(
//   //           onTap: () => Get.toNamed(RouteHelper.islamicCourses),
//   //           child: BookCard(
//   //             title: course.enShortName ?? '',
//   //             author: course.arShortName ?? '',
//   //             imagePath: course.thumbnailImage ?? '',
//   //           ),
//   //         );
//   //       },
//   //     );
//   //   });
//   // }
//   Widget _buildAllBooksView() {
//     return Obx(() {
//       if (courseController.isLoading.value) {
//         return const Center(
//             child: CircularProgressIndicator(color: Colors.green));
//       }
//
//       if (courseController.courseList.isEmpty) {
//         return const Center(child: Text("No courses found"));
//       }
//
//       return GridView.builder(
//         itemCount: courseController.courseList.length,
//         gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 2,
//           childAspectRatio: 0.75,
//           crossAxisSpacing: 10,
//           mainAxisSpacing: 10,
//         ),
//         itemBuilder: (context, index) {
//           final course = courseController.courseList[index];
//
//           print('courses thumbnail images ${course.thumbnailImage}');
//           return InkWell(
//             // onTap: () => Get.toNamed(RouteHelper.islamicCourses),
//             onTap: () {
//               print("vdfgdfgdfg${course.id}");
//               Get.toNamed(
//                 RouteHelper.courselists,
//                 arguments: {
//                   'id': course.id,
//                   // 'videoUrl': course.video,
//                   'title': course.enShortName,
//                   'author': course.arShortName,
//                   'thumbnail_image': course.thumbnailImage,
//                   'courseList': courseController.courseList,
//                   'selectedCourse': course,
//                 },
//               );
//             },
//
//             child: BookCard(
//               title: course.enShortName ?? '',
//               author: course.arShortName ?? '',
//               imagePath: course.thumbnailImage ?? '',
//             ),
//           );
//         },
//       );
//     });
//   }
//
//   /// ❤️ Favorites View (HadithController)
//   Widget _buildFavoritesView() {
//     return GetBuilder<HadithController>(
//       init: HadithController(),
//       builder: (hadithController) {
//         return hadithController.isLoadingHadithChapter.value
//             ? const Center(child: HadisBookShimmer())
//             : SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     ListView.builder(
//                       primary: false,
//                       shrinkWrap: true,
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: Dimensions.PADDING_SIZE_SMALL),
//                       itemCount: 6,
//                       itemBuilder: (context, index) {
//                         final book =
//                             hadithController.hadisBookModel!.books![index];
//                         return GestureDetector(
//                           onTap: () {
//                             Get.toNamed(RouteHelper.hadithChapters, arguments: [
//                               book.bookSlug,
//                               book.bookName,
//                             ]);
//                           },
//                           child: Card(
//                             clipBehavior: Clip.antiAlias,
//                             color: Theme.of(context).cardColor,
//                             child: ListTile(
//                               contentPadding: EdgeInsets.symmetric(
//                                 horizontal:
//                                     Dimensions.PADDING_SIZE_EXTRA_SMALL + 2,
//                                 vertical: Dimensions.PADDING_SIZE_EXTRA_SMALL,
//                               ),
//                               horizontalTitleGap: 0,
//                               leading: SvgPicture.asset(
//                                 Images.Icon_Hadith,
//                                 color: Theme.of(context).primaryColor,
//                                 height: 50,
//                               ),
//                               title: Text(
//                                 book.bookName!,
//                                 style: robotoMedium.copyWith(
//                                   fontSize: Dimensions.FONT_SIZE_LARGE,
//                                 ),
//                               ),
//                               subtitle: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const SizedBox(height: 5),
//                                   Text(
//                                     book.writerName!,
//                                     style: robotoMedium.copyWith(
//                                       fontSize: Dimensions.FONT_SIZE_DEFAULT,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 5),
//                                   Text(
//                                     "${"hadiths".tr}: ${book.hadithsCount!}",
//                                     style: robotoMedium.copyWith(
//                                       fontSize: Dimensions.FONT_SIZE_SMALL,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//               );
//       },
//     );
//   }
// }
//
// /// A reusable toggle button widget
// class ToggleExample extends StatefulWidget {
//   @override
//   _ToggleExampleState createState() => _ToggleExampleState();
// }
//
// class _ToggleExampleState extends State<ToggleExample> {
//   List<bool> isSelected = [true, false];
//
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: ToggleButtons(
//         borderWidth: 1,
//         isSelected: isSelected,
//         onPressed: (int index) {
//           setState(() {
//             for (int i = 0; i < isSelected.length; i++) {
//               isSelected[i] = i == index;
//             }
//           });
//         },
//         renderBorder: false, // Hide default borders
//         children: List.generate(2, (index) {
//           final selected = isSelected[index];
//           return Container(
//             decoration: BoxDecoration(
//               color: selected ? const Color(0xFF1A5D2B) : Colors.transparent,
//               borderRadius: BorderRadius.circular(30), // FULLY ROUNDED
//               border: Border.all(
//                 color:
//                     selected ? const Color(0xFF1A5D2B) : Colors.grey.shade400,
//               ),
//             ),
//             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
//             child: Text(
//               index == 0 ? 'All Books' : 'Favorites',
//               style: TextStyle(
//                 color: selected ? Colors.white : Colors.black,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           );
//         }),
//       ),
//     );
//   }
// }
//
// class BookCard extends StatelessWidget {
//   final String title;
//   final String author;
//   final String imagePath;
//
//   const BookCard({
//     required this.title,
//     required this.author,
//     required this.imagePath,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       // color: Colors.red,
//       elevation: 1,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           AspectRatio(
//             aspectRatio: 4 / 4,
//             child: Padding(
//               padding: const EdgeInsets.only(top: 16.0, left: 10, right: 10),
//               child: ClipRRect(
//                 // borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
//                 child: Image.network(
//                   '${AppConstants.BASE_URL}/public/$imagePath',
//                   fit: BoxFit.cover,
//                 ),
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(2.0),
//             child: Text(
//               title,
//               style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black,
//                   fontSize: 14),
//             ),
//           ),
//           Text(
//             author,
//             style: TextStyle(color: Colors.grey, fontSize: 14),
//           ),
//         ],
//       ),
//     );
//   }
// }
