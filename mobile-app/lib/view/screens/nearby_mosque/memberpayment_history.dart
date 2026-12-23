import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Context;
import 'package:path/path.dart' hide Context;

import '../../../helper/auth_interceptor.dart';
import '../../../util/app_constants.dart';
import '../../../util/shard_prefrences.dart';

// ─── Model ────────────────────────────────────────────────────────────────────

class PaymentRecord {
  final double amount;
  final String date;
  final String trustName;
  final String remarks;
  final String status;
  final String paymentType;
  final String? donationCategory;
  final int? donationCategoryId;
  final String? otherCategory;
  final String transactionId;
  final List<String> trustTypeNames;
  final String? paymentFor;

  PaymentRecord({
    required this.amount,
    required this.date,
    required this.trustName,
    required this.remarks,
    required this.status,
    required this.paymentType,
    required this.transactionId,
    required this.trustTypeNames,
    this.donationCategory,
    this.donationCategoryId,
    this.otherCategory,
    this.paymentFor,
  });

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      amount: (json['amount'] as num).toDouble(),
      date: json['payment_date'] ?? json['date'] ?? '',
      trustName: json['trust_name'] ?? '',
      remarks: json['remarks'] ?? '',
      status: json['payment_status'] ?? json['status'] ?? '',
      paymentType: json['payment_type'] ?? '',
      transactionId: json['transaction_id'] ?? '',
      trustTypeNames: (json['trust_type_names'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      donationCategory: json['donation_category'],
      donationCategoryId: json['donation_category_id'] != null
          ? int.tryParse(json['donation_category_id'].toString())
          : null,
      otherCategory: json['other_category'],
      paymentFor: json['payment_for'],
    );
  }

  /// True agar donationCategory "Others" ya "Other" ho
  bool get isOthersCategory {
    final lower = donationCategory?.trim().toLowerCase() ?? '';
    return lower == 'others' || lower == 'other';
  }

  /// Category display label:
  /// - "Others" case  → otherCategory dikhao
  /// - Normal case    → donationCategory dikhao
  /// - null           → empty string
  String get displayCategory {
    if (isOthersCategory) return otherCategory?.trim() ?? '';
    return donationCategory?.trim() ?? '';
  }
}

class DonationCategory {
  final int id;
  final String name;

  DonationCategory({required this.id, required this.name});

  factory DonationCategory.fromJson(Map<String, dynamic> json) {
    return DonationCategory(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
    );
  }
}

// ─── Service ──────────────────────────────────────────────────────────────────

