import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Context;

import '../../../helper/auth_interceptor.dart';
import '../../../util/app_constants.dart';
import '../../../util/shard_prefrences.dart';

// ─── Model ────────────────────────────────────────────────────────────────────

class InquiryRecord {
  final int id;
  final String name;
  final String trustName;
  final String mobile;
  final List<String> categories;
  final String address;
  final String? title;
  final String? description;
  final String category;
  final String status;
  final String? remarks;
  final String createdAt;
  final String updatedAt;

  InquiryRecord({
    required this.id,
    required this.name,
    required this.trustName,
    required this.mobile,
    required this.categories,
    required this.address,
    required this.category,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.title,
    this.description,
    this.remarks,
  });

  factory InquiryRecord.fromJson(Map<String, dynamic> json) {
    return InquiryRecord(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      trustName: json['trust_name'] ?? '',
      mobile: json['mobile'] ?? '',
      categories: (json['categories'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      address: json['address'] ?? '',
      title: json['title'],
      description: json['description'],
      category: json['category'] ?? '',
      status: json['status'] ?? '',
      remarks: json['remarks'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  /// Status badge color helper
  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'new':
        return const Color(0xFF1A6B3C);
      case 'in_progress':
      case 'inprogress':
        return const Color(0xFFD97706);
      case 'resolved':
      case 'closed':
        return const Color(0xFF2563EB);
      case 'rejected':
        return const Color(0xFFE05C5C);
      default:
        return const Color(0xFF8FAF9A);
    }
  }

  Color get statusBgColor {
    switch (status.toLowerCase()) {
      case 'new':
        return const Color(0xFFE8F5EE);
      case 'in_progress':
      case 'inprogress':
        return const Color(0xFFFEF3C7);
      case 'resolved':
      case 'closed':
        return const Color(0xFFEFF6FF);
      case 'rejected':
        return const Color(0xFFFFEEEE);
      default:
        return const Color(0xFFF0F4F0);
    }
  }

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'new':
        return 'New';
      case 'in_progress':
      case 'inprogress':
        return 'In Progress';
      case 'resolved':
        return 'Resolved';
      case 'closed':
        return 'Closed';
      case 'rejected':
        return 'Rejected';
      default:
        return status.isNotEmpty
            ? status[0].toUpperCase() + status.substring(1)
            : '';
    }
  }
}

// ─── Service ──────────────────────────────────────────────────────────────────

class InquiryHistoryService {
  Future<List<InquiryRecord>> fetchInquiries({
    String? status,
    String? category,
    String? date,
  }) async {
    final token = await SharedPre.getStringValue(SharedPre.userToken);
    final requestUrl = '${AppConstants.BASE_URL}/api/inquiries';

    final queryParameters = <String, String>{};
    if (status != null && status != 'all') {
      queryParameters['status'] = status;
    }
    if (category != null && category != 'all') {
      queryParameters['category'] = category;
    }
    if (date != null && date.isNotEmpty) {
      queryParameters['date'] = date;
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
        return list.map((e) => InquiryRecord.fromJson(e)).toList();
      } else {
        throw Exception(jsonData['message'] ?? 'Failed to fetch data');
      }
    } else {
      throw Exception('HTTP ${response.statusCode}: ${response.statusMessage}');
    }
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class InquiryHistoryScreen extends StatefulWidget {
  const InquiryHistoryScreen({super.key});

  @override
  State<InquiryHistoryScreen> createState() => _InquiryHistoryScreenState();
}

class _InquiryHistoryScreenState extends State<InquiryHistoryScreen> {
  final _service = InquiryHistoryService();
  late Future<List<InquiryRecord>> _future;

  // Active filter values
  String _status = 'all';
  String _date = '';

  static const Color _green = Color(0xFF1A6B3C);
  static const Color _greenFade = Color(0xFFE8F5EE);
  static const Color _bg = Color(0xFFF6F8F6);
  static const Color _cardBg = Colors.white;
  static const Color _textDark = Color(0xFF1A2E22);
  static const Color _textLight = Color(0xFF8FAF9A);

  bool get _hasActiveFilter => _status != 'all' || _date.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchInquiries();
  }

