import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../../helper/auth_interceptor.dart';

// ─── Theme Colors (from your app palette) ────────────────────────────────────
// Primary dark green : Color(0xFF0D4634)
// Accent pink/magenta: Color(0xFFE91E8C)
// Background         : Color(0xFFF5F6FA)
// Icon badge bg      : Color(0xFFE8F5F0)  (light green tint)

// ─── Model ───────────────────────────────────────────────────────────────────

class FaqModel {
  final int id;
  final String question;
  final String answer;

  FaqModel({required this.id, required this.question, required this.answer});

  factory FaqModel.fromJson(Map<String, dynamic> json) => FaqModel(
        id: json['id'],
        question: json['question'] ?? '',
        answer: json['answer'] ?? '',
      );
}

// ─── Controller ──────────────────────────────────────────────────────────────

class FaqController extends GetxController {
  var isLoading = true.obs;
  var faqList = <FaqModel>[].obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchFaqs();
  }

  Future<void> fetchFaqs() async {
    try {
      isLoading(true);
      errorMessage('');

      var headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization':
            'Bearer 883|SGutmpFfCFyFfoI1uFB32qWJI9sLewDQ290Z5S6W1d12ef8a',
      };

      var dio = DioFactory.create();
      var response = await dio.request(
        'https://deendarinfo.com/api/faq-list',
        options: Options(method: 'GET', headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List items = data['data'] ?? [];
        faqList.assignAll(items.map((e) => FaqModel.fromJson(e)).toList());
      } else {
        errorMessage(response.statusMessage ?? 'Something went wrong');
      }
    } on DioException catch (e) {
      errorMessage(e.message ?? 'Network error occurred');
    } catch (e) {
      errorMessage('Unexpected error: $e');
    } finally {
      isLoading(false);
    }
  }
}

// ─── Screen ──────────────────────────────────────────────────────────────────

class FaqScreen extends StatelessWidget {
  FaqScreen({super.key});

  static const Color primaryColor = Color(0xFF0D4634); // dark green
  static const Color accentColor = Color(0xFFD79207); // pink magenta
  static const Color bgColor = Color(0xFFF5F6FA);
  static const Color iconBgColor = Color(0xFFE8F5F0); // light green tint

  @override
  Widget build(BuildContext context) {
    final FaqController controller = Get.put(FaqController());

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _buildCustomHeader(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: primaryColor),
                );
              }
              if (controller.errorMessage.isNotEmpty) {
                return _buildErrorState(
                    controller.errorMessage.value, controller);
              }
              if (controller.faqList.isEmpty) {
                return _buildEmptyState();
              }
              return RefreshIndicator(
                color: primaryColor,
                onRefresh: controller.fetchFaqs,
                child: ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  itemCount: controller.faqList.length,
                  itemBuilder: (context, index) => _FaqTile(
                    faq: controller.faqList[index],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Custom AppBar ─────────────────────────────────────────────────────────
  Widget _buildCustomHeader() {
    return Container(
      width: double.infinity,
      height: 120,
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/icon/appbarbackground.png'),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.3),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              'FAQ'.tr,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            Positioned(
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Error State ───────────────────────────────────────────────────────────
  Widget _buildErrorState(String message, FaqController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: controller.fetchFaqs,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Empty State ───────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.quiz_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No FAQs available',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── FAQ Tile ─────────────────────────────────────────────────────────────────

class _FaqTile extends StatefulWidget {
  final FaqModel faq;
  const _FaqTile({required this.faq});

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile>
    with SingleTickerProviderStateMixin {
  static const Color primaryColor = Color(0xFF0D4634); // dark green
  static const Color accentColor = Color(0xFFD79207); // pink magenta
  static const Color iconBgColor = Color(0xFFE8F5F0); // light green tint

  bool _isExpanded = false;
  AnimationController? _animController;
  Animation<double>? _expandAnimation;
  Animation<double>? _rotateAnimation;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _expandAnimation = CurvedAnimation(
      parent: _animController!,
      curve: Curves.easeInOut,
    );

    _rotateAnimation = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _animController!, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController?.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      _isExpanded ? _animController?.forward() : _animController?.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: _isExpanded
              ? primaryColor.withValues(alpha: 0.30)
              : Colors.transparent,
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            // ── Question Row ─────────────────────────────────────────────
            InkWell(
              onTap: _toggle,
              splashColor: primaryColor.withValues(alpha: 0.05),
              highlightColor: primaryColor.withValues(alpha: 0.03),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  children: [
                    // Icon badge — light green bg, dark green icon
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _isExpanded ? primaryColor : iconBgColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.bookmark_rounded,
                          size: 20,
                          color: _isExpanded ? Colors.white : primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Question text — dark green (matching reference image)
                    Expanded(
                      child: Text(
                        widget.faq.question,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: primaryColor,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Chevron — pink when open, grey when closed
                    RotationTransition(
                      turns: _rotateAnimation ?? AlwaysStoppedAnimation(0),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 26,
                        color:
                            _isExpanded ? accentColor : const Color(0xFF9E9E9E),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Answer (animated expand) ─────────────────────────────────
            SizeTransition(
              sizeFactor: _expandAnimation ?? AlwaysStoppedAnimation(0),
              axisAlignment: -1,
              child: Column(
                children: [
                  // Subtle green divider
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    color: iconBgColor,
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                    color: const Color(0xFFF0FAF6), // very light green bg
                    child: Text(
                      widget.faq.answer,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF4B5563),
                        height: 1.65,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