class PaymentHistoryService {
  Future<List<PaymentRecord>> fetchPaymentHistory({
    String? paymentType,
    int? categoryId,
    String? date,
    String? fromDate,
    String? toDate,
    String? trustName,
  }) async {
    final token = await SharedPre.getStringValue(SharedPre.userToken);
    final requestUrl = '${AppConstants.BASE_URL}/api/member-payment-history';
    print('primaryhfkgfkgf:_____${token}______');

    final queryParameters = <String, String>{};
    if (paymentType != null && paymentType != 'all') {
      queryParameters['payment_type'] = paymentType;
    }
    if (categoryId != null) {
      queryParameters['category_id'] = categoryId.toString();
      if (paymentType == null || paymentType == 'all') {
        queryParameters['payment_type'] = 'donation';
      }
    }
    if (date != null && date.isNotEmpty) queryParameters['date'] = date;
    if (fromDate != null && fromDate.isNotEmpty) {
      queryParameters['from_date'] = fromDate;
    }
    if (toDate != null && toDate.isNotEmpty) {
      queryParameters['to_date'] = toDate;
    }
    if (trustName != null && trustName.isNotEmpty) {
      queryParameters['trust_name'] = trustName;
    }

    final uri = Uri.parse(requestUrl).replace(queryParameters: queryParameters);

    final dio = DioFactory.create();
    final response = await dio.request(
      uri.toString(),
      options: Options(
        method: 'GET',
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode == 200) {
      final data = response.data;
      final Map<String, dynamic> jsonData =
          data is String ? json.decode(data) : Map<String, dynamic>.from(data);

      if (jsonData['status'] == true) {
        final List<dynamic> list = jsonData['data'] ?? [];
        return list.map((e) => PaymentRecord.fromJson(e)).toList();
      } else {
        throw Exception(jsonData['message'] ?? 'Failed to fetch data');
      }
    } else {
      throw Exception('HTTP ${response.statusCode}: ${response.statusMessage}');
    }
  }

  Future<List<DonationCategory>> fetchDonationCategories() async {
    final token = await SharedPre.getStringValue(SharedPre.userToken);
    final requestUrl = '${AppConstants.BASE_URL}/api/donation-categories';

    final dio = DioFactory.create();
    final response = await dio.request(
      requestUrl,
      options: Options(
        method: 'GET',
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode == 200) {
      final data = response.data;
      final Map<String, dynamic> jsonData =
          data is String ? json.decode(data) : Map<String, dynamic>.from(data);

      if (jsonData['result'] == true || jsonData['status'] == true) {
        final List<dynamic> list = jsonData['data'] ?? [];
        return list
            .map((e) => DonationCategory.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(jsonData['message'] ?? 'Failed to fetch categories');
      }
    } else {
      throw Exception('HTTP ${response.statusCode}: ${response.statusMessage}');
    }
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final _service = PaymentHistoryService();
  late Future<List<PaymentRecord>> _future;

  // Active filter values (applied)
  String _paymentType = 'all';
  int? _categoryId;
  String _date = '';

  // Draft filter values (inside bottom sheet before Apply)
  String _draftPaymentType = 'all';
  int? _draftCategoryId;
  String _draftDate = '';

  static const Color _green = Color(0xFF1A6B3C);
  static const Color _greenLight = Color(0xFF2D9B5A);
  static const Color _greenFade = Color(0xFFE8F5EE);
  static const Color _bg = Color(0xFFF6F8F6);
  static const Color _cardBg = Colors.white;
  static const Color _textDark = Color(0xFF1A2E22);
  static const Color _textLight = Color(0xFF8FAF9A);

  List<DonationCategory> _donationCategories = [];

  /// True if any filter is active (for badge indicator)
  bool get _hasActiveFilter =>
      _paymentType != 'all' || _categoryId != null || _date.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchPaymentHistory();
    _loadDonationCategories();
  }

  Future<void> _loadDonationCategories() async {
    try {
      final categories = await _service.fetchDonationCategories();
      if (mounted) setState(() => _donationCategories = categories);
    } catch (_) {}
  }

  void _refresh() {
    setState(() {
      _future = _service.fetchPaymentHistory(
        paymentType: _paymentType == 'all' ? null : _paymentType,
        categoryId: _categoryId,
        date: _date.isEmpty ? null : _date,
      );
    });
  }

  void _openFilterSheet() {
    // Sync drafts with current applied values
    _draftPaymentType = _paymentType;
    _draftCategoryId = _categoryId;
    _draftDate = _date;

    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _FilterSheet(
        donationCategories: _donationCategories,
        initialPaymentType: _draftPaymentType,
        initialCategoryId: _draftCategoryId,
        initialDate: _draftDate,
        onApply: (paymentType, categoryId, date) {
          setState(() {
            _paymentType = paymentType;
            _categoryId = categoryId;
            _date = date;
          });
          _refresh();
        },
        onClear: () {
          setState(() {
            _paymentType = 'all';
            _categoryId = null;
            _date = '';
          });
          _refresh();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _buildCustomHeader(),
          // Active filter chips row (shown only when filters are applied)
          if (_hasActiveFilter) _buildActiveFilterChips(),
          Expanded(
            child: FutureBuilder<List<PaymentRecord>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildLoader();
                }
                if (snapshot.hasError) {
                  return _buildError(snapshot.error.toString());
                }
                final payments = snapshot.data ?? [];
                if (payments.isEmpty) return _buildEmpty();
                return _buildList(payments);
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────────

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
              'Payment History'.tr,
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
            Positioned(
              right: 10,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // IconButton(
                  //   icon:
                  //       const Icon(Icons.refresh_rounded, color: Colors.black),
                  //   onPressed: _refresh,
                  // ),
                  // Filter icon with active badge
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        icon:
                            const Icon(Icons.tune_rounded, color: Colors.black),
                        onPressed: _openFilterSheet,
                        tooltip: 'Filters',
                      ),
                      if (_hasActiveFilter)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE05C5C),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Active Filter Chips ─────────────────────────────────────────────────────

  Widget _buildActiveFilterChips() {
    return Container(
      color: _bg,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          if (_paymentType != 'all')
            _filterChip(
              label: _paymentType == 'donation'
                  ? 'Donation'.tr
                  : 'Membership Payment'.tr,
              onRemove: () {
                setState(() {
                  _paymentType = 'all';
                  _categoryId = null;
                });
                _refresh();
              },
            ),
          if (_categoryId != null)
            _filterChip(
              label: _donationCategories
                  .firstWhere(
                    (c) => c.id == _categoryId,
                    orElse: () =>
                        DonationCategory(id: 0, name: 'Category #$_categoryId'),
                  )
                  .name,
              onRemove: () {
                setState(() => _categoryId = null);
                _refresh();
              },
            ),
          if (_date.isNotEmpty)
            _filterChip(
              label: _formatDate(_date),
              onRemove: () {
                setState(() => _date = '');
                _refresh();
              },
            ),
        ],
      ),
    );
  }

  Widget _filterChip({required String label, required VoidCallback onRemove}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _greenFade,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _green.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: const TextStyle(
                  color: _green, fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close_rounded, size: 14, color: _green),
          ),
        ],
      ),
    );
  }

  // ── List ────────────────────────────────────────────────────────────────────

  Widget _buildList(List<PaymentRecord> payments) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16)
          .copyWith(bottom: 24, top: 8),
      itemCount: payments.length,
      itemBuilder: (context, index) =>
          _buildPaymentCard(payments[index], index),
    );
  }

  Widget _buildPaymentCard(PaymentRecord payment, int index) {
    final isSuccess = payment.status.toLowerCase() == 'success';
    final statusColor = isSuccess ? _green : const Color(0xFFE05C5C);
    final statusBg = isSuccess ? _greenFade : const Color(0xFFFFEEEE);
    final categoryLabel = payment.displayCategory;

    final typeLabel = payment.paymentType == 'donation'
        ? 'Donation'.tr
        : payment.paymentType == 'membership_payment'
            ? 'Membership'.tr
            : payment.paymentType;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + index * 60),
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)), child: child),
      ),
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _green.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _showDetail(payment),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Left Islamic icon ──────────────────────────────
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1A6B3C), Color(0xFF2D9B5A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Text(
                        '🕌',
                        style: TextStyle(fontSize: 26),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // ── Info rows ──────────────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row 1: TrustName  +  Status badge (right)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                payment.trustName,
                                style: const TextStyle(
                                  color: _textDark,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                payment.status.trim().isNotEmpty
                                    ? payment.status[0].toUpperCase() +
                                        payment.status.substring(1)
                                    : '',
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),

                        // Type chip  (left aligned)
                        _typeChip(typeLabel),
                        const SizedBox(height: 6),

                        // Row 4: Date (left)  |  Amount (right)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text('🗓', style: TextStyle(fontSize: 14)),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _formatDate(payment.date),
                                style: const TextStyle(
                                    color: _textLight, fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '₹${payment.amount.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: _textDark,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),

                        // Row 5: Category
                        // "Others" ho → otherCategory dikhao
                        // Normal category → donationCategory dikhao
                        if (payment.paymentType == 'donation') ...[
                          if (payment.isOthersCategory &&
                              payment.otherCategory != null &&
                              payment.otherCategory!.trim().isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                const Text('🏷',
                                    style: TextStyle(fontSize: 11)),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    payment.otherCategory!.trim(),
                                    style: const TextStyle(
                                        color: _textLight, fontSize: 14),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ] else if (!payment.isOthersCategory &&
                              payment.donationCategory != null &&
                              payment.donationCategory!.trim().isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                const Text('🏷',
                                    style: TextStyle(fontSize: 11)),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    payment.donationCategory!.trim(),
                                    style: const TextStyle(
                                        color: _textLight, fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _typeChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F0),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
            color: Color(0xFF4A7A5C),
            fontSize: 11,
            fontWeight: FontWeight.w600),
      ),
    );
  }

  void _showDetail(PaymentRecord payment) {
    showModalBottomSheet(
      context: this.context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _DetailSheet(payment: payment),
    );
  }

  Widget _buildLoader() => const Center(
        child: CircularProgressIndicator(color: _green, strokeWidth: 2.5),
      );

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                  color: Color(0xFFFFEEEE), shape: BoxShape.circle),
              child: const Icon(Icons.wifi_off_rounded,
                  size: 40, color: Color(0xFFE05C5C)),
            ),
            const SizedBox(height: 20),
            Text('Failed to load'.tr,
                style: TextStyle(
                    color: _textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF4A6355), fontSize: 13)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Retry'.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration:
                const BoxDecoration(color: _greenFade, shape: BoxShape.circle),
            child:
                const Icon(Icons.receipt_long_rounded, size: 48, color: _green),
          ),
          const SizedBox(height: 20),
          Text('No Payments Found'.tr,
              style: TextStyle(
                  color: _textDark, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Try adjusting your filters or check back later.'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF4A6355), fontSize: 13)),
          if (_hasActiveFilter) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _paymentType = 'all';
                  _categoryId = null;
                  _date = '';
                });
                _refresh();
              },
              icon: const Icon(Icons.clear_all_rounded, color: _green),
              label: Text('Clear Filters'.tr,
                  style: const TextStyle(color: _green)),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(String date) {
    try {
      // Try parsing as full datetime (with time)
      DateTime? dt = DateTime.tryParse(date);

      // Agar sirf date hai (yyyy-MM-dd), time nahi
      if (dt != null) {
        const months = [
          '',
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec'
        ];

        final day = dt.day.toString().padLeft(2, '0');
        final month = months[dt.month];
        final year = dt.year;

        // Time check — agar 00:00:00 hai toh time mat dikhao
        final hasTime = dt.hour != 0 || dt.minute != 0 || dt.second != 0;

        if (hasTime) {
          // 12-hour format with AM/PM
          final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
          final minute = dt.minute.toString().padLeft(2, '0');
          final period = dt.hour >= 12 ? 'PM' : 'AM';
          return '$day $month, $year  $hour:$minute $period';
        } else {
          return '$day $month, $year';
        }
      }

      // Fallback: manual split for "yyyy-MM-dd" format
      final parts = date.split('-');
      if (parts.length == 3) {
        const months = [
          '',
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec'
        ];
        final m = int.tryParse(parts[1]) ?? 0;
        return '${parts[2].padLeft(2, '0')} ${months[m]}, ${parts[0]}';
      }
    } catch (_) {}
    return date;
  }
}

