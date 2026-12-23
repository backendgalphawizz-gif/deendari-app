import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FullDuaScreen extends StatelessWidget {
  final dynamic dua; // Aapka 'TodayDuaModel' yahan pass hoga

  const FullDuaScreen({super.key, required this.dua});

  @override
  Widget build(BuildContext context) {
    final String type = dua?.type?.toString() ?? 'text';
    final bool isImage = type == 'image' &&
        dua?.image != null &&
        dua!.image.toString().isNotEmpty;

    // TEXT mode fields
    final arFullName =
        dua?.arFullName ?? 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً';
    final enFullName = dua?.enFullName ??
        '"Our Lord, give us in this world [that which is] good..."';
    final shortRef =
        dua?.enShortName?.toString().toUpperCase() ?? "SURAH AL-BAQARAH: 201";

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ─── Custom Header (Exactly as you requested) ───
          _buildHeader(context),

          // ─── Scrollable Content ───
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
              child: isImage
                  // ── IMAGE type ──────────────────────────────────────────
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        dua!.image.toString(),
                        width: double.infinity,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          height: 200,
                          color: const Color(0xFF065B24).withValues(alpha: 0.1),
                          child: const Center(
                            child: Icon(Icons.broken_image,
                                color: Color(0xFF065B24), size: 48),
                          ),
                        ),
                        loadingBuilder: (_, child, progress) => progress == null
                            ? child
                            : SizedBox(
                                height: 200,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: const Color(0xFF065B24),
                                    value: progress.expectedTotalBytes != null
                                        ? progress.cumulativeBytesLoaded /
                                            progress.expectedTotalBytes!
                                        : null,
                                  ),
                                ),
                              ),
                      ),
                    )
                  // ── TEXT type ──────────────────────────────────────────
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Card (Like Homepage)
                        _buildTopImageCard(arFullName, enFullName),

                        const SizedBox(height: 20),

                        // Reference Title
                        Center(
                          child: Text(
                            shortRef,
                            style: const TextStyle(
                              color: Color(0xFF0FB473),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),

                        // const SizedBox(height: 30),

                        // Big Arabic Text
                        Center(
                          child: Text(
                            arFullName,
                            textAlign: TextAlign.center,
                            textDirection: ui.TextDirection.rtl,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              height: 1.8,
                              color: Colors.black,
                            ),
                          ),
                        ),

                        // const SizedBox(height: 40),

                        // Translation Label
                        // Text(
                        //   "TRANSLATION".tr,
                        //   style: const TextStyle(
                        //     color: Color(0xFF0FB473),
                        //     fontSize: 13,
                        //     fontWeight: FontWeight.bold,
                        //   ),
                        // ),

                        // const SizedBox(height: 12),

                        // English Translation Text
                        Text(
                          enFullName,
                          style: const TextStyle(
                            fontSize: 17,
                            height: 1.6,
                            color: Colors.black87,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // Aapka manga hua Header style
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/icon/appbarbackground.png'),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 4)),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Stack(alignment: Alignment.center, children: [
            Positioned(
              left: 4,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.black, size: 22),
                onPressed: () => Get.back(),
              ),
            ),
            Text(
              "Dua".tr,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildTopImageCard(String ar, String en) {
    final isUr = Get.locale?.languageCode == 'ur';
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          Image.asset(
            'assets/icon/duabackground.png',
            width: double.infinity,
            height: 140,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(height: 140, color: const Color(0xFF065B24)),
          ),
          Container(
            height: 140,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withValues(alpha: 0.7),
                  Colors.black.withValues(alpha: 0.3)
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                // Align to left by default; align to right when Urdu is selected
                crossAxisAlignment:
                    isUr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Arabic text should always be RTL, but its visual position
                  // (left/right) is controlled by the Column alignment above.
                  Text(
                    ar,
                    maxLines: 2,
                    textDirection: ui.TextDirection.rtl,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    en,
                    maxLines: 2,
                    // English translation aligns left normally, but when Urdu
                    // is selected we align it to the right to match UX request.
                    textAlign: isUr ? TextAlign.right : TextAlign.left,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
