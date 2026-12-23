import 'package:audio_service/audio_service.dart';
import 'package:get/get.dart';
import '../data/model/response/custom_libarary_detail_model.dart';
import '../data/model/response/custom_library_model.dart';
import '../data/repository/content_library_repo.dart';
import '../helper/audio_service_helper.dart';

class LibraryController extends GetxController {
  final LibraryRepo repo = LibraryRepo();
  final RxBool isPlaying = false.obs;
  final AudioHandler _audioHandler = AudioServiceHelper.audioHandler;

  RxBool isLoading = false.obs;

  RxList<Data> books = <Data>[].obs; // full list
  RxList<Data> filteredBooks = <Data>[].obs; // filtered list for search

  Rx<customlibraryDetail> detail = customlibraryDetail().obs;

  @override
  void onInit() {
    super.onInit();
    fetchLibraryData();
  }

  void togglePlayPause() async {
    if (isPlaying.value) {
      await _audioHandler.pause();
    } else {
      await _audioHandler.play();
    }
  }

  void fetchLibraryData() async {
    isLoading.value = true;
    final data = await repo.getLibraryList();
    if (data != null && data.status == true) {
      books.assignAll(data.data!);
      filteredBooks.assignAll(data.data!); // initially same as full list
    }
    isLoading.value = false;
  }

  void fetchLibraryDetailData(dynamic id) async {
    isLoading.value = true;
    final response = await repo.getLibraryDetailList(id);
    if (response != null && response.status == true) {
      detail.value = response;
    }
    isLoading.value = false;
  }

  void filterBooks(String query) {
    if (query.isEmpty) {
      filteredBooks.assignAll(books);
    } else {
      filteredBooks.assignAll(
        books.where((book) =>
        book.enShortName?.toLowerCase().contains(query.toLowerCase()) ?? false
        ).toList(),
      );
    }
  }
}
