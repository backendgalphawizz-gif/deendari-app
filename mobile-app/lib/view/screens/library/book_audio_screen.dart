// audio_player_screen.dart
import 'dart:io';
import 'package:audio_service/audio_service.dart';
import 'package:deenverse/view/screens/library/pdf_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import '../../../data/model/response/custom_library_model.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../controller/content_library.dart';
import '../../../data/model/response/custom_libarary_detail_model.dart';
import '../../../helper/audio_service_helper.dart';
import '../../../theme/app_color.dart';
import '../../../theme/dark_theme.dart';

class AudioPlayerScreen extends StatefulWidget {
  final dynamic id;
  final dynamic audio;

  const AudioPlayerScreen({super.key, required this.id, required this.audio});

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  final LibraryController controller = Get.put(LibraryController());
  bool isPlaying = false;
  final AudioHandler _audioHandler = AudioServiceHelper.audioHandler;

  double sliderValue = 0.3;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchLibraryDetailData(widget.id);
    });
  }

  int currentIndex = 0;
  List<Data> audioList = [];

  void playPrevious() {
    if (currentIndex > 0) {
      currentIndex--;
      playCurrentAudio();
    }
  }

  void playNext() {
    if (currentIndex < audioList.length - 1) {
      currentIndex++;
      playCurrentAudio();
    }
  }

  Future<void> playCurrentAudio() async {
    final currentAudio = audioList[currentIndex];

    if (currentAudio.audio == null || currentAudio.audio!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Audio URL is invalid.")),
      );
      return;
    }

    try {
      await player.setUrl(currentAudio.audio!);
      await player.play();
      setState(() {
        isPlaying = true;
      });
    } catch (e) {
      print("🔴 Audio playback error: $e");
    }
  }

  final player = AudioPlayer(); // from just_audio

  Future<void> toggleIcon(String url) async {
    print("🔊 Playing audio from: $url");
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Audio URL is empty or invalid.")),
      );
      return;
    }

    try {
      if (isPlaying) {
        await player.pause();
        if (mounted)
          setState(() {
            isPlaying = false;
          });
      } else {
        await player.setUrl(url);
        if (mounted)
          setState(() {
            isPlaying = true;
          });
        await player.play();
      }

      print("🔊 Playing audio from: $url");
    } catch (e) {
      print("🔴 Audio playback error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to play audio.")),
      );
    }
  }

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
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
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator(color: Colors.green));
        }

        final data = controller.detail.value;
        final audio = data.datas;

        return Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(audio?.thumbnailImage ?? ''),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            DraggableScrollableSheet(
              initialChildSize: 0.32,
              minChildSize: 0.32,
              maxChildSize: 0.95,
              builder: (context, scrollController) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColor.primary.withOpacity(0.9),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Slider(
                        //   value: sliderValue,
                        //   min: 0,
                        //   max: 1,
                        //   onChanged: (val) => setState(() => sliderValue = val),
                        //   activeColor: Colors.white,
                        //   inactiveColor: Colors.white54,
                        // ),
                        SizedBox(
                          height: 20,
                        ),
                        Center(
                          child: Column(
                            children: [
                              Text(audio?.enShortName ?? '',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600)),
                              SizedBox(height: 4),
                              Text(audio?.arShortName ?? '',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 14)),
                            ],
                          ),
                        ),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                  color: Colors.white, shape: BoxShape.circle),
                              padding: EdgeInsets.all(14),
                              child: GestureDetector(
                                onTap: () => toggleIcon(audio?.audio ?? ''),
                                child: Icon(
                                    isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 32,
                                    color: Color(0xFF074A52)),
                              ),
                            ),
                          ],
                        ),
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.spaceAround,
                        //   children: [
                        //     GestureDetector(
                        //       onTap: playPrevious,
                        //       child: Icon(Icons.skip_previous_rounded, color: Colors.white, size: 32),
                        //     ),
                        //     Container(
                        //       decoration: BoxDecoration(
                        //         color: Colors.white,
                        //         shape: BoxShape.circle,
                        //       ),
                        //       padding: EdgeInsets.all(14),
                        //       child: GestureDetector(
                        //         onTap: () {
                        //           if (isPlaying) {
                        //             player.pause();
                        //             setState(() => isPlaying = false);
                        //           } else {
                        //             playCurrentAudio();
                        //           }
                        //         },
                        //         child: Icon(
                        //           isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        //           size: 32,
                        //           color: Color(0xFF074A52),
                        //         ),
                        //       ),
                        //     ),
                        //     GestureDetector(
                        //       onTap: playNext,
                        //       child: Icon(Icons.skip_next_rounded, color: Colors.white, size: 32),
                        //     ),
                        //   ],
                        // ),

                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                final pdfUrl = audio?.pdf ?? '';

                                if (pdfUrl.isNotEmpty) {
                                  Share.share('Check out this PDF:\n$pdfUrl');
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text("PDF URL not available.")),
                                  );
                                }
                              },
                              child: Icon(Icons.share,
                                  color: Colors.white, size: 28),
                            ),
                            GestureDetector(
                              onTap: () async {
                                final pdfUrl = audio?.pdf ?? '';

                                if (pdfUrl.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            "PDF not available or invalid.")),
                                  );
                                  return;
                                }

                                downloadPdf(pdfUrl, context);
                              },
                              child: isLoading
                                  ? Center(
                                      child: Container(
                                          margin: EdgeInsets.only(right: 5),
                                          height: 25,
                                          width: 25,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                          )),
                                    )
                                  : Icon(Icons.picture_as_pdf,
                                      color: Colors.white, size: 28),
                            )
                          ],
                        ),
                        SizedBox(height: 24),
                        Container(
                            width: MediaQuery.of(context).size.width * 0.9,
                            height: 1,
                            color: Colors.white30),
                        SizedBox(height: 24),
                        Text("lyrics",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        SizedBox(height: 12),
                        Text(audio?.enShortName ?? '',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                height: 1.4)),
                        SizedBox(height: 18),
                        Text(audio?.arShortName ?? '',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                height: 1.4)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      }),
    );
  }

  Future<void> downloadPdf(String pdfUrl, BuildContext context) async {
    try {
      // var status = await Permission.storage.request();
      // if (!status.isGranted) {
      //   print('PrintData:_______PDF downloaded to akfjhask_____');
      //
      //   if (!mounted) return;
      //
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     SnackBar(content: Text("Storage permission required}")),
      //   );
      //   return;
      // }

      setState(() {
        isLoading = true;
      });
      String fileName = pdfUrl.split('/').last;

      final response = await http.get(Uri.parse(pdfUrl));

      if (response.statusCode == 200) {
        Directory? directory;

        if (Platform.isAndroid) {
          directory = await getExternalStorageDirectory();

          //directory = Directory("/storage/emulated/0/Download");
        } else {
          directory = await getApplicationDocumentsDirectory();
        }

        File file = File("${directory?.path}/$fileName");

        await file.writeAsBytes(response.bodyBytes);

        Get.to(PDFScreen(
          path: file.path,
        ));

        // if (!mounted) return;
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text("PDF downloaded")),
        // );
      } else {
        print("Download failed: ${response.statusCode}");
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print("Download error: $e");
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    player.dispose();
  }
}
