import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../helper/auth_interceptor.dart';
import '../../../util/app_constants.dart';
import '../../../util/shard_prefrences.dart';

// ─── Model ───────────────────────────────────────────────────────────────────

class DonationItem {
  final int id;
  final String category;
  final String trustName;
  final String? paymentMethod;
  final String? paymentStatus;
  final String date;
  final double amount;

  DonationItem({
    required this.id,
    required this.category,
    required this.trustName,
    this.paymentMethod,
    this.paymentStatus,
    required this.date,
    required this.amount,
  });

  factory DonationItem.fromJson(Map<String, dynamic> json) {
    return DonationItem(
      id: json['id'],
      category: json['category'] ?? '',
      trustName: json['trust_name'] ?? '',
      paymentMethod: json['payment_method'],
      paymentStatus: json['payment_status'],
      date: json['date'] ?? '',
      amount: (json['amount'] as num).toDouble(),
    );
  }
}

// ─── Service ─────────────────────────────────────────────────────────────────

class DonationService {
  /// Fetches all donations (client-side date filtering applied separately)
  Future<List<DonationItem>> fetchDonations() async {
    try {
      final dio = DioFactory.create();

      // Get dynamic token from shared preferences
      String token = await SharedPre.getStringValue(SharedPre.userToken);
      if (token.isEmpty) {
        // Use an existing translation key so UI shows localized message
        throw Exception('Login or Signup to Your Account');
      }

      final String url = '${AppConstants.BASE_URL}${AppConstants.DONATED_LIST}';

      final response = await dio.get(
        url,
        options: Options(headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json'
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = response.data is String
            ? json.decode(response.data)
            : response.data;

        if (body['status'] == true) {
          final List<dynamic> data = body['data'];
          return data.map((e) => DonationItem.fromJson(e)).toList();
        }
        throw Exception(body['message'] ?? 'please_try_again');
      }
      throw Exception('please_try_again');
    } on DioException catch (_) {
      throw Exception('please_try_again');
    }
  }
}

// ─── Screen ──────────────────────────────────────────────────────────────────

class DonationHistoryScreen extends StatefulWidget {
  const DonationHistoryScreen({super.key});

  @override
  State<DonationHistoryScreen> createState() => _DonationHistoryScreenState();
}

class _DonationHistoryScreenState extends State<DonationHistoryScreen> {
  final DonationService _service = DonationService();
  late Future<List<DonationItem>> _future;

  /// Currently selected date filter (null = no filter / all)
  DateTime? _selectedDate;

  // ── Theme colours ───────────────────────────────────────────────────────────
  static const Color kGreen = Color(0xFF1E7E34);
  static const Color kGreenLight = Color(0xFFE8F5E9);
  static const Color kGreenBadge = Color(0xFF28A745);
  static const Color kBackground = Color(0xFFF7F7F7);
  static const Color kTextDark = Color(0xFF1A1A1A);
  static const Color kTextGrey = Color(0xFF888888);

  @override
  void initState() {
    super.initState();
    _loadDonations();
  }

  // ── Data loading ─────────────────────────────────────────────────────────────
  void _loadDonations() {
    setState(() {
      _future = _service.fetchDonations();
    });
  }

  /// Filter list client-side: match API date string "25 Mar 03:16 PM" with selected date
  List<DonationItem> _applyFilter(List<DonationItem> all) {
    if (_selectedDate == null) return all;

    return all.where((item) {
      try {
        // API date format: "25 Mar 03:16 PM"  → parse day & month only
        final parts = item.date.split(' '); // ["25", "Mar", "03:16", "PM"]
        if (parts.length < 2) return false;

        final int day = int.parse(parts[0]);
        final int month = _monthFromAbbr(parts[1]);
        // Year is not in response — assume current year, fallback to prev year
        int year = _selectedDate!.year;
        final parsed = DateTime(year, month, day);

        return parsed.day == _selectedDate!.day &&
            parsed.month == _selectedDate!.month &&
            parsed.year == _selectedDate!.year;
      } catch (_) {
        return false;
      }
    }).toList();
  }

  int _monthFromAbbr(String abbr) {
    const months = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };
    return months[abbr] ?? 1;
  }

