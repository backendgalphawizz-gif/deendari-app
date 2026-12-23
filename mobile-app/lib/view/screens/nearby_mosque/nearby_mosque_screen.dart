// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:io';
import 'package:deenverse/controller/nearby_mosque_controller.dart';
import 'package:deenverse/view/screens/profile/MapScreen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../controller/mosque_controller.dart';
import '../../../data/model/mosque_model.dart';
import '../../../helper/image_picker_helper.dart';
import '../../../theme/app_color.dart';
import '../../primartbutton/primary_button.dart';
import '../../../helper/donation_agreement_gate.dart';
import 'nearby_mosque_detail_screen.dart';
import '../../base/custom_snackbar.dart';

// ─── Color constants ──────────────────────────────────────────────────────────
const _kGreen = Color(0xFF065B24);
const _kGreenLight = Color(0xFFE8F5EE);

class NearbyMosque extends StatefulWidget {
  final bool appBackButton;
  final int? trustId;
  final double? latitude;
  final double? longitude;
  final String? type;

  NearbyMosque({
    super.key,
    required this.appBackButton,
    this.trustId,
    this.latitude,
    this.longitude,
    this.type,
  });

  @override
  State<NearbyMosque> createState() => _NearbyMosqueState();
}

class _NearbyMosqueState extends State<NearbyMosque> {
  final mosqueController = Get.put(MosqueController());
  late final NearbyMosqueController nearbyController;

  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  // ── Filter panel toggle ───────────────────────────────────────────────────
  bool _showFilters = false;

  String _formatDistance(String? raw) {
    final d = (raw ?? '').toString().trim();
    if (d.isEmpty || d == "--") return 'distance'.tr;
    final parsed = double.tryParse(d.replaceAll(',', '.'));
    if (parsed != null) {
      final formatted =
          parsed >= 1 ? parsed.toStringAsFixed(1) : parsed.toStringAsFixed(0);
      return '$formatted ${'km_away'.tr}';
    }
    return d;
  }

