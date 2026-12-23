// // ignore_for_file: deprecated_member_use
// // ignore_for_file: deprecated_member_use
//
// import 'dart:convert';
//
// import 'package:deenverse/controller/dhikr_controller.dart';
// import 'package:deenverse/shimmer/all_shimmer_loder.dart';
// import 'package:deenverse/theme/dark_theme.dart';
// import 'package:deenverse/util/app_constants.dart';
// import 'package:deenverse/view/base/custom_app_bar.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../../../../controller/quran_settings_controller.dart';
// import '../../../../theme/app_color.dart';
// import '../../../../util/dimensions.dart';
// import '../../../../util/images.dart';
// import '../../../../util/shard_prefrences.dart';
// import '../../../../util/styles.dart';
//
// class DhikrCountScreen extends StatefulWidget {
//   final bool appBackButton;
//   final dynamic dhikrId;
//   final String title;
//   const DhikrCountScreen(
//       {super.key,
//       required this.appBackButton,
//       required this.dhikrId,
//       required this.title});
//
//   @override
//   State<DhikrCountScreen> createState() => _DhikrCountScreenState();
// }
//
// class _DhikrCountScreenState extends State<DhikrCountScreen>
//     with TickerProviderStateMixin, WidgetsBindingObserver {
//   // Session tracking variables
//   DateTime? sessionStartTime;
//   int sessionStartCount = 0;
//   bool hasActiveSession = false;
//
//   // API call method
//
//   // Start session
// // Fix for the endSession method - convert String to int
//   void endSession() {
//     if (hasActiveSession && sessionStartTime != null) {
//       final sessionEnd = DateTime.now();
//       final duration = sessionEnd.difference(sessionStartTime!).inMinutes;
//       final completedRepetitions = currentCount - sessionStartCount;
//
//       // Call API for session end
//       final dhikrController = Get.find<DhikrController>();
//
//       // Convert dikirId from String to int
//       int dhikrIdInt;
//       try {
//         dhikrIdInt = int.parse(dhikrController.dikirId?.toString() ?? '1');
//       } catch (e) {
//         dhikrIdInt = 1; // fallback value
//       }
//
//       logDhikrSession(
//         dhikrId: dhikrIdInt,
//         sessionDuration: duration > 0 ? duration : 1, // minimum 1 minute
//         repetitions: completedRepetitions,
//         date: DateTime.now().toString().split(' ')[0],
//       );
//
//       hasActiveSession = false;
//       sessionStartTime = null;
//       sessionStartCount = 0;
//
//       print(
//           'Session ended. Duration: $duration minutes, Completed: $completedRepetitions');
//     }
//   }
//
// // Fix for the startSession method as well
//   void startSession() {
//     if (!hasActiveSession) {
//       sessionStartTime = DateTime.now();
//       sessionStartCount = currentCount;
//       hasActiveSession = true;
//
//       // Call API for session start
//       final dhikrController = Get.find<DhikrController>();
//
//       // Convert dikirId from String to int
//       int dhikrIdInt;
//       try {
//         dhikrIdInt = int.parse(dhikrController.dikirId?.toString() ?? '1');
//       } catch (e) {
//         dhikrIdInt = 1; // fallback value
//       }
//
//       logDhikrSession(
//         dhikrId: dhikrIdInt,
//         sessionDuration: 0, // 0 for session start
//         repetitions: currentCount,
//         date: DateTime.now().toString().split(' ')[0],
//       );
//
//       print('Session started at: $sessionStartTime');
//       print('Starting count: $sessionStartCount');
//     }
//   }
//
//   // SharedPreferences methods for currentCount
// /*  Future<void> saveCurrentCount() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setInt('dhikr_current_count', currentCount);
//     print('Saved current count: $currentCount');
//   }*/
//   Future<void> saveCurrentCount(int dhikrId) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setInt('dhikr_current_count_$dhikrId', currentCount);
//     print('Saved current count for ID $dhikrId: $currentCount');
//   }
//
//   Future<void> loadCurrentCount(int dhikrId) async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       currentCount = prefs.getInt('dhikr_current_count_$dhikrId') ?? 0;
//       currentVisibleIndexStart = currentCount;
//     });
//     print('Loaded current count for ID $dhikrId: $currentCount');
//   }
//
// /*  Future<void> loadCurrentCount() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       currentCount = prefs.getInt('dhikr_current_count') ?? 0;
//       // Update currentVisibleIndexStart based on loaded count
//       currentVisibleIndexStart = currentCount;
//     });
//     print('Loaded current count: $currentCount');
//   }*/
//
//   // SharedPreferences methods for totalCount
// /*  Future<void> saveTotalCount() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setInt('dhikr_total_count', totalCount);
//   }*/
//   Future<void> saveTotalCount(int dhikrId) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setInt('dhikr_total_count_$dhikrId', totalCount);
//   }
//
//   Future<void> loadTotalCount(int dhikrId) async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       totalCount = prefs.getInt('dhikr_total_count_$dhikrId') ?? 100;
//     });
//   }
//
//   /*Future<void> loadTotalCount() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       totalCount = prefs.getInt('dhikr_total_count') ?? 100;
//     });
//   }*/
//
//   late AnimationController _controller;
//   Animation<double> _animation = AlwaysStoppedAnimation(0.0);
//   late AnimationController _scaleController;
//   late AnimationController _moveController;
//   late Animation<double> _moveAnimation;
//   FlutterTts? flutterTts;
//
//   int currentCount = 0; // Changed default to 0
//   int totalCount = 100;
//   int currentVisibleIndexStart = 0;
//   late AnimationController _rotationController;
//   late Animation<double> _rotationAnimation;
//   final SettingsController settingsController = Get.find<SettingsController>();
//
//   @override
//   void initState() {
//     super.initState();
//     print(
//         "gfjghfjhfjhfhgfhgfjh${settingsController.mosqueSettingsApiData?.data?.points_dhikr}");
//     print('PrintData____${widget.dhikrId}_____');
//     settingsController.fetchMosqueSettingsData();
//     _rotationController = AnimationController(
//       vsync: this,
//       duration: const Duration(days: 1),
//     ); // Repeat for continuous spinning
//
//     _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _rotationController, curve: Curves.linear),
//     );
//
//     // Now use dhikrId for SharedPreferences etc.
//
//     // Add observer for app lifecycle
//     WidgetsBinding.instance.addObserver(this);
//
//     // Load saved counts first
//     /*  loadCurrentCount();
//     loadTotalCount();*/
//     loadCurrentCount(widget.dhikrId);
//     loadTotalCount(widget.dhikrId);
//
//     _initTts();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 400),
//     );
//
//     _moveAnimation = Tween<double>(begin: 5, end: 3).animate(
//       CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
//     );
//
//     _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
//     _scaleController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 500),
//     );
//
//     _animation = Tween<double>(begin: 1, end: 0.8).animate(
//       CurvedAnimation(
//         parent: _scaleController,
//         curve: Curves.easeInOutBack,
//       ),
//     );
//
//     _moveController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 300),
//     );
//
//     _moveAnimation = Tween<double>(begin: 0, end: 1).animate(_moveController);
//
//     _moveController.forward();
//
//     _moveController.addListener(() {
//       setState(() {});
//     });
//
//     // Start session when screen opens
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       startSession();
//     });
//   }
//
//   @override
//   void dispose() {
//     // End session when screen closes
//     endSession();
//
//     // Remove observer
//     WidgetsBinding.instance.removeObserver(this);
//
//     _controller.dispose();
//     _scaleController.dispose();
//     _moveController.dispose();
//     flutterTts?.stop();
//     super.dispose();
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     super.didChangeAppLifecycleState(state);
//
//     switch (state) {
//       case AppLifecycleState.paused:
//       case AppLifecycleState.inactive:
//         // App is going to background, end session
//         endSession();
//         break;
//       case AppLifecycleState.resumed:
//         // App is back to foreground, start new session
//         startSession();
//         break;
//       default:
//         break;
//     }
//   }
//
//   late AnimationController _pulseController;
//   late Animation<double> _pulseAnimation;
//
//   void _incrementCounter() {
//     if (_scaleController.isAnimating) return;
//
//     if (currentCount < totalCount) {
//       _scaleController.forward(from: 0).then((_) {
//         setState(() {
//           currentCount++;
//           currentVisibleIndexStart++;
//         });
//         saveCurrentCount(widget.dhikrId);
//         if (!hasActiveSession) {
//           startSession();
//         }
//         if (currentCount == 100) {
//           _showCongratsDialog();
//         }
//       });
//     }
//   }
//
//   void _showCongratsDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Image.asset(
//                 'assets/icon/check.gif',
//                 height: 150,
//                 // width: 100,
//               ),
//               const SizedBox(height: 20),
//               const Text(
//                 "Congratulation You Have Completed The Tasbih",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               ElevatedButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                   Navigator.pop(context);
//                 },
//                 child: const Text("OK"),
//               )
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   _initTts() async {
//     flutterTts = FlutterTts();
//     await flutterTts?.setLanguage("ar-SA");
//     await flutterTts?.setSpeechRate(0.5);
//     await flutterTts?.setVolume(1.0);
//     await flutterTts?.setPitch(1.0);
//
//     flutterTts?.setCompletionHandler(() {
//       print("TTS completed");
//     });
//   }
//
//   _playArabicSound() async {
//     try {
//       final dikirDetailsController = Get.find<DhikrController>();
//       String arabicText = dikirDetailsController
//               .dikirDetailApiData?.data?.arFullName
//               ?.toString() ??
//           "";
//
//       if (arabicText.isNotEmpty) {
//         await flutterTts?.stop();
//         await flutterTts?.speak(arabicText);
//       }
//     } catch (e) {
//       print("Error playing Arabic sound: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return GetBuilder<DhikrController>(builder: (dikirDetailsController) {
//       var apiData = dikirDetailsController.dikirDetailApiData;
//       dikirDetailsController
//           .loadCount(dikirDetailsController.dikirId.toString());
//       return Scaffold(
//           appBar: CustomAppBar(
//             title: dikirDetailsController.isDikirDetailsLoading.value ||
//                     dikirDetailsController.dikirDetailApiData == null
//                 ? "--"
//                 : apiData!.data!.enShortName,
//             isBackButtonExist: widget.appBackButton == true ? true : false,
//             onBackPressed: () {
//               // End session when back button is pressed
//               endSession();
//               Navigator.pop(context);
//             },
//           ),
//           body: Padding(
//             padding: const EdgeInsets.symmetric(
//                 horizontal: Dimensions.PADDING_SIZE_DEFAULT),
//             child: dikirDetailsController.isDikirDetailsLoading.value ||
//                     dikirDetailsController.dikirDetailApiData == null
//                 ? const Center(
//                     child: DhikirCountShimmer(),
//                   )
//                 : LayoutBuilder(
//                     builder: (context, constraints) {
//                       return SingleChildScrollView(
//                           child: ConstrainedBox(
//                         constraints:
//                             BoxConstraints(minHeight: constraints.maxHeight),
//                         child: IntrinsicHeight(
//                           child: Padding(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: Dimensions.PADDING_SIZE_DEFAULT),
//                             child: Column(
//                               children: [
//                                 // Arabic and English Dhikr name and description section
//                                 Expanded(
//                                   flex: 4,
//                                   child: Stack(
//                                     children: [
//                                       SizedBox(
//                                         height: 300,
//                                         child: SingleChildScrollView(
//                                           child: Column(
//                                             crossAxisAlignment:
//                                                 CrossAxisAlignment.start,
//                                             mainAxisSize: MainAxisSize.max,
//                                             children: [
//                                               // if (showRewardBanner)
//                                               AnimatedContainer(
//                                                 duration:
//                                                     Duration(milliseconds: 500),
//                                                 curve: Curves.easeInOut,
//                                                 margin:
//                                                     const EdgeInsets.symmetric(
//                                                         vertical: 10),
//                                                 padding:
//                                                     const EdgeInsets.symmetric(
//                                                         horizontal: 16,
//                                                         vertical: 12),
//                                                 decoration: BoxDecoration(
//                                                   color: Colors.amber.shade200,
//                                                   borderRadius:
//                                                       BorderRadius.circular(20),
//                                                   boxShadow: [
//                                                     BoxShadow(
//                                                       color: Colors
//                                                           .amber.shade300
//                                                           .withOpacity(0.6),
//                                                       blurRadius: 10,
//                                                       spreadRadius: 2,
//                                                     ),
//                                                   ],
//                                                 ),
//                                                 child: Row(
//                                                   mainAxisSize:
//                                                       MainAxisSize.min,
//                                                   children: [
//                                                     RotationTransition(
//                                                       turns: _rotationAnimation,
//                                                       child: Icon(
//                                                           Icons
//                                                               .emoji_events_rounded,
//                                                           color:
//                                                               Colors.deepOrange,
//                                                           size: 30),
//                                                     ),
//                                                     const SizedBox(width: 10),
//                                                     SizedBox(
//                                                       width:
//                                                           MediaQuery.of(context)
//                                                                   .size
//                                                                   .width *
//                                                               60 /
//                                                               100,
//                                                       child: Text(
//                                                         "Youâ€™ve earned ${settingsController.mosqueSettingsApiData?.data?.points_dhikr ?? 0} by completing 100 counts of Dhikr.",
//                                                         maxLines: 2,
//                                                         style: TextStyle(
//                                                           fontSize: 16,
//                                                           fontWeight:
//                                                               FontWeight.bold,
//                                                           color: Colors
//                                                               .brown.shade800,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//
//                                               Padding(
//                                                 padding: const EdgeInsets
//                                                     .symmetric(
//                                                     vertical: Dimensions
//                                                         .PADDING_SIZE_SMALL),
//                                                 child: SizedBox(
//                                                   height: 50,
//                                                   width: double.infinity,
//                                                   child: SvgPicture.asset(
//                                                     Images.Bismillah,
//                                                     height: 60,
//                                                     fit: BoxFit.fitHeight,
//                                                     color: Theme.of(context)
//                                                         .primaryColor,
//                                                   ),
//                                                 ),
//                                               ),
//                                               const Divider(),
//                                               Text(
//                                                 "arabic".tr,
//                                                 textAlign: TextAlign.start,
//                                                 style: robotoMedium.copyWith(
//                                                   fontSize: Dimensions
//                                                       .FONT_SIZE_EXTRA_LARGE,
//                                                   color: Theme.of(context)
//                                                       .primaryColor,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 5),
//                                               Text(
//                                                 apiData!.data!.arFullName
//                                                     .toString(),
//                                                 textAlign: TextAlign.justify,
//                                                 style: GoogleFonts.getFont(
//                                                   Get.find<SettingsController>()
//                                                       .selectedFont
//                                                       .value,
//                                                   fontSize: Get.find<
//                                                           SettingsController>()
//                                                       .arabicFontSize
//                                                       .value,
//                                                   color: Theme.of(context)
//                                                       .textTheme
//                                                       .bodyLarge!
//                                                       .color,
//                                                 ),
//                                               ),
//                                               const Divider(),
//                                               Text(
//                                                 "english".tr,
//                                                 textAlign: TextAlign.justify,
//                                                 style: robotoMedium.copyWith(
//                                                   fontSize: Dimensions
//                                                       .FONT_SIZE_EXTRA_LARGE,
//                                                   color: Theme.of(context)
//                                                       .primaryColor,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 5),
//                                               Text(
//                                                 apiData.data!.enFullName
//                                                     .toString(),
//                                                 textAlign: TextAlign.justify,
//                                                 style: robotoMedium.copyWith(
//                                                   fontSize: Dimensions
//                                                       .FONT_SIZE_EXTRA_LARGE,
//                                                   color: Theme.of(context)
//                                                       .textTheme
//                                                       .bodyLarge!
//                                                       .color,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//
//                                 SizedBox(
//                                   height: 300,
//                                   child: Column(
//                                     children: [
//                                       MalaBeadAnimation(
//                                         currentCount: currentCount,
//                                         totalCount: totalCount,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//
//                                 Expanded(
//                                   child: Column(
//                                     children: [
//                                       Text(
//                                         "count".tr,
//                                         style: robotoMedium.copyWith(
//                                           fontSize:
//                                               Dimensions.FONT_SIZE_EXTRA_LARGE,
//                                           color: Theme.of(context).primaryColor,
//                                         ),
//                                       ),
//                                       Row(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.center,
//                                         children: [
//                                           Text(
//                                             '$currentCount',
//                                             style: TextStyle(
//                                               fontSize: 20,
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.teal.shade700,
//                                             ),
//                                           ),
//                                           Text(
//                                             '/',
//                                             style: TextStyle(
//                                               fontSize: 20,
//                                               color: Colors.grey.shade600,
//                                             ),
//                                           ),
//                                           GestureDetector(
//                                             onTap: () =>
//                                                 _showEditTotalCountDialog(
//                                                     context),
//                                             child: Text(
//                                               '$totalCount',
//                                               style: TextStyle(
//                                                 fontSize: 20,
//                                                 color: Colors.grey.shade600,
//                                                 decoration:
//                                                     TextDecoration.underline,
//                                               ),
//                                             ),
//                                           ),
//                                           const SizedBox(width: 4),
//                                         ],
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//
//                                 // Add and reset button section
//                                 Container(
//                                   alignment: Alignment.center,
//                                   width: MediaQuery.of(context).size.width *
//                                       90 /
//                                       100,
//                                   child: Row(
//                                     mainAxisAlignment: MainAxisAlignment.center,
//                                     children: [
//                                       GestureDetector(
//                                         onTap: () {
//                                           _incrementCounter();
//                                           _playArabicSound();
//                                           HapticFeedback.lightImpact();
//                                         },
//                                         child: Container(
//                                           width: 60,
//                                           height: 60,
//                                           margin:
//                                               const EdgeInsets.only(bottom: 20),
//                                           decoration: BoxDecoration(
//                                             color: AppColor.primary,
//                                             shape: BoxShape.circle,
//                                             boxShadow: [
//                                               BoxShadow(
//                                                 color: Colors.teal.shade300
//                                                     .withOpacity(0.4),
//                                                 blurRadius: 10,
//                                                 spreadRadius: 2,
//                                               ),
//                                             ],
//                                           ),
//                                           child: const Icon(
//                                             Icons.fingerprint,
//                                             color: Colors.white,
//                                             size: 32,
//                                           ),
//                                         ),
//                                       ),
//                                       const SizedBox(width: 30),
//                                       GestureDetector(
//                                         onTap: _resetCounter,
//                                         child: Container(
//                                           width: 60,
//                                           height: 60,
//                                           margin:
//                                               const EdgeInsets.only(bottom: 20),
//                                           decoration: BoxDecoration(
//                                             color: AppColor.primary,
//                                             shape: BoxShape.circle,
//                                             boxShadow: [
//                                               BoxShadow(
//                                                 color: Colors.teal.shade300
//                                                     .withOpacity(0.4),
//                                                 blurRadius: 10,
//                                                 spreadRadius: 2,
//                                               ),
//                                             ],
//                                           ),
//                                           child: const Icon(
//                                             Icons.refresh,
//                                             color: Colors.white,
//                                             size: 32,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 const SizedBox(
//                                     height: Dimensions.PADDING_SIZE_EXTRA_LARGE)
//                               ],
//                             ),
//                           ),
//                         ),
//                       ));
//                     },
//                   ),
//           ));
//     });
//   }
//
//   void _resetCounter() {
//     setState(() {
//       currentCount = 0;
//       currentVisibleIndexStart = 0;
//     });
//     // Save the reset count
//     saveCurrentCount(widget.dhikrId);
//   }
//
//   void _showEditTotalCountDialog(BuildContext context) {
//     final TextEditingController controller =
//         TextEditingController(text: totalCount.toString());
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Edit Jaap Count'),
//         content: TextField(
//           controller: controller,
//           keyboardType: TextInputType.number,
//           decoration: const InputDecoration(
//             labelText: 'Total Count',
//             border: OutlineInputBorder(),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               final enteredValue = int.tryParse(controller.text);
//               if (enteredValue != null && enteredValue > 0) {
//                 setState(() {
//                   totalCount = enteredValue;
//                 });
//                 // Save the updated total count
//                 saveTotalCount(widget.dhikrId);
//               }
//               Navigator.pop(context);
//             },
//             child: const Text('Save'),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // Rest of the classes remain the same
// class MalaPainter extends CustomPainter {
//   final int currentCount;
//   final int totalCount;
//   final int currentVisibleIndexStart;
//   final double progress;
//
//   MalaPainter({
//     required this.currentCount,
//     required this.totalCount,
//     required this.currentVisibleIndexStart,
//     required this.progress,
//   });
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     if (currentCount == 0 || currentCount > totalCount) {
//       return;
//     }
//
//     final baseY = size.height * 0.75;
//     final beadCount = 9;
//     final arcWidth = size.width;
//     final arcHeight = 60.0;
//     final points = <Offset>[];
//
//     for (int i = 0; i < beadCount; i++) {
//       final t = i / (beadCount - 1);
//       final x = t * arcWidth;
//       final y = baseY - arcHeight * 2.5 * t * (1 - t);
//       points.add(Offset(x, y));
//     }
//
//     final stringPaint = Paint()
//       ..color = Colors.black
//       ..strokeWidth = 1.5
//       ..style = PaintingStyle.stroke;
//     for (int i = 0; i < points.length - 1; i++) {
//       canvas.drawLine(points[i], points[i + 1], stringPaint);
//     }
//
//     final bool isFillingPhase = currentCount > 0 && currentCount <= 9;
//
//     if (isFillingPhase) {
//       for (int i = 0; i < currentCount; i++) {
//         final beadIndex = 8 - i;
//
//         if (beadIndex > 0) {
//           final from = points[beadIndex];
//           final to = points[beadIndex - 1];
//           final animatedPos = Offset.lerp(from, to, progress)!;
//           _drawBead(canvas, animatedPos);
//         } else {
//           _drawBead(canvas, points[0]);
//         }
//       }
//     } else {
//       for (int i = 8; i > 0; i--) {
//         final from = points[i];
//         final to = points[i - 1];
//         final animatedPos = Offset.lerp(from, to, progress)!;
//
//         int beadDataIndex = currentVisibleIndexStart + i;
//         if (beadDataIndex < totalCount) {
//           _drawBead(canvas, animatedPos);
//         }
//       }
//
//       for (int i = 0; i < 1; i++) {
//         int beadDataIndex = currentVisibleIndexStart + i;
//         if (beadDataIndex < totalCount) {
//           _drawBead(canvas, points[i]);
//         }
//       }
//     }
//   }
//
//   void _drawBead(Canvas canvas, Offset center) {
//     const beadRadius = 16.0;
//
//     final shadowPaint = Paint()
//       ..color = Colors.black.withOpacity(0.25)
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
//     canvas.drawCircle(center + const Offset(2, 3), beadRadius, shadowPaint);
//
//     final beadPaint = Paint()
//       ..color = Colors.black
//       ..style = PaintingStyle.fill;
//     canvas.drawCircle(center, beadRadius, beadPaint);
//
//     final highlightPaint = Paint()
//       ..color = Colors.white.withOpacity(0.4)
//       ..style = PaintingStyle.fill;
//     canvas.drawCircle(
//         center - const Offset(5, 5), beadRadius * 0.25, highlightPaint);
//   }
//
//   @override
//   bool shouldRepaint(MalaPainter oldDelegate) {
//     return oldDelegate.currentCount != currentCount ||
//         oldDelegate.progress != progress ||
//         oldDelegate.currentVisibleIndexStart != currentVisibleIndexStart;
//   }
// }
//
// class MalaBeadAnimation extends StatefulWidget {
//   final int currentCount;
//   final int totalCount;
//
//   const MalaBeadAnimation({
//     Key? key,
//     required this.currentCount,
//     required this.totalCount,
//   }) : super(key: key);
//
//   @override
//   State<MalaBeadAnimation> createState() => _MalaBeadAnimationState();
// }
//
// class _MalaBeadAnimationState extends State<MalaBeadAnimation>
//     with TickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<double> _moveAnimation;
//   Animation<double> _animation = AlwaysStoppedAnimation(0.0);
//   int currentVisibleIndexStart = 0;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 400),
//     );
//
//     _moveAnimation = Tween<double>(begin: 5, end: 3).animate(
//       CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
//     );
//
//     _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
//
//     _controller.forward();
//   }
//
//   @override
//   void didUpdateWidget(covariant MalaBeadAnimation oldWidget) {
//     super.didUpdateWidget(oldWidget);
//
//     if (widget.currentCount != oldWidget.currentCount) {
//       _controller.forward(from: 0).then((_) {
//         setState(() {
//           currentVisibleIndexStart++;
//         });
//       });
//     }
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return AnimatedBuilder(
//       animation: _moveAnimation,
//       builder: (context, child) {
//         return CustomPaint(
//           painter: MalaPainter(
//             currentCount: widget.currentCount,
//             totalCount: widget.totalCount,
//             currentVisibleIndexStart: currentVisibleIndexStart,
//             progress: _animation.value,
//           ),
//           size: const Size(300, 300),
//         );
//       },
//     );
//   }
// }
//
// Future<void> logDhikrSession({
//   required int dhikrId,
//   required int sessionDuration, // in minutes
//   required int repetitions,
//   required String date,
// }) async {
//   try {
//     String token = await SharedPre.getStringValue(SharedPre.userToken);
//     final url = '${AppConstants.BASE_URL}/api/logDhikr';
//     final response = await http.post(
//       Uri.parse(url),
//       headers: {
//         'Authorization': 'Bearer $token',
//         'Content-Type': 'application/json',
//       },
//       body: jsonEncode({
//         'dhikr_id': dhikrId,
//         'session_duration': sessionDuration,
//         'repetitions': repetitions,
//         'date': date,
//       }),
//     );
//     print(
//         "ffgryryrytrtyrt${dhikrId}dfgdgdfgd${sessionDuration}repetation${repetitions}dfgdfgdgf${date}");
//     print("fsgfgdgd${response.body}");
//     if (response.statusCode == 200) {
//       print('Dhikr session logged successfully');
//       print('Response: ${response.body}');
//     } else {
//       print('Failed to log dhikr session: ${response.statusCode}');
//     }
//   } catch (e) {
//     print('Error logging dhikr session: $e');
//   }
// }