  void _refresh() {
    setState(() {
      _future = _service.fetchInquiries(
        status: _status == 'all' ? null : _status,
        date: _date.isEmpty ? null : _date,
      );
    });
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _InquiryFilterSheet(
        initialStatus: _status,
        initialDate: _date,
        onApply: (status, date) {
          setState(() {
            _status = status;
            _date = date;
          });
          _refresh();
        },
        onClear: () {
          setState(() {
            _status = 'all';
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
          if (_hasActiveFilter) _buildActiveFilterChips(),
          Expanded(
            child: FutureBuilder<List<InquiryRecord>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildLoader();
                }
                if (snapshot.hasError) {
                  return _buildError(snapshot.error.toString());
                }
                final inquiries = snapshot.data ?? [];
                if (inquiries.isEmpty) return _buildEmpty();
                return _buildList(inquiries);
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
              'Inquiry History'.tr,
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
            // Positioned(
            //   right: 10,
            //   child: Stack(
            //     clipBehavior: Clip.none,
            //     children: [
            //       IconButton(
            //         icon: const Icon(Icons.tune_rounded, color: Colors.black),
            //         onPressed: _openFilterSheet,
            //         tooltip: 'Filters',
            //       ),
            //       if (_hasActiveFilter)
            //         Positioned(
            //           top: 6,
            //           right: 6,
            //           child: Container(
            //             width: 9,
            //             height: 9,
            //             decoration: const BoxDecoration(
            //               color: Color(0xFFE05C5C),
            //               shape: BoxShape.circle,
            //             ),
            //           ),
            //         ),
            //     ],
            //   ),
            // ),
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
          if (_status != 'all')
            _filterChip(
              label: _statusLabel(_status),
              onRemove: () {
                setState(() => _status = 'all');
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

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return 'New';
      case 'in_progress':
        return 'In Progress';
      case 'resolved':
        return 'Resolved';
      case 'closed':
        return 'Closed';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  // ── List ────────────────────────────────────────────────────────────────────

  Widget _buildList(List<InquiryRecord> inquiries) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16)
          .copyWith(bottom: 24, top: 8),
      itemCount: inquiries.length,
      itemBuilder: (context, index) =>
          _buildInquiryCard(inquiries[index], index),
    );
  }

  Widget _buildInquiryCard(InquiryRecord inquiry, int index) {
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
            onTap: () => _showDetail(inquiry),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Left icon ──────────────────────────────────────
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
                      child: Text('📋', style: TextStyle(fontSize: 26)),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // ── Info rows ──────────────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row 1: Trust Name + Status badge
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                inquiry.trustName,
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
                                color: inquiry.statusBgColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                inquiry.statusLabel,
                                style: TextStyle(
                                  color: inquiry.statusColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),

                        // Row 2: Mobile
                        Row(
                          children: [
                            const Icon(Icons.phone_rounded,
                                size: 13, color: _textLight),
                            const SizedBox(width: 4),
                            Text(
                              inquiry.mobile,
                              style: const TextStyle(
                                  color: _textLight, fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),

                        // Row 3: Categories chips
                        if (inquiry.categories.isNotEmpty)
                          Wrap(
                            spacing: 5,
                            runSpacing: 4,
                            children: inquiry.categories
                                .map((cat) => _categoryChip(cat))
                                .toList(),
                          ),
                        const SizedBox(height: 6),

                        // Row 4: Date
                        Row(
                          children: [
                            const Text('🗓', style: TextStyle(fontSize: 13)),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _formatDate(inquiry.createdAt),
                                style: const TextStyle(
                                    color: _textLight, fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        // Row 5: Address (truncated)
                        if (inquiry.address.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.location_on_rounded,
                                  size: 13, color: _textLight),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  inquiry.address,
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

  Widget _categoryChip(String label) {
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

  void _showDetail(InquiryRecord inquiry) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _InquiryDetailSheet(inquiry: inquiry),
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
                style: const TextStyle(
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
            child: const Icon(Icons.inbox_rounded, size: 48, color: _green),
          ),
          const SizedBox(height: 20),
          Text('No Inquiries Found'.tr,
              style: const TextStyle(
                  color: _textDark, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Try adjusting your filters or check back later.'.tr,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF4A6355), fontSize: 13)),
          if (_hasActiveFilter) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _status = 'all';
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

// ─── Filter Bottom Sheet ──────────────────────────────────────────────────────

class _InquiryFilterSheet extends StatefulWidget {
  final String initialStatus;
  final String initialDate;
  final void Function(String status, String date) onApply;
  final VoidCallback onClear;

  const _InquiryFilterSheet({
    required this.initialStatus,
    required this.initialDate,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<_InquiryFilterSheet> createState() => _InquiryFilterSheetState();
}

class _InquiryFilterSheetState extends State<_InquiryFilterSheet> {
  late String _status;
  late String _date;

  static const Color _green = Color(0xFF1A6B3C);
  static const Color _greenFade = Color(0xFFE8F5EE);
  static const Color _textDark = Color(0xFF1A2E22);
  static const Color _textLight = Color(0xFF8FAF9A);

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _date = widget.initialDate;
  }

  @override
  Widget build(BuildContext context) {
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
                  'Filter Inquiries'.tr,
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() {
                    _status = 'all';
                    _date = '';
                  }),
                  child: Text('Reset'.tr,
                      style: const TextStyle(color: _green, fontSize: 13)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 20),

          // ── Status ───────────────────────────────────────────────────────
          _sectionLabel('Status'.tr),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _statusToggle('all', 'All'.tr),
                _statusToggle('new', 'New'.tr),
                _statusToggle('in_progress', 'In Progress'.tr),
                _statusToggle('resolved', 'Resolved'.tr),
                _statusToggle('closed', 'Closed'.tr),
                _statusToggle('rejected', 'Rejected'.tr),
              ],
            ),
          ),

          // ── Date ─────────────────────────────────────────────────────────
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
                      colorScheme: const ColorScheme.light(primary: _green),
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
                      widget.onApply(_status, _date);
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

  Widget _statusToggle(String value, String label) {
    final selected = _status == value;
    return GestureDetector(
      onTap: () => setState(() => _status = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? _green : _greenFade,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? _green : Colors.transparent),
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
        return '$day $month, $year';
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

// ─── Detail Bottom Sheet ──────────────────────────────────────────────────────

class _InquiryDetailSheet extends StatelessWidget {
  final InquiryRecord inquiry;
  const _InquiryDetailSheet({required this.inquiry});

  static const Color _green = Color(0xFF1A6B3C);
  static const Color _greenFade = Color(0xFFE8F5EE);
  static const Color _textDark = Color(0xFF1A2E22);
  static const Color _textLight = Color(0xFF8FAF9A);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 16),

            // ── Header banner ────────────────────────────────────────────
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
                  const Text('📋', style: TextStyle(fontSize: 44)),
                  const SizedBox(height: 10),
                  Text(
                    inquiry.trustName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      inquiry.statusLabel,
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
            const SizedBox(height: 16),

            // ── Detail rows ──────────────────────────────────────────────
            _row(Icons.person_rounded, 'Name'.tr, inquiry.name),
            _divider(),
            _row(Icons.phone_rounded, 'Mobile'.tr, inquiry.mobile),
            _divider(),
            _row(Icons.mosque_rounded, 'Trust Name'.tr, inquiry.trustName),

            if (inquiry.categories.isNotEmpty) ...[
              _divider(),
              _rowWidget(
                Icons.category_rounded,
                'Categories'.tr,
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  children: inquiry.categories
                      .map((cat) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _greenFade,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(cat,
                                style: const TextStyle(
                                    color: _green,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600)),
                          ))
                      .toList(),
                ),
              ),
            ],

            _divider(),
            _row(Icons.location_on_rounded, 'Address'.tr, inquiry.address,
                maxLines: 3),

            if (inquiry.title != null && inquiry.title!.trim().isNotEmpty) ...[
              _divider(),
              _row(Icons.title_rounded, 'Title'.tr, inquiry.title!.trim()),
            ],

            if (inquiry.description != null &&
                inquiry.description!.trim().isNotEmpty) ...[
              _divider(),
              _row(Icons.description_rounded, 'Description'.tr,
                  inquiry.description!.trim(),
                  maxLines: 5),
            ],

            if (inquiry.remarks != null &&
                inquiry.remarks!.trim().isNotEmpty) ...[
              _divider(),
              _row(Icons.comment_rounded, 'Remarks'.tr, inquiry.remarks!.trim(),
                  maxLines: 3),
            ],

            _divider(),
            _row(Icons.calendar_today_rounded, 'Created'.tr,
                _formatDate(inquiry.createdAt)),
            _divider(),
            _row(
              Icons.verified_rounded,
              'Status'.tr,
              inquiry.statusLabel,
              valueColor: inquiry.statusColor,
            ),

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
      ),
    );
  }

  Widget _divider() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Divider(color: Colors.grey.shade100, height: 1),
      );

  Widget _row(IconData icon, String label, String value,
      {Color? valueColor, int maxLines = 2}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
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
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? _textDark,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowWidget(IconData icon, String label, Widget valueWidget) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          Expanded(
              child:
                  Align(alignment: Alignment.centerRight, child: valueWidget)),
        ],
      ),
    );
  }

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