  // ── Calendar popup ────────────────────────────────────────────────────────────
  Future<void> _openDatePicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kGreen,
              onPrimary: Colors.white,
              onSurface: kTextDark,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: kGreen),
            ),
            dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
      // No reload needed — filter is client-side
    }
  }

  void _clearFilter() {
    setState(() => _selectedDate = null);
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────
  IconData _iconFor(String category) {
    switch (category.toLowerCase()) {
      case 'sadqah':
      case 'sadaqah':
        return Icons.volunteer_activism;
      case 'zakat':
        return Icons.mosque;
      case 'fidya':
        return Icons.rice_bowl;
      default:
        return Icons.favorite_border;
    }
  }

  Color _statusColor(String? status) {
    if (status == null || status.isEmpty) return Colors.orange;
    switch (status.toLowerCase()) {
      case 'success':
      case 'completed':
        return kGreenBadge;
      case 'failed':
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: Column(
        children: [
          _buildCustomHeader(),
          Expanded(
            child: FutureBuilder<List<DonationItem>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: kGreen));
                }
                if (snapshot.hasError) {
                  return _buildError(snapshot.error.toString());
                }
                final items = _applyFilter(snapshot.data ?? []);
                return _buildBody(items);
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Custom Header (matching app style) ───────────────────────────────────────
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
              'Donation History'.tr,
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

  // ── Body ──────────────────────────────────────────────────────────────────────
  Widget _buildBody(List<DonationItem> items) {
    return RefreshIndicator(
      color: kGreen,
      onRefresh: () async => _loadDonations(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Filter bar
          SliverToBoxAdapter(child: _buildFilterBar()),

          // Active filter chip
          if (_selectedDate != null)
            SliverToBoxAdapter(child: _buildActiveDateChip()),

          // List or empty
          if (items.isEmpty)
            SliverFillRemaining(child: _buildEmpty())
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _DonationCard(
                    item: items[index],
                    iconData: _iconFor(items[index].category),
                    statusColor: _statusColor(items[index].paymentStatus),
                  ),
                  childCount: items.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Filter bar ────────────────────────────────────────────────────────────────
  Widget _buildFilterBar() {
    final String transactionsLabel = 'Transactions'.tr;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Text(
            // label localized via .tr in the surrounding widget
            transactionsLabel,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: kTextDark,
            ),
          ),
          const Spacer(),

          // Date picker button
          GestureDetector(
            onTap: _openDatePicker,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _selectedDate != null ? kGreenLight : Colors.white,
                border: Border.all(
                  color: _selectedDate != null ? kGreen : Colors.grey.shade300,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: _selectedDate != null ? kGreen : kTextGrey,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _selectedDate != null
                        ? DateFormat('dd MMM yyyy').format(_selectedDate!)
                        : 'Select Date'.tr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _selectedDate != null ? kGreen : kTextGrey,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Clear (×) button
          if (_selectedDate != null) ...[
            const SizedBox(width: 6),
            GestureDetector(
              onTap: _clearFilter,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Icon(Icons.close, size: 12, color: Colors.red.shade400),
              ),
            ),
          ],

          // Filter / tune icon
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _openDatePicker,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: _selectedDate != null ? kGreenLight : Colors.white,
                border: Border.all(
                  color: _selectedDate != null ? kGreen : Colors.grey.shade300,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.tune,
                size: 18,
                color: _selectedDate != null ? kGreen : kTextGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Active filter chip ────────────────────────────────────────────────────────
  Widget _buildActiveDateChip() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Wrap(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: kGreenLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: kGreen.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.filter_list, size: 13, color: kGreen),
                const SizedBox(width: 4),
                Text(
                  '${'Filtered:'.tr} ${DateFormat('dd MMM yyyy').format(_selectedDate!)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: kGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────────
  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            _selectedDate != null
                ? '${'No donations on'.tr}\n${DateFormat('dd MMM yyyy').format(_selectedDate!)}'
                : 'No donations yet'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (_selectedDate != null) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _clearFilter,
              icon: const Icon(Icons.clear, size: 16, color: kGreen),
              label: Text('Clear Filter'.tr,
                  style: const TextStyle(
                      color: kGreen, fontWeight: FontWeight.w600)),
            ),
          ],
        ],
      ),
    );
  }

  // ── Error state ───────────────────────────────────────────────────────────────
  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red.shade300),
            const SizedBox(height: 12),
            // Strip common exception prefix so we can translate the key properly
            Text(message.replaceFirst('Exception: ', '').trim().tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: kGreen),
              icon: const Icon(Icons.refresh, color: Colors.white),
              label:
                  Text('Retry'.tr, style: const TextStyle(color: Colors.white)),
              onPressed: () => _loadDonations(),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Donation Card ────────────────────────────────────────────────────────────

class _DonationCard extends StatelessWidget {
  final DonationItem item;
  final IconData iconData;
  final Color statusColor;

  const _DonationCard({
    required this.item,
    required this.iconData,
    required this.statusColor,
  });

  static const Color kGreen = Color(0xFF1E7E34);
  static const Color kGreenLight = Color(0xFFE8F5E9);
  static const Color kTextDark = Color(0xFF1A1A1A);
  static const Color kTextGrey = Color(0xFF888888);

  String get _statusLabel {
    if (item.paymentStatus == null || item.paymentStatus!.isEmpty) {
      return 'PENDING'.tr;
    }
    // Payment status comes from server; keep value but uppercase it (do not translate arbitrary server text)
    return item.paymentStatus!.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Main row ──
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Icon bubble
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: kGreenLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(iconData, color: kGreen, size: 22),
                ),
                const SizedBox(width: 12),

                // Text info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.category,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                          color: kTextDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(item.trustName,
                          style: const TextStyle(
                              fontSize: 12.5, color: kTextGrey)),
                      const SizedBox(height: 2),
                      Text(item.date,
                          style: const TextStyle(
                              fontSize: 11.5, color: kTextGrey)),
                    ],
                  ),
                ),

                // Amount + status badge
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹ ${item.amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: kTextDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Download button ──
          const Divider(height: 1, indent: 14, endIndent: 14),
          // TextButton.icon(
          //   onPressed: () async {
          //     final url = Uri.parse(
          //       '${AppConstants.BASE_URL}/api/donation/${item.id}/invoice',
          //     );
          //     if (await canLaunchUrl(url)) {
          //       await launchUrl(url, mode: LaunchMode.externalApplication);
          //     } else {
          //       ScaffoldMessenger.of(context).showSnackBar(
          //         SnackBar(
          //           content: Text('Could not open receipt link'.tr),
          //           backgroundColor: Colors.red,
          //         ),
          //       );
          //     }
          //   },
          //   icon: const Icon(Icons.download_outlined, size: 16, color: kGreen),
          //   label: Text(
          //     'Download Receipt'.tr,
          //     style: const TextStyle(
          //       color: kGreen,
          //       fontWeight: FontWeight.w600,
          //       fontSize: 13,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
