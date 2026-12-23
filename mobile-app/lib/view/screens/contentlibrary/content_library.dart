import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../controller/content_library.dart';
import '../library/book_audio_screen.dart';

class ContentLibrary extends StatelessWidget {
  final LibraryController controller = Get.put(LibraryController());
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Library',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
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
          return const Center(
              child: CircularProgressIndicator(color: Colors.green));
        }

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              // 🔍 Search bar
              TextField(
                controller: searchController,
                onChanged: controller.filterBooks,
                decoration: InputDecoration(
                  hintText: 'Search by title',
                  prefixIcon: const Icon(Icons.search),
                  // suffixIcon: IconButton(
                  //   icon: const Icon(Icons.clear),
                  //   onPressed: () {
                  //     searchController.clear();
                  //     controller.filterBooks('');
                  //   },
                  // ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
              const SizedBox(height: 10),

              // 🟦 Book grid
              Expanded(
                child: GridView.builder(
                  itemCount: controller.filteredBooks.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final book = controller.filteredBooks[index];
                    return InkWell(
                      onTap: () {
                        Get.to(() =>
                            AudioPlayerScreen(id: book.id, audio: book.pdf));
                      },
                      child: BookCard(
                        title: book.enShortName ?? 'No Title',
                        author: 'Elfen Renner',
                        imagePath: book.thumbnailImage.toString(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }),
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
          // AspectRatio(
          //   aspectRatio: 4 / 4,
          //   child: Padding(
          //     padding: const EdgeInsets.only(top: 16.0, left: 10, right: 10),
          //     child: ClipRRect(
          //       // borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          //       child: Image.network(
          //         imagePath,
          //         fit: BoxFit.cover,
          //       ),
          //     ),
          //   ),
          // ),
          AspectRatio(
            aspectRatio: 4 / 4,
            child: Padding(
              padding: const EdgeInsets.only(top: 16.0, left: 10, right: 10),
              child: ClipRRect(
                child: Image.network(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/icon/mosque.jpg', // Replace with your local dummy image path
                      fit: BoxFit.cover,
                    );
                  },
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