// ─── Filter Bottom Sheet ──────────────────────────────────────────────────────

class _FilterSheet extends StatefulWidget {
  final List<DonationCategory> donationCategories;
  final String initialPaymentType;
  final int? initialCategoryId;
  final String initialDate;
  final void Function(String paymentType, int? categoryId, String date) onApply;
  final VoidCallback onClear;

  const _FilterSheet({
    required this.donationCategories,
    required this.initialPaymentType,
    required this.initialCategoryId,
    required this.initialDate,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _paymentType;
  int? _categoryId;
  late String _date;

  static const Color _green = Color(0xFF1A6B3C);
  static const Color _greenFade = Color(0xFFE8F5EE);
  static const Color _textDark = Color(0xFF1A2E22);
  static const Color _textLight = Color(0xFF8FAF9A);

  @override
  void initState() {
    super.initState();
    _paymentType = widget.initialPaymentType;
    _categoryId = widget.initialCategoryId;
    _date = widget.initialDate;
  }

  @override
  Widget build(BuildContext context) {
    // Localized labels used inside non-const widget trees to avoid using extension
    // methods inside const expressions (e.g. '.tr' cannot be used in const).
    final allCategoriesLabel = 'All Categories'.tr;

    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _greenFade,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child:
                      const Icon(Icons.tune_rounded, color: _green, size: 18),
                ),
                const SizedBox(width: 12),
                Text(
                  'Filter Payments'.tr,
                  style: TextStyle(
                    color: _textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _paymentType = 'all';
                      _categoryId = null;
                      _date = '';
                    });
                  },
                  child: Text('Reset'.tr,
                      style: const TextStyle(color: _green, fontSize: 13)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 20),

          // ── Payment Type ──────────────────────────────────────────────────
          _sectionLabel('Payment Type'.tr),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 8,
              children: [
                _typeToggle('all', 'All'.tr),
                _typeToggle('donation', 'Donation'.tr),
                _typeToggle('membership_payment', 'Membership'.tr),
              ],
            ),
          ),

          // ── Category (only for donation) ──────────────────────────────────
          if (_paymentType == 'donation') ...[
            const SizedBox(height: 20),
            _sectionLabel('Donation Category'.tr),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: DropdownButtonFormField<int?>(
                value: _categoryId,
                decoration: InputDecoration(
                  hintText: 'Select category'.tr,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _green),
                  ),
                ),
                items: [
                  DropdownMenuItem<int?>(
                      value: null, child: Text(allCategoriesLabel)),
                  ...widget.donationCategories.map((c) {
                    return DropdownMenuItem<int?>(
                        value: c.id, child: Text(c.name));
                  }),
                ],
                onChanged: (v) => setState(() => _categoryId = v),
              ),
            ),
          ],

          // ── Date ──────────────────────────────────────────────────────────
          const SizedBox(height: 20),
          _sectionLabel('Date'.tr),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GestureDetector(
              onTap: () async {
                final selected = await showDatePicker(
                  context: context,
                  initialDate: _date.isNotEmpty
                      ? DateTime.tryParse(_date) ?? DateTime.now()
                      : DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  builder: (context, child) => Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: _green,
                      ),
                    ),
                    child: child!,
                  ),
                );
                if (selected != null) {
                  setState(() {
                    _date = selected.toIso8601String().split('T').first;
                  });
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 16,
                        color: _date.isNotEmpty ? _green : _textLight),
                    const SizedBox(width: 10),
                    Text(
                      _date.isNotEmpty ? _formatDate(_date) : 'Select Date'.tr,
                      style: TextStyle(
                        color: _date.isNotEmpty ? _textDark : _textLight,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    if (_date.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() => _date = ''),
                        child: const Icon(Icons.close_rounded,
                            size: 16, color: _textLight),
                      ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 28),

          // ── Buttons ───────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      widget.onClear();
                      Get.back();
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: _green),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Clear All'.tr,
                        style: const TextStyle(color: _green)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onApply(_paymentType, _categoryId, _date);
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Apply Filters'.tr,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        label,
        style: const TextStyle(
          color: _textLight,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _typeToggle(String value, String label) {
    final selected = _paymentType == value;
    return GestureDetector(
      onTap: () => setState(() {
        _paymentType = value;
        if (value != 'donation') _categoryId = null;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? _green : _greenFade,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? _green : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : _green,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  String _formatDate(String date) {
    try {
      // Try parsing as full datetime (with time)
      DateTime? dt = DateTime.tryParse(date);

      // Agar sirf date hai (yyyy-MM-dd), time nahi
      if (dt != null) {
        const months = [
          '',
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec'
        ];

        final day = dt.day.toString().padLeft(2, '0');
        final month = months[dt.month];
        final year = dt.year;

        // Time check — agar 00:00:00 hai toh time mat dikhao
        final hasTime = dt.hour != 0 || dt.minute != 0 || dt.second != 0;

        if (hasTime) {
          // 12-hour format with AM/PM
          final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
          final minute = dt.minute.toString().padLeft(2, '0');
          final period = dt.hour >= 12 ? 'PM' : 'AM';
          return '$day $month, $year  $hour:$minute $period';
        } else {
          return '$day $month, $year';
        }
      }

      // Fallback: manual split for "yyyy-MM-dd" format
      final parts = date.split('-');
      if (parts.length == 3) {
        const months = [
          '',
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec'
        ];
        final m = int.tryParse(parts[1]) ?? 0;
        return '${parts[2].padLeft(2, '0')} ${months[m]}, ${parts[0]}';
      }
    } catch (_) {}
    return date;
  }
}

// ─── Detail Bottom Sheet ──────────────────────────────────────────────────────

class _DetailSheet extends StatelessWidget {
  final PaymentRecord payment;
  const _DetailSheet({required this.payment});

  static const Color _green = Color(0xFF1A6B3C);
  static const Color _greenFade = Color(0xFFE8F5EE);
  static const Color _textDark = Color(0xFF1A2E22);
  static const Color _textLight = Color(0xFF8FAF9A);

  @override
  Widget build(BuildContext context) {
    final isSuccess = payment.status.toLowerCase() == 'success';
    final categoryLabel = payment.displayCategory;
    final typeLabel = payment.paymentType == 'donation'
        ? 'Donation'
        : payment.paymentType == 'membership_payment'
            ? 'Membership Payment'
            : payment.paymentType;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Handle ──────────────────────────────────────────────────
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 12),

          // ── Islamic header banner ────────────────────────────────────
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A6B3C), Color(0xFF2D9B5A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  '₹${payment.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    isSuccess
                        ? '✓  ${'Payment Successful'.tr}'
                        : '✗  ${'Payment Failed'.tr}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Detail rows ──────────────────────────────────────────────
          _row(Icons.mosque_rounded, 'Trust Name'.tr, payment.trustName),

          // Trust types (Masjid, Madarsa, etc.)
          if (payment.trustTypeNames.isNotEmpty) ...[
            _divider(),
            _row(Icons.account_balance_rounded, 'Trust Types'.tr,
                payment.trustTypeNames.join(', ')),
          ],

          _divider(),
          _row(Icons.tag_rounded, 'Transaction ID'.tr,
              payment.transactionId.isNotEmpty ? payment.transactionId : '—'),
          _divider(),
          _row(Icons.calendar_today_rounded, 'Date'.tr,
              _formatDate(payment.date)),
          _divider(),
          _row(Icons.credit_card_rounded, 'Payment Type'.tr, typeLabel),

          // membership_payment ke liye payment_for dikhao
          if (payment.paymentType == 'membership_payment' &&
              payment.paymentFor != null &&
              payment.paymentFor!.trim().isNotEmpty) ...[
            _divider(),
            _row(Icons.date_range_rounded, 'Payment For'.tr,
                payment.paymentFor!.trim()),
          ],

          _divider(),

          _row(
            Icons.notes,
            'Description'.tr,
            payment.remarks.trim().isNotEmpty
                ? payment.remarks[0].toUpperCase() +
                    payment.remarks.substring(1)
                : 'Unknown'.tr,
          ),

          _row(
            Icons.verified_rounded,
            'Status'.tr,
            payment.status.trim().isNotEmpty
                ? payment.status[0].toUpperCase() + payment.status.substring(1)
                : 'Unknown'.tr,
            valueColor: isSuccess ? _green : const Color(0xFFE05C5C),
          ),

          // Category:
          // "Others" → otherCategory dikhao
          // Normal   → donationCategory dikhao
          if (payment.paymentType == 'donation') ...[
            if (payment.isOthersCategory &&
                payment.otherCategory != null &&
                payment.otherCategory!.trim().isNotEmpty) ...[
              _divider(),
              _row(Icons.category_rounded, 'Category'.tr,
                  payment.otherCategory!.trim()),
            ] else if (!payment.isOthersCategory &&
                payment.donationCategory != null &&
                payment.donationCategory!.trim().isNotEmpty) ...[
              _divider(),
              _row(Icons.category_rounded, 'Category'.tr,
                  payment.donationCategory!.trim()),
            ],
          ],

          const SizedBox(height: 20),

          // ── Close button ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text('Close'.tr,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _divider() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Divider(color: Colors.grey.shade100, height: 1),
      );

  /// Uniform row: green icon box | label (fixed width) | value (right)
  Widget _row(IconData icon, String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon in green rounded box — uniform for all rows
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _greenFade,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _green, size: 18),
          ),
          const SizedBox(width: 14),
          // Label — fixed width so all values start at same x
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: _textLight,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Value — expands, right-aligned
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? _textDark,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

// _DetailSheet class ke andar — yeh _formatDate replace karo
  String _formatDate(String date) {
    try {
      DateTime? dt = DateTime.tryParse(date);

      if (dt != null) {
        const months = [
          '',
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec'
        ];

        final day = dt.day.toString().padLeft(2, '0');
        final month = months[dt.month];
        final year = dt.year;

        final hasTime = dt.hour != 0 || dt.minute != 0 || dt.second != 0;

        if (hasTime) {
          final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
          final minute = dt.minute.toString().padLeft(2, '0');
          final period = dt.hour >= 12 ? 'PM' : 'AM';
          return '$day $month, $year  $hour:$minute $period';
        } else {
          return '$day $month, $year';
        }
      }

      final parts = date.split('-');
      if (parts.length == 3) {
        const months = [
          '',
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec'
        ];
        final m = int.tryParse(parts[1]) ?? 0;
        return '${parts[2].padLeft(2, '0')} ${months[m]}, ${parts[0]}';
      }
    } catch (_) {}
    return date;
  }
}
