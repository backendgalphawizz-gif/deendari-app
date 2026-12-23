import 'dart:async';
import 'dart:convert';

import 'package:deenverse/view/screens/nearby_mosque/request_to_join_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../../data/model/membership_model.dart';
import '../../../data/model/membershippayment_model.dart';
import '../../../data/model/mosque_model.dart';
import '../../../data/model/response/MosqueTimeModel.dart';
import '../../../helper/auth_service.dart';
import '../../../util/app_constants.dart';
import '../../../util/shard_prefrences.dart';
import '../../primartbutton/primary_button.dart';
import '../../../helper/donation_agreement_gate.dart';
import 'membership_detail_screen.dart';
import '../../base/custom_snackbar.dart';

const Color _kGreen = Color(0xFF065B24);
const Color _kGold = Color(0xFFD79207);

class MosqueDetailScreen extends StatefulWidget {
  final MosqueModel mosque;
  final MosqueTimeModel? mosqueTime;
  final bool? isrequest;
  final bool? isApproved;
  final int? showPrayerTime;

  MosqueDetailScreen(
      {super.key,
      required this.mosque,
      required this.mosqueTime,
      this.isrequest,
      this.showPrayerTime,
      this.isApproved});

  @override
  State<MosqueDetailScreen> createState() => _MosqueDetailScreenState();
}

