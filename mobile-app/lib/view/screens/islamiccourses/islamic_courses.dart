import 'package:flutter/material.dart';
import 'package:chewie/chewie.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../../../controller/course_contrller.dart';
import '../../../controller/subscription_controller.dart';
import '../../../data/model/courseresponse.dart';
import '../../../data/repository/course_repo.dart';
import '../../../data/repository/subcription_repo.dart';
import '../../base/custom_app_bar.dart';
import '../contentlibrary/content_library.dart';
import '../library/course_list_screen.dart';

class EducationScreen extends StatefulWidget {
  final bool appBackButton;
  const EducationScreen({super.key, required this.appBackButton});
  // EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}
class _EducationScreenState extends State<EducationScreen> {
  final SubscriptionController subscriptionController =
      Get.put(SubscriptionController(subscriptionRepo: SubscriptionRepo()));

  late CourseController courseController;
  late List<CourseModel> courseList;
  late CourseModel selectedCourse;

  @override
  void initState() {
    super.initState();
    courseController = Get.put(CourseController(courseRepo: CourseRepo()));

    final args = Get.arguments;

    courseList = List<CourseModel>.from(args['courseList']);
    selectedCourse = args['selectedCourse'];
  }

  void updateSelectedCourse(CourseModel course) {
    setState(() {
      selectedCourse = course;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Courses".tr,
        isBackButtonExist: widget.appBackButton,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: MP4ChewiePlayer(videoUrl: selectedCourse.video ?? ''),
            ),
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.7,
                  children: courseList.map((course) {
                    return InkWell(
                      onTap: () => updateSelectedCourse(course),
                      child: BookCard(
                        title: course.enShortName ?? '',
                        author: course.arShortName ?? '',
                        imagePath: course.thumbnailImage ?? '',
                      ),
                    );
                  }).toList(),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class MP4ChewiePlayer extends StatefulWidget {
  final String videoUrl;

  const MP4ChewiePlayer({super.key, required this.videoUrl});

  @override
  State<MP4ChewiePlayer> createState() => _MP4ChewiePlayerState();
}

class _MP4ChewiePlayerState extends State<MP4ChewiePlayer> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  @override
  void didUpdateWidget(covariant MP4ChewiePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _initializePlayer();
    }
  }
  Future<void> _initializePlayer() async {
    await _chewieController?.pause();
    _chewieController?.dispose();
    await _videoPlayerController?.dispose();

    _videoPlayerController = VideoPlayerController.network(widget.videoUrl);
    await _videoPlayerController!.initialize();

    _videoPlayerController!.addListener(() async {
      if (_videoPlayerController!.value.position >=
              _videoPlayerController!.value.duration &&
          !_videoPlayerController!.value.isPlaying) {
        // Video has completed
        int courseId = Get.arguments['selectedCourse'].id ?? 0;
        String today = DateTime.now().toIso8601String().split('T').first;

        await logCourseProgress(
          courseId: courseId,
          completed: 1,
          completedAt: today,
        );
      }
    });

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController!,
      autoPlay: true,
      looping: false,
    );

    setState(() {});
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_chewieController != null &&
        _chewieController!.videoPlayerController.value.isInitialized) {
      return Chewie(controller: _chewieController!);
    } else {
      return const Center(
          child: CircularProgressIndicator(color: Colors.green));
    }
  }
}