  @override
  void initState() {
    print('NearbyMosque: type=${widget.type} trustId=${widget.trustId}');
    super.initState();

    nearbyController = Get.put(NearbyMosqueController());

    if (widget.trustId != null && widget.trustId!.toString().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        double? lat = widget.latitude;
        double? lng = widget.longitude;

        if ((lat == null || lng == null) &&
            Get.isRegistered<NearbyMosqueController>()) {
          final nc = Get.find<NearbyMosqueController>();
          lat = nc.latitude ?? nc.position?.latitude;
          lng = nc.longitude ?? nc.position?.longitude;
        }

        if (lat == null || lng == null) {
          lat = mosqueController.lastFetchLat;
          lng = mosqueController.lastFetchLng;
        }

        mosqueController.fetchMosques(
          lat: lat ?? 0.0,
          lng: lng ?? 0.0,
          trustId: widget.trustId.toString(),
        );
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      mosqueController.setSearchQuery(query.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          _buildCustomHeader(),
          _buildSearchBar(),
          // Filter chips row — shown/hidden via toggle
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _showFilters ? _buildFilterPanel() : const SizedBox.shrink(),
          ),
          // Active-filter summary bar
          Obx(() {
            if (!mosqueController.hasActiveFilters) {
              return const SizedBox.shrink();
            }
            return _buildActiveFilterBar();
          }),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Obx(() {
                          final controller = Get.find<MosqueController>();
                          if (controller.favoriteMosque.value == null) {
                            return const SizedBox.shrink();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeader("Favorite Trust".tr),
                              const SizedBox(height: 10),
                              _buildFavoriteTrustCard(),
                              const SizedBox(height: 20),
                            ],
                          );
                        }),
                        _buildSectionHeader("Nearby Trust".tr),
                        _buildNearbyTrustList(),
                      ],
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

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildCustomHeader() {
    return Container(
      width: double.infinity,
      height: 100,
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
              'Trusts'.tr,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            if (widget.appBackButton)
              Positioned(
                left: 10,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─── Search bar ───────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Row(
        children: [
          // Search field
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by name/city..'.tr,
                hintStyle:
                    TextStyle(color: Theme.of(context).hintColor, fontSize: 14),
                prefixIcon:
                    const Icon(Icons.search_rounded, color: _kGreen, size: 22),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (_, value, __) {
                    return value.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded,
                                color: Colors.grey, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : const SizedBox.shrink();
                  },
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(
                      color: _kGreen.withValues(alpha: 0.25), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: _kGreen, width: 1.5),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Filter toggle button
          Obx(() {
            final active = mosqueController.hasActiveFilters;
            return GestureDetector(
              onTap: () => setState(() => _showFilters = !_showFilters),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: active
                      ? _kGreen
                      : (_showFilters
                          ? _kGreen.withValues(alpha: 0.12)
                          : Theme.of(context).cardColor),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: active ? _kGreen : _kGreen.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: active ? Colors.white : _kGreen,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Filter'.tr,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : _kGreen,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── Filter panel ─────────────────────────────────────────────────────────

  Widget _buildFilterPanel() {
    return Obx(() {
      final controller = mosqueController;

      return Container(
        width: double.infinity,
        color: Theme.of(context).cardColor,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── City filter ──────────────────────────────────────────────
            if (controller.availableCities.isNotEmpty) ...[
              _filterSectionLabel('City'.tr),
              const SizedBox(height: 6),
              _buildChipRow(
                items: controller.availableCities,
                selected: controller.cityFilter.value,
                onTap: (v) => controller
                    .setCityFilter(controller.cityFilter.value == v ? '' : v),
              ),
              const SizedBox(height: 10),
            ],

            // ── Trust type filter ─────────────────────────────────────────
            if (controller.availableTrustNames.isNotEmpty) ...[
              _filterSectionLabel('Trust Type'.tr),
              const SizedBox(height: 6),
              _buildChipRow(
                items: controller.availableTrustNames,
                selected: controller.trustNameFilter.value,
                onTap: (v) => controller.setTrustNameFilter(
                    controller.trustNameFilter.value == v ? '' : v),
              ),
              const SizedBox(height: 10),
            ],

            // ── Donation type filter ──────────────────────────────────────
            if (controller.availableDonationTypes.isNotEmpty) ...[
              _filterSectionLabel('Donation Type'.tr),
              const SizedBox(height: 6),
              _buildChipRow(
                items: controller.availableDonationTypes,
                selected: controller.donationTypeFilter.value,
                onTap: (v) => controller.setDonationTypeFilter(
                    controller.donationTypeFilter.value == v ? '' : v),
              ),
            ],

            // ── Clear all ─────────────────────────────────────────────────
            if (controller.hasActiveFilters) ...[
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () {
                  controller.clearAllFilters();
                  _searchController.clear();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.refresh_rounded,
                        size: 15, color: Colors.redAccent),
                    const SizedBox(width: 4),
                    Text(
                      'Clear all filters'.tr,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _filterSectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).hintColor,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildChipRow({
    required List<String> items,
    required String selected,
    required void Function(String) onTap,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: items.map((item) {
        final isSelected = selected == item;
        return GestureDetector(
          onTap: () => onTap(item),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? _kGreen : _kGreenLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? _kGreen : _kGreen.withValues(alpha: 0.25),
                width: 1,
              ),
            ),
            child: Text(
              item,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : _kGreen,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─── Active filter summary bar ────────────────────────────────────────────

  Widget _buildActiveFilterBar() {
    return Obx(() {
      final c = mosqueController;
      final chips = <Widget>[];

      if (c.cityFilter.value.isNotEmpty) {
        chips.add(_activePill(Icons.location_city_rounded, c.cityFilter.value,
            () => c.setCityFilter('')));
      }
      if (c.trustNameFilter.value.isNotEmpty) {
        chips.add(_activePill(Icons.mosque_rounded, c.trustNameFilter.value,
            () => c.setTrustNameFilter('')));
      }
      if (c.donationTypeFilter.value.isNotEmpty) {
        chips.add(_activePill(Icons.volunteer_activism_rounded,
            c.donationTypeFilter.value, () => c.setDonationTypeFilter('')));
      }
      if (c.searchQuery.value.isNotEmpty) {
        chips.add(
            _activePill(Icons.search_rounded, '"${c.searchQuery.value}"', () {
          c.setSearchQuery('');
          _searchController.clear();
        }));
      }

      if (chips.isEmpty) return const SizedBox.shrink();

      return Container(
        width: double.infinity,
        color: _kGreenLight,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Wrap(spacing: 6, runSpacing: 4, children: chips),
      );
    });
  }

  Widget _activePill(IconData icon, String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _kGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child:
                const Icon(Icons.close_rounded, size: 13, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // ─── Section header ───────────────────────────────────────────────────────

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
    );
  }

  // ─── Favorite card ────────────────────────────────────────────────────────

  Widget _buildFavoriteTrustCard() {
    final controller = Get.find<MosqueController>();
    return Obx(() {
      final favorite = controller.favoriteMosque.value;
      if (favorite == null) return const SizedBox.shrink();

      return GestureDetector(
        onTap: () async {
          String date = DateFormat('yyyy-MM-dd').format(DateTime.now());
          final detail = await controller.fetchMosqueDetail(favorite.id);
          final mosqueTime = await controller.fetchMosqueTime(
            mosqueId: favorite.id,
            date: date,
          );
          if (detail != null) {
            Get.to(
              () => MosqueDetailScreen(
                mosque: detail,
                mosqueTime: mosqueTime,
              ),
            );
          }
        },
        child: _TrustCard(
          mosque: favorite,
          isFavorite: true,
          onFavoriteTap: () => controller.toggleFavorite(favorite.id),
          formatDistance: _formatDistance,
        ),
      );
    });
  }

  // ─── Nearby list ──────────────────────────────────────────────────────────

  Widget _buildNearbyTrustList() {
    final controller = Get.find<MosqueController>();

    return Obx(() {
      if (controller.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.only(top: 40),
          child: Center(child: CircularProgressIndicator(color: _kGreen)),
        );
      }

      final list = controller.filteredList;

      if (list.isEmpty) {
        return Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Column(
            children: [
              Icon(Icons.search_off_rounded, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 12),
              Text(
                controller.hasActiveFilters
                    ? 'No results for current filters'.tr
                    : 'No data found'.tr,
                style: TextStyle(color: Colors.grey[500], fontSize: 14),
              ),
              if (controller.hasActiveFilters) ...[
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () {
                    controller.clearAllFilters();
                    _searchController.clear();
                  },
                  icon: const Icon(Icons.refresh_rounded,
                      size: 16, color: _kGreen),
                  label: Text('Clear filters'.tr,
                      style: const TextStyle(color: _kGreen)),
                ),
              ],
            ],
          ),
        );
      }

      // Result count hint
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (controller.hasActiveFilters)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${list.length} result${list.length == 1 ? '' : 's'} found'.tr,
                style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).hintColor,
                    fontStyle: FontStyle.italic),
              ),
            ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final mosque = list[index];
              return GestureDetector(
                onTap: () async {
                  if (widget.type == "donation") {
                    openMosqueDonation(mosque);
                    return;
                  }
                  String date = DateFormat('yyyy-MM-dd').format(DateTime.now());
                  final detail = await controller.fetchMosqueDetail(mosque.id);
                  final mosqueTime = await controller.fetchMosqueTime(
                    mosqueId: mosque.id,
                    date: date,
                  );
                  if (detail != null) {
                    Get.to(
                      () => MosqueDetailScreen(
                        mosque: detail,
                        mosqueTime: mosqueTime,
                        isApproved: controller.isApproved,
                        isrequest: controller.isRequest,
                        showPrayerTime: controller.showPrayerTime,
                      ),
                    );
                  }
                },
                child: Obx(() {
                  final isFav =
                      controller.favoriteMosque.value?.id == mosque.id;
                  return _TrustCard(
                    mosque: mosque,
                    isFavorite: isFav,
                    onFavoriteTap: () => controller.toggleFavorite(mosque.id),
                    formatDistance: _formatDistance,
                  );
                }),
              );
            },
          ),
        ],
      );
    });
  }
}

// ─── Reusable Trust card widget ───────────────────────────────────────────────

class _TrustCard extends StatelessWidget {
  final MosqueModel mosque;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final String Function(String?) formatDistance;

  const _TrustCard({
    required this.mosque,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.formatDistance,
  });

  Widget _image() {
    final url = mosque.imageUrl;
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url.startsWith('http') ? url : 'https://deendarinfo.com/public/$url',
        fit: BoxFit.cover,
        width: 60,
        height: 60,
        errorBuilder: (_, __, ___) =>
            Icon(Icons.mosque_rounded, color: Colors.grey[400], size: 28),
      );
    }
    return Icon(Icons.mosque_rounded, color: Colors.grey[400], size: 28);
  }

  @override
  Widget build(BuildContext context) {
    final address = mosque.address?.toString() ?? '--';
    final city = mosque.city?.toString() ?? '';

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColor.border),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image ──────────────────────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 60,
                height: 60,
                color: Colors.grey[100],
                child: _image(),
              ),
            ),
            const SizedBox(width: 12),

            // ── Content ────────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + badges row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          mosque.name?.toString() ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      if (mosque.isMember == 1)
                        _badge('Member'.tr, _kGreen)
                      else if (mosque.isRequested == 1)
                        _badge('Requested'.tr, Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Address
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 13, color: Theme.of(context).hintColor),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          address,
                          style: TextStyle(
                              color: Theme.of(context).hintColor, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),

                  // Distance
                  Row(
                    children: [
                      Icon(Icons.near_me_outlined,
                          size: 13, color: Theme.of(context).hintColor),
                      const SizedBox(width: 3),
                      Text(
                        formatDistance(mosque.distance),
                        style: TextStyle(
                            color: Theme.of(context).hintColor, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Trust type chips
                  if (mosque.trustNames.isNotEmpty)
                    _buildTrustTypeChips(mosque.trustNames),
                  SizedBox(
                    height: 5,
                  ),
                  if (mosque.displayNames.isNotEmpty)
                    _buildTrustTypeChips(mosque.displayNames),
                  SizedBox(
                    height: 5,
                  ),

                  // Donation type chips
                  if (mosque.donationTypes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _buildDonationChips(mosque.donationTypes),
                  ],
                ],
              ),
            ),

            // ── Favourite star ─────────────────────────────────────────
            IconButton(
              icon: Icon(
                isFavorite ? Icons.star : Icons.star_border,
                color: isFavorite ? Colors.amber : Colors.grey[400],
              ),
              onPressed: onFavoriteTap,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildTrustTypeChips(List<String> types) {
    return Wrap(
      spacing: 5,
      runSpacing: 4,
      children: types.take(3).map((t) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: _kGreenLight,
            borderRadius: BorderRadius.circular(8),
            border:
                Border.all(color: _kGreen.withValues(alpha: 0.3), width: 0.8),
          ),
          child: Text(
            t,
            style: const TextStyle(
                fontSize: 10, color: _kGreen, fontWeight: FontWeight.w600),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDonationChips(List<String> types) {
    return Wrap(
      spacing: 5,
      runSpacing: 4,
      children: types.take(3).map((t) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: Colors.amber.withValues(alpha: 0.5), width: 0.8),
          ),
          child: Text(
            t,
            style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF8C6B00),
                fontWeight: FontWeight.w500),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Add Mosque Screen (unchanged from original) ──────────────────────────────

class AddMosqueScreen extends StatefulWidget {
  final bool appBackButton;
  const AddMosqueScreen({super.key, required this.appBackButton});

  @override
  State<AddMosqueScreen> createState() => _AddMosqueScreenState();
}

class _AddMosqueScreenState extends State<AddMosqueScreen> {
  final MosqueController controller = Get.put(MosqueController());

  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final time1Controller = TextEditingController();
  final time2Controller = TextEditingController();
  final time3Controller = TextEditingController();
  final time4Controller = TextEditingController();
  final time5Controller = TextEditingController();
  final cityController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final phoneController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      showCustomSnackBar("Location Error: Location services are disabled.");
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        showCustomSnackBar("Location Error: Location permission denied.");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      showCustomSnackBar(
          "Location Error: Location permissions are permanently denied.");
      return;
    }

    final position = await Geolocator.getCurrentPosition();
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        latitudeController.text = position.latitude.toString();
        longitudeController.text = position.longitude.toString();
      });
    });
  }

  File? selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    cityController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    phoneController.dispose();
    descriptionController.dispose();
    time1Controller.dispose();
    time2Controller.dispose();
    time3Controller.dispose();
    time4Controller.dispose();
    time5Controller.dispose();
    super.dispose();
  }

  bool validatePrayerTimes() {
    final fajr = time1Controller.text.trim();
    final dhuhr = time2Controller.text.trim();
    final asr = time3Controller.text.trim();
    final maghrib = time4Controller.text.trim();
    final isha = time5Controller.text.trim();

    bool anyFilled = fajr.isNotEmpty ||
        dhuhr.isNotEmpty ||
        asr.isNotEmpty ||
        maghrib.isNotEmpty ||
        isha.isNotEmpty;

    if (anyFilled) {
      if (fajr.isEmpty ||
          dhuhr.isEmpty ||
          asr.isEmpty ||
          maghrib.isEmpty ||
          isha.isEmpty) {
        return false;
      }
    }
    return true;
  }

  String? lat, long;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildField("Enter Masijd Name", nameController),
              _city("City(Optional)", cityController),
              _buildField("Enter Imam Phone Number(Optional)", phoneController),
              _buildField("Description", descriptionController),
              _buildField2("Masjid Address", addressController),
              const SizedBox(height: 20),
              _buildImagePicker(),
              Obx(() {
                return controller.isAdding.value
                    ? const CircularProgressIndicator()
                    : PrimaryBtn(
                        title: "Add Masjid".tr,
                        onPressed: () async {
                          if (!validatePrayerTimes()) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(const SnackBar(
                              content: Text(
                                  "Please fill all 5 prayer times or leave all empty."),
                            ));
                            return;
                          }
                          if (_formKey.currentState!.validate()) {
                            bool success = await controller.addMosque(
                              name: nameController.text.trim(),
                              address: addressController.text.trim(),
                              city: cityController.text.trim(),
                              latitude: lat.toString(),
                              longitude: long.toString(),
                              phone: phoneController.text.trim(),
                              description: descriptionController.text.trim(),
                              Fajr: time1Controller.text.trim(),
                              Dhuhr: time2Controller.text.trim(),
                              Asr: time3Controller.text.trim(),
                              Maghrib: time4Controller.text.trim(),
                              Isha: time5Controller.text.trim(),
                              image: selectedImage,
                            );
                            if (success) {
                              showCustomSnackBar("Mosque added successfully",
                                  isError: false);
                              Get.back();
                            }

                            nameController.clear();
                            addressController.clear();
                            cityController.clear();
                            lat = "";
                            long = "";
                            phoneController.clear();
                            descriptionController.clear();
                            time1Controller.clear();
                            time2Controller.clear();
                            time3Controller.clear();
                            time4Controller.clear();
                            time5Controller.clear();
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (!mounted) return;
                              setState(() {
                                selectedImage = null;
                              });
                            });
                          }
                        },
                      );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Upload Masjid Image".tr,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showImageSourceActionSheet(),
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: selectedImage != null
                ? Image.file(selectedImage!, fit: BoxFit.cover)
                : const Center(child: Icon(Icons.camera_alt, size: 40)),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final pickedFile = await ImagePickerHelper.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 70,
                    maxWidth: 200,
                    maxHeight: 200,
                  );
                  if (pickedFile != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      setState(() => selectedImage = File(pickedFile.path));
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final pickedFile = await ImagePickerHelper.pickImage(
                      source: ImageSource.gallery);
                  if (pickedFile != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      setState(() => selectedImage = File(pickedFile.path));
                    });
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildField(String label, TextEditingController ctrl) {
    final isPhone = label == "Enter Imam Phone Number(Optional)";
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl,
        keyboardType: isPhone ? TextInputType.number : TextInputType.text,
        inputFormatters: isPhone
            ? [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ]
            : null,
        decoration: InputDecoration(
            labelText: label.tr, border: const OutlineInputBorder()),
        validator: (value) {
          if (isPhone) {
            if (value != null && value.isNotEmpty && value.length != 10) {
              return "Phone must be exactly 10 digits";
            }
            return null;
          }
          if (value == null || value.isEmpty) return "$label is required";
          return null;
        },
      ),
    );
  }

  Widget _city(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
            labelText: label.tr, border: const OutlineInputBorder()),
      ),
    );
  }

  Widget _buildField2(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl,
        readOnly: true,
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MapScreen(
                mapKey: 'AIzaSyCt2UJBERFWU0vnhNljV925Hi-OEArwras',
              ),
            ),
          );
          if (result != null) {
            ctrl.text = result["address"] ?? "";
            lat = result["latitude"].toString();
            long = result["longitude"].toString();
          }
        },
        decoration: InputDecoration(
          labelText: label.tr,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.location_on),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return "$label is required";
          return null;
        },
      ),
    );
  }
}