class _MosqueDetailScreenState extends State<MosqueDetailScreen> {
  bool _descExpanded = false;
  int _currentBannerIndex = 0;
  bool _isLoadingMembership = false;
  final PageController _bannerController = PageController();
  Timer? _bannerTimer;
  // validated banners (only those that successfully load)
  List<String> _validBannerImages = [];
  bool _bannerValidated = false;

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  void _startBannerAutoSlide() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted ||
          _validBannerImages.length <= 1 ||
          !_bannerController.hasClients) {
        return;
      }
      final position = _bannerController.position;
      if (!position.hasContentDimensions || position.viewportDimension == 0) {
        return;
      }
      final current = _bannerController.page?.round() ?? _currentBannerIndex;
      final next = (current + 1) % _validBannerImages.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    // Kick off banner validation — don't block UI; once validated we'll setState
    _checkBannerImages();
  }

  Future<void> _checkBannerImages() async {
    final candidates = _bannerImages;
    final List<String> ok = [];
    for (final raw in candidates) {
      final url = raw.toString().trim();
      if (url.isEmpty) continue;
      try {
        // Asset paths — considered valid
        if (url.startsWith('assets/') || url.startsWith('asset/')) {
          ok.add(url);
          continue;
        }

        final uri = Uri.tryParse(url);
        if (uri == null) continue;

        // Try a quick HEAD request, fallback to GET if HEAD unsupported
        final resp = await http.head(uri).timeout(const Duration(seconds: 5));
        if (resp.statusCode >= 200 && resp.statusCode < 400) {
          ok.add(url);
          continue;
        }
        // Some servers reject HEAD; try a small GET
        final g = await http.get(uri).timeout(const Duration(seconds: 5));
        if (g.statusCode >= 200 && g.statusCode < 400) {
          ok.add(url);
          continue;
        }
      } catch (_) {
        // ignore and treat as invalid
        continue;
      }
    }

    if (mounted) {
      setState(() {
        _validBannerImages = ok;
        _bannerValidated = true;
      });
      if (ok.length > 1) _startBannerAutoSlide();
    }
  }

  Future<void> _launchURL(Uri url) async {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  /// Build list of banner image URLs — use mosque imageUrl if available,
  /// else return empty list so no static fallback is displayed.
  List<String> get _bannerImages {
    if (widget.mosque.imageUrl != null &&
        widget.mosque.imageUrl.toString().isNotEmpty) {
      return [widget.mosque.imageUrl.toString()];
    }
    // No dynamic image available — return empty list so UI shows no banner
    return <String>[];
  }

  @override
  Widget build(BuildContext context) {
    print('isRequest:_____${widget.mosque.isRequest}______');
    print('isApproved:_____${widget.mosque.isApproved}______');
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            _buildCustomHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Full banner ──────────────────────────────────────────

                    _buildBannerSection(),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Mosque name + address ──────────────────────────
                          _buildNameAddressBlock(),
                          const SizedBox(height: 20),

                          // ── Prayer Times table ─────────────────────────────
                          widget.showPrayerTime == 1
                              ? _buildPrayerTimesTable()
                              : SizedBox(),
                          const SizedBox(height: 20),

                          // ── About Trust ────────────────────────────────────
                          _buildAboutSection(),
                          const SizedBox(height: 16),

                          // ── Trust Type chips ───────────────────────────────
                          _buildTrustTypeSection(),

                          // ── Donation Category chips ────────────────────────
                          _buildDonationCategorySection(),

                          // ── Rejection reason (if rejected) ────────────────
                          _buildRejectionSection(),

                          // ── Pending approval tagline ───────────────────────
                          _buildPendingApprovalTag(),

                          const SizedBox(height: 20),

                          // ── Membership Overview ────────────────────────────
                          widget.isApproved == true
                              ? _buildMembershipCard()
                              : SizedBox(),

                          const SizedBox(height: 20),

                          // ── Donation banner ────────────────────────────────
                          _buildDonationBanner(),
                          const SizedBox(height: 20),

                          // ── Location ───────────────────────────────────────
                          _buildLocationSection(),
                          const SizedBox(height: 20),

                          // ── Request To Join ────────────────────────────────
                          // PrimaryBtn(
                          //   title: "Request To Join".tr,
                          //   onPressed: () => Get.to(() =>
                          //       RequestToJoinScreen(mosqueId: widget.mosque.id)),
                          // ),
                          widget.isrequest == false
                              ? PrimaryBtn(
                                  title: "Request To Join".tr,
                                  onPressed: () => Get.to(() =>
                                      RequestToJoinScreen(
                                          mosqueId: widget.mosque.id)),
                                )
                              : const SizedBox(height: 30),
                          SizedBox(
                            height: 50,
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // HEADER  – appbarbackground.png + mosque name + back + star
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildCustomHeader() {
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
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Back button
              Positioned(
                left: 4,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Colors.black, size: 22),
                  onPressed: () => Get.back(),
                ),
              ),
              // Mosque name as title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 52),
                child: Text(
                  widget.mosque.name?.toString() ?? "Trust Details".tr,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              // Star / favourite
              // Positioned(
              //   right: 12,
              //   child: Icon(Icons.star, color: Colors.amber, size: 28),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // FULL BANNER – scrollable PageView with dots when multiple images
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildBannerSection() {
    // While validation is pending, don't reserve space
    if (!_bannerValidated) return const SizedBox.shrink();

    // If there are no valid banners, hide the section entirely
    if (_validBannerImages.isEmpty) return const SizedBox.shrink();

    final images = _validBannerImages;
    final hasMultiple = images.length > 1;

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        SizedBox(
          height: 220,
          child: hasMultiple
              ? PageView.builder(
                  controller: _bannerController,
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => _currentBannerIndex = i),
                  itemBuilder: (_, i) => _bannerImage(images[i]),
                )
              : _bannerImage(images.first),
        ),
        // Dots – only when multiple images
        if (hasMultiple)
          Positioned(
            bottom: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                images.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _currentBannerIndex ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _currentBannerIndex
                        ? _kGold
                        : Colors.white.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _bannerImage(String? url) {
    // Always expect a non-null url here because _buildBannerSection returns early
    // when there are no images. But guard defensively.
    if (url == null || url.isEmpty) return const SizedBox.shrink();

    // Wrap with GestureDetector to open full-screen viewer on tap.
    return GestureDetector(
      onTap: () {
        // Navigate to a full-screen viewer with Hero animation
        Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => FullScreenImageViewer(imageUrl: url)));
      },
      child: Hero(
        tag: url,
        child: Image.network(
          url,
          width: double.infinity,
          height: 220,
          fit: BoxFit.cover,
          // If the network image fails, show a placeholder box
          errorBuilder: (_, __, ___) => Container(
            width: double.infinity,
            height: 220,
            color: Colors.grey.shade200,
            child: const Icon(Icons.broken_image, size: 56, color: Colors.grey),
          ),
        ),
      ),
    );
  }

  // Full screen image viewer (zoomable) used when a banner is tapped.
  // Placed here for simplicity; can be moved to separate file if desired.
  Widget FullScreenImageViewer({required String imageUrl}) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Hero(
                tag: imageUrl,
                child: InteractiveViewer(
                  panEnabled: true,
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image,
                      color: Colors.white54,
                      size: 64,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // MOSQUE NAME + ADDRESS block (below banner)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildNameAddressBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.mosque.name?.toString() ?? '',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.location_on, color: _kGreen, size: 16),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                widget.mosque.address?.toString() ?? '',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PRAYER TIMES TABLE — exact image design: dark-green header + alternating rows
  // ═══════════════════════════════════════════════════════════════════════════

  static const Color _tableHeaderBg = Color(0xFF1A5C32);
  static const Color _tableRowEven = Color(0xFFF0F7F2);
  static const Color _tableRowOdd = Color(0xFFF0F7F2);
  static const Color _prayerNameClr = Color(0xFF1A5C32);
  static const Color _timeClr = Color(0xFF333333);
  static const Color _dashClr = Color(0xFF9E9E9E);
  static const Color _borderClr = Color(0xFFDDEAE2);

  Widget _buildPrayerTimesTable() {
    final m = widget.mosque;
    // Determine if current locale is RTL (Urdu or Arabic)
    final String currentLang = (Get.locale?.languageCode ??
            Localizations.localeOf(context).languageCode)
        .toLowerCase();
    final bool isRtl = currentLang == 'ur' || currentLang == 'ar';

    // Helper: null/empty → "--"
    String t(String? v) => (v == null || v.trim().isEmpty) ? '--' : v.trim();

    // All 10 rows, fully dynamic
    final rows = <Map<String, String>>[
      {
        "name": "fajr",
        "azaan": t(m.fajrAzaan),
        "jamaat": t(m.fajrJamaat),
        "akhri": t(m.fajrAkhiri)
      },
      {
        "name": "dhuhr",
        "azaan": t(m.dhuhrAzaan),
        "jamaat": t(m.dhuhrJamaat),
        "akhri": t(m.dhuhrAkhiri)
      },
      {
        "name": "asr",
        "azaan": t(m.asrAzaan),
        "jamaat": t(m.asrJamaat),
        "akhri": t(m.asrAkhiri)
      },
      {
        "name": "maghrib",
        "azaan": t(m.maghribAzaan),
        "jamaat": t(m.maghribJamaat),
        "akhri": t(m.maghribAkhiri)
      },
      {
        "name": "isha",
        "azaan": t(m.ishaAzaan),
        "jamaat": t(m.ishaJamaat),
        "akhri": t(m.ishaAkhiri)
      },
      {
        "name": "jummah",
        "azaan": t(m.jummahAzaan),
        "jamaat": t(m.jummahJamaat),
        "akhri": t(m.jummahAkhiri)
      },
      {
        "name": "subah sadik",
        "azaan": t(m.sadik),
        "jamaat": "--",
        "akhri": "--"
      },
      {"name": "ishraq", "azaan": t(m.ishraq), "jamaat": "--", "akhri": "--"},
      {"name": "sahari", "azaan": t(m.sahari), "jamaat": "--", "akhri": "--"},
      {"name": "iftari", "azaan": t(m.iftari), "jamaat": "--", "akhri": "--"},
    ];

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Column(
        crossAxisAlignment:
            isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // ── Section title ──────────────────────────────────────────────────
          Text(
            "Prayer Timings".tr,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 12),
          // ── Table container with rounded corners + border ──────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: _borderClr, width: 1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  // ── Header row ─────────────────────────────────────────────
                  _tableHeaderRow(isRtl),

                  // ── Data rows ──────────────────────────────────────────────
                  ...rows.asMap().entries.map((e) {
                    final isLast = e.key == rows.length - 1;
                    return _tableDataRow(e.value,
                        isEven: e.key.isEven, isLast: isLast);
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Dark-green header: PRAYER | AZAAN | JAMAAT | AKHRI WAQT
  Widget _tableHeaderRow(bool isRtl) {
    return Container(
      color: _tableHeaderBg,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      child: Row(
        children: [
          // prayer column should align to start depending on locale
          _thCell("prayer",
              flex: 3, align: isRtl ? TextAlign.right : TextAlign.left),
          _thCell("azaan", flex: 2),
          _thCell("jamaat", flex: 2),
          _thCell("akhri Vakat", flex: 3),
        ],
      ),
    );
  }

  Widget _thCell(String label,
      {int flex = 2, TextAlign align = TextAlign.center}) {
    return Expanded(
      flex: flex,
      child: Text(
        label.tr,
        textAlign: align,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  /// Single data row — alternating background, bottom divider
  Widget _tableDataRow(
    Map<String, String> data, {
    required bool isEven,
    required bool isLast,
  }) {
    return
        //   Container(
        //   color: isEven ? _tableRowEven : _tableRowOdd,
        //   padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
        //   decoration: BoxDecoration(
        //     border: isLast
        //         ? null
        //         : const Border(
        //             bottom: BorderSide(color: _borderClr, width: 1),
        //           ),
        //   ),
        //   child: Row(
        //     children: [
        //       // Prayer name — bold green
        //       Expanded(
        //         flex: 3,
        //         child: Text(
        //           data['name']!.tr,
        //           style: const TextStyle(
        //             color: _prayerNameClr,
        //             fontWeight: FontWeight.w700,
        //             fontSize: 13.5,
        //           ),
        //         ),
        //       ),
        //       // Azaan
        //       _tdCell(data['azaan']!, flex: 2),
        //       // Jamaat
        //       _tdCell(data['jamaat']!, flex: 2),
        //       // Akhri Waqt
        //       _tdCell(data['akhri']!, flex: 3),
        //     ],
        //   ),
        // );
        // ✅ FIXED — color moved inside BoxDecoration
        Container(
      decoration: BoxDecoration(
        color: isEven ? _tableRowEven : _tableRowOdd, // ← moved here
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: _borderClr, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
      child: Row(
        children: [
          // Prayer name — bold green (use start alignment so RTL works)
          Expanded(
            flex: 3,
            child: Text(
              data['name']!.tr,
              textAlign: TextAlign.start,
              style: const TextStyle(
                color: _prayerNameClr,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ),
          // Azaan
          _tdCell(data['azaan']!, flex: 2),
          // Jamaat
          _tdCell(data['jamaat']!, flex: 2),
          // Akhri Waqt
          _tdCell(data['akhri']!, flex: 3),
        ],
      ),
    );
  }

  Widget _tdCell(String val, {int flex = 2}) {
    final isDash = val == '--';
    return Expanded(
      flex: flex,
      child: Text(
        val,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.5,
          color: isDash ? _dashClr : _timeClr,
          fontWeight: isDash ? FontWeight.normal : FontWeight.w500,
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // ABOUT TRUST  – 2 lines collapse, view more / less toggle
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildAboutSection() {
    final desc = widget.mosque.description?.toString() ??
        "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.";

    // Check if text overflows 2 lines (approx via character count or LayoutBuilder)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "About Trust".tr,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(builder: (ctx, constraints) {
          final tp = TextPainter(
            text: TextSpan(
              text: desc,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).textTheme.bodyMedium?.color,
                height: 1.5,
              ),
            ),
            maxLines: 2,
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: constraints.maxWidth);

          final isOverflow = tp.didExceedMaxLines;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                desc,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                  height: 1.5,
                ),
                maxLines: _descExpanded ? null : 2,
                overflow: _descExpanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
              ),
              if (isOverflow)
                GestureDetector(
                  onTap: () => setState(() => _descExpanded = !_descExpanded),
                  child: Text(
                    _descExpanded ? "View Less".tr : "View More".tr,
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // MEMBERSHIP OVERVIEW CARD  — dynamic data from model

  Widget _buildMembershipCard() {
    print('studdg:_____${widget.mosque.isApproved}______');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ──────────────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                "Active Status".tr,
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Membership Overview".tr,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 8),

          // ── Active Status dot ────────────────────────────────────────────
          const Divider(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Monthly Contribution".tr,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              Text(
                widget.mosque.monthlyFee != null
                    ? "₹${widget.mosque.monthlyFee!.toStringAsFixed(0)}"
                    : "₹--",
              ),
            ],
          ),
          // const Divider(height: 20),
          SizedBox(
            height: 30,
          ),

          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     Text(
          //       "Next Payment".tr,
          //       style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          //     ),
          //     Text(
          //       m.paymentDetails?.nextPaymentDate ?? "",
          //     ),
          //   ],
          // ),
          // const SizedBox(height: 8),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     Text(
          //       "Payment Status".tr,
          //       style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          //     ),
          //     Container(
          //       padding:
          //           const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          //       decoration: BoxDecoration(
          //         color: _getPaymentStatusColor(m.paymentDetails?.status),
          //         borderRadius: BorderRadius.circular(20),
          //       ),
          //       child: Text(
          //         _getPaymentStatusText(m.paymentDetails?.status),
          //         style: TextStyle(
          //           fontSize: 12,
          //           fontWeight: FontWeight.w600,
          //           color: _getPaymentStatusTextColor(m.paymentDetails?.status),
          //         ),
          //       ),
          //     ),
          //   ],
          // ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoadingMembership
                  ? null
                  : () async {
                      setState(() {
                        _isLoadingMembership = true;
                      });
                      final detail =
                          await _fetchMembershipDetail(widget.mosque.id);
                      if (mounted) {
                        setState(() {
                          _isLoadingMembership = false;
                        });
                        if (detail != null) {
                          Get.to(
                              () => MembershipDetailScreen(membership: detail));
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: _kGreen,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _isLoadingMembership
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : Text(
                      "Membership Detail".tr,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Membership Detail API ────────────────────────────────────────────────────
  Future<MembershipModel?> _fetchMembershipDetail(int mosqueId) async {
    try {
      final token = await SharedPre.getStringValue(SharedPre.userToken);
      if (token.isEmpty) return null;

      final uri = Uri.parse("${AppConstants.BASE_URL}/api/trust/my");

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 401 || response.statusCode == 403) {
        AuthService.handleUnauthorized();
        return null;
      }
      if (response.statusCode == 200) {
        // Parse safely – avoid direct as-cast so List<dynamic> in trust_type
        // never causes "is not a subtype of String?" crash.
        final dynamic rawBody = jsonDecode(response.body);
        if (rawBody is! Map) {
          showCustomSnackBarWithTitle("Error".tr, "Unexpected response format");
          return null;
        }
        final Map<String, dynamic> body = Map<String, dynamic>.from(rawBody);

        // The endpoint returns either { "trusts": [...] } or
        // { "data": { "trusts": [...] } } – handle both.
        List<dynamic> rawTrusts = [];
        if (body['trusts'] is List) {
          rawTrusts = body['trusts'] as List<dynamic>;
        } else if (body['data'] is Map) {
          final data = Map<String, dynamic>.from(body['data'] as Map);
          if (data['trusts'] is List) {
            rawTrusts = data['trusts'] as List<dynamic>;
          }
        }

        // Find the trust whose id matches mosqueId
        Map<String, dynamic>? trustJson;
        for (final t in rawTrusts) {
          if (t is Map) {
            final m = Map<String, dynamic>.from(t);
            if (m['id'] == mosqueId) {
              trustJson = m;
              break;
            }
          }
        }

        if (trustJson == null) {
          showCustomSnackBarWithTitle("Error".tr, "Membership data not found");
          return null;
        }

        // Build MembershipModel from the raw trust map (same as MyTrustsPage)
        TrustModel trust;
        try {
          trust = TrustModel.fromJson(trustJson);
        } catch (_) {
          // Fallback: build a minimal MembershipModel directly from raw map
          return MembershipModel(
            trustId: (trustJson['id'] as int?) ?? mosqueId,
            trustCode: trustJson['trust_id']?.toString(),
            name: trustJson['name']?.toString(),
            displayName: trustJson['display_name']?.toString(),
            imageUrl: MosqueModel.resolveImageUrl(trustJson['image_url']),
            city: trustJson['city']?.toString(),
            state: trustJson['state']?.toString(),
            address: trustJson['address']?.toString(),
            monthlyFee:
                double.tryParse(trustJson['monthly_fee']?.toString() ?? ''),
            familyMembers: const [],
            paymentHistory: const [],
          );
        }

        return MembershipModel(
          trustId: trust.id,
          trustCode: trust.trustId,
          name: trust.name,
          displayName: trust.displayName,
          imageUrl: trust.imageUrl,
          city: trust.location.city,
          state: trust.location.state,
          address: trust.location.address,
          monthlyFee: trust.paymentSummary.monthlyFee,
          monthlyContribution: trust.paymentSummary.monthlyFee,
          monthsCount: trust.paymentSummary.monthsCount,
          totalAmountPaid: trust.paymentSummary.totalPaid,
          totalAmountDue: trust.paymentSummary.totalDue,
          balanceAmount: trust.paymentSummary.dueAmount,
          lifetimeContributions: trust.paymentSummary.totalPaid,
          totalMembers: trust.linkedMembersCount,
          familyMembers: const [],
          paymentHistory: const [],
        );
      } else {
        showCustomSnackBarWithTitle(
            "Error".tr, "Failed (${response.statusCode})");
      }
    } catch (e) {
      showCustomSnackBarWithTitle("Error".tr, "Exception: $e");
    }
    return null;
  }

  /// Reusable label-value row for membership card

  // ═══════════════════════════════════════════════════════════════════════════
  // DONATION BANNER  – uses assets/icon/donationbackground.png
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildDonationBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          // Background Image
          Image.asset(
            'assets/icon/donationbackground.png',
            width: double.infinity,
            height: 120,
            fit: BoxFit.cover,
          ),
          // Dark Overlay
          Container(
            height: 120,
            width: double.infinity, // Width confirm karein
            color: Colors.black.withValues(alpha: 0.38),
          ),
          // Content (Text & Button)
          Positioned.fill(
            // Ye poore Stack ki jagah cover kar lega
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // Vertical center
              crossAxisAlignment:
                  CrossAxisAlignment.center, // Horizontal center
              children: [
                ElevatedButton(
                  onPressed: () => openMosqueDonation(widget.mosque),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _kGreen,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
                  ),
                  child: Text(
                    "Payment".tr,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20, // Image ke mutabik thoda bold font
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // LOCATION SECTION – real Google Map with marker at mosque coordinates
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildLocationSection() {
    // Parse lat/lng safely
    final double? lat =
        double.tryParse(widget.mosque.latitude?.toString() ?? '');
    final double? lng =
        double.tryParse(widget.mosque.longitude?.toString() ?? '');

    final String locationLabel =
        widget.mosque.city?.toString().isNotEmpty == true
            ? widget.mosque.city.toString()
            : "Track Location".tr;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Location".tr,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 160,
            child: lat != null && lng != null
                ? Stack(
                    children: [
                      // ── Real Google Map ──────────────────────────────────
                      GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(lat, lng),
                          zoom: 15,
                        ),
                        markers: {
                          Marker(
                            markerId: const MarkerId('mosque'),
                            position: LatLng(lat, lng),
                            infoWindow: InfoWindow(
                                title: widget.mosque.name?.toString() ?? ''),
                          ),
                        },
                        zoomControlsEnabled: false,
                        scrollGesturesEnabled: false,
                        rotateGesturesEnabled: false,
                        tiltGesturesEnabled: false,
                        myLocationButtonEnabled: false,
                        liteModeEnabled: true, // lightweight static map
                      ),
                      // ── Tap overlay to open Google Maps app ──────────────
                      Positioned.fill(
                        child: GestureDetector(
                          onTap: () => _launchURL(Uri(
                            scheme: 'https',
                            host: 'www.google.com',
                            path: '/maps/dir/',
                            queryParameters: {
                              'api': '1',
                              'destination': '$lat,$lng',
                              'travelmode': 'driving',
                              'dir_action': 'navigate',
                            },
                          )),
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                      // ── Location label badge ─────────────────────────────
                      Positioned(
                        bottom: 12,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.location_on,
                                    color: _kGreen, size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  locationLabel,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                // ── Fallback when lat/lng unavailable ────────────────────────
                : Stack(
                    children: [
                      Image.asset(
                        'assets/icon/mosque.jpg',
                        width: double.infinity,
                        height: 160,
                        fit: BoxFit.cover,
                      ),
                      Container(
                          height: 160,
                          color: Colors.black.withValues(alpha: 0.25)),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.location_on, color: _kGreen, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                locationLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // TRUST TYPE SECTION — coloured chips for each trust_names entry
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildTrustTypeSection() {
    final names = widget.mosque.trustNames;
    if (names.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Trust Types".tr,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: names
                .map(
                  (n) => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: _kGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: _kGreen.withValues(alpha: 0.4), width: 1),
                    ),
                    child: Text(
                      n,
                      style: const TextStyle(
                        color: _kGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // DONATION CATEGORY SECTION — coloured chips for donation_category_names
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildDonationCategorySection() {
    final cats = widget.mosque.donationCategoryNames;
    if (cats.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Donation Types".tr,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: cats
                .map(
                  (c) => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: _kGold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: _kGold.withValues(alpha: 0.5), width: 1),
                    ),
                    child: Text(
                      c,
                      style: TextStyle(
                        color: _kGold.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // REJECTION SECTION — shown only when is_rejected == true
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildRejectionSection() {
    final isRejected = widget.mosque.isRejected == true;
    if (!isRejected) return const SizedBox.shrink();

    final reason = widget.mosque.rejectionReason;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cancel_outlined,
                    color: Colors.red.shade600, size: 18),
                const SizedBox(width: 6),
                Text(
                  "Request Rejected".tr,
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            if (reason != null && reason.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                "${"Reason".tr}: $reason",
                style: TextStyle(
                  color: Colors.red.shade600,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PENDING APPROVAL TAGLINE — visible after request sent, hidden once approved
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildPendingApprovalTag() {
    final isRequest = widget.mosque.isRequest == true;
    final isApproved = widget.mosque.isApproved == true;
    final isRejected = widget.mosque.isRejected == true;

    // Show only when: request sent AND not yet approved AND not rejected
    if (!isRequest || isApproved || isRejected) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.shade300, width: 1),
        ),
        child: Row(
          children: [
            Icon(Icons.access_time_rounded,
                color: Colors.amber.shade700, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Your request has been submitted, please wait for trust approval."
                    .tr,
                style: TextStyle(
                  color: Colors.amber.shade800,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
