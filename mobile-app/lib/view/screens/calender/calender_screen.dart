import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'package:deenverse/theme/light_theme.dart';

import '../../../theme/app_color.dart';

class DynamicCalendarScreen extends StatefulWidget {
  final bool appBackButton;
  const DynamicCalendarScreen({super.key, this.appBackButton = false});
  @override
  _DynamicCalendarScreenState createState() => _DynamicCalendarScreenState();
}

class _DynamicCalendarScreenState extends State<DynamicCalendarScreen> {
  DateTime currentDate = DateTime.now();
  DateTime? selectedDate;

  Map<String, Map<String, dynamic>> events = {};
  String hijriMonthName = '';
  String hijriYear = '';

  String convertToArabicNumbers(String input) {
    if (Get.locale?.languageCode != 'ur') {
      return "";
    }
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', ' ٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    for (int i = 0; i < english.length; i++) {
      input = input.replaceAll(english[i], arabic[i]);
    }
    return input;
  }

  List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  // Sunday-first week days as per image
  List<String> weekDays = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
    fetchHolidays(currentDate.year, currentDate.month);
  }

  Future<void> fetchHolidays(int year, int month) async {
    try {
      final response = await http.get(
          Uri.parse('https://api.aladhan.com/v1/gToHCalendar/$month/$year'));
      if (response.statusCode == 200) {
        final List jsonData = json.decode(response.body)['data'];
        Map<String, Map<String, dynamic>> newEvents = {};

        if (jsonData.isNotEmpty) {
          var firstItem = jsonData.first;
          setState(() {
            hijriMonthName = firstItem['hijri']['month']['en'];
            hijriYear = firstItem['hijri']['year'];
          });
        }

        for (var item in jsonData) {
          String dateStr = item['gregorian']['date'];
          List<String> holidays = List<String>.from(item['hijri']['holidays']);
          String hijriDate = item['hijri']['date'];
          String hijriMonth = item['hijri']['month']['en'];
          String hijriDay = item['hijri']['day'];

          List<String> parts = dateStr.split('-');
          String formattedDate = '${parts[2]}-${parts[1]}-${parts[0]}';

          newEvents[formattedDate] = {
            'holidays': holidays,
            'hijriDate': hijriDate,
            'hijriMonth': hijriMonth,
            'hijriDay': hijriDay,
          };
        }

        setState(() => events = newEvents);
      }
    } catch (e) {
      debugPrint("Error fetching holidays: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.appBackButton,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        // When from bottom nav, don't pop
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            _buildCustomHeader(context, showBack: widget.appBackButton),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildCalendarCard(context),
                    _buildEventsSection(context),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildCustomHeader(BuildContext context, {bool showBack = false}) {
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
            if (showBack)
              Positioned(
                left: 8,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Colors.black, size: 22),
                  onPressed: () => Get.back(),
                ),
              ),
            Center(
              child: Text(
                'Islamic Calendar'.tr,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Calendar Card ────────────────────────────────────────────────────────

  Widget _buildCalendarCard(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.07),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildMonthNavigation(context),
              const SizedBox(height: 16),
              _buildWeekDaysHeader(context),
              const SizedBox(height: 8),
              _buildCalendarGrid(context),
            ],
          ),
        );
      },
    );
  }

  // ─── Month Navigation ─────────────────────────────────────────────────────

  Widget _buildMonthNavigation(BuildContext context) {
    String selectedHijriMonth = '';
    String selectedHijriYear = '';
    if (selectedDate != null) {
      String key = DateFormat('yyyy-MM-dd').format(selectedDate!);
      if (events.containsKey(key)) {
        selectedHijriMonth = events[key]!['hijriMonth'] ?? '';
        selectedHijriYear = events[key]!['hijriDate']?.split('-')[2] ?? '';
      }
    }

    String hijriDisplay = '';
    if (selectedHijriMonth.isNotEmpty && selectedHijriYear.isNotEmpty) {
      hijriDisplay = '$selectedHijriMonth $selectedHijriYear AH';
    } else if (hijriMonthName.isNotEmpty && hijriYear.isNotEmpty) {
      hijriDisplay = '$hijriMonthName $hijriYear AH';
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left arrow
        _navArrow(context, Icons.chevron_left, _previousMonth),

        // Month/Hijri title (center)
        Expanded(
          child: Column(
            children: [
              Text(
                '${monthNames[currentDate.month - 1].tr} ${currentDate.year}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              if (hijriDisplay.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  hijriDisplay,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColor.secondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),

        // Right arrow
        _navArrow(context, Icons.chevron_right, _nextMonth),
      ],
    );
  }

  Widget _navArrow(BuildContext context, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            color: Theme.of(context).textTheme.bodyLarge?.color, size: 22),
      ),
    );
  }

  // ─── Week Days Header ─────────────────────────────────────────────────────

  Widget _buildWeekDaysHeader(BuildContext context) {
    return Row(
      children: weekDays.map((d) {
        final bool isFri = d == 'FRI';
        return Expanded(
          child: Center(
            child: Text(
              d,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isFri ? AppColor.secondary : Theme.of(context).hintColor,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─── Calendar Grid ────────────────────────────────────────────────────────

  Widget _buildCalendarGrid(BuildContext context) {
    List<Widget> rows = [];

    // Sunday-first: weekday 1=Mon ... 7=Sun → offset = (weekday % 7)
    DateTime firstDay = DateTime(currentDate.year, currentDate.month, 1);
    int startOffset = firstDay.weekday % 7; // Sun=0, Mon=1, ..., Sat=6
    DateTime startDate = firstDay.subtract(Duration(days: startOffset));

    for (int week = 0; week < 6; week++) {
      List<Widget> days = [];
      for (int i = 0; i < 7; i++) {
        DateTime date = startDate.add(Duration(days: week * 7 + i));
        days.add(Expanded(child: _buildDateCell(context, date)));
      }
      rows.add(Row(children: days));
      if (week < 5) rows.add(const SizedBox(height: 4));
    }

    return Column(children: rows);
  }

  Widget _buildDateCell(BuildContext context, DateTime date) {
    bool isCurrentMonth = date.month == currentDate.month;
    String dateKey = DateFormat('yyyy-MM-dd').format(date);
    bool isSelected = selectedDate != null &&
        dateKey == DateFormat('yyyy-MM-dd').format(selectedDate!);
    bool isToday = dateKey == DateFormat('yyyy-MM-dd').format(DateTime.now());
    bool hasEvent = events.containsKey(dateKey) &&
        (events[dateKey]!['holidays'] as List).isNotEmpty;
    String? hijriDay = events[dateKey]?['hijriDay'];

    // Friday column index = 5 (0-indexed in SUN-first)
    bool isFriday = date.weekday == DateTime.friday;

    // Colors
    Color? bgColor;
    Color? borderColor;
    double borderWidth = 0;

    if (isSelected) {
      bgColor = AppColor.secondary;
      borderColor = null;
    } else if (isToday) {
      bgColor = null;
      borderColor = AppColor.secondary;
      borderWidth = 2;
    }

    // Has crescent icon (holiday)
    final bool showCrescent = hasEvent;

    return GestureDetector(
      onTap: () => setState(() => selectedDate = date),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 1),
        height: 48,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: borderColor != null
              ? Border.all(color: borderColor, width: borderWidth)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Gregorian date number
            Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected || isToday || hasEvent
                    ? FontWeight.bold
                    : FontWeight.normal,
                color: isSelected
                    ? Colors.white
                    : isCurrentMonth
                        ? isFriday
                            ? AppColor.secondary
                            : Theme.of(context).textTheme.bodyLarge?.color
                        : Theme.of(context).disabledColor,
              ),
            ),
            // Hijri day number (small, below)
            if (hijriDay != null && hijriDay.isNotEmpty)
              Text(
                hijriDay,
                style: TextStyle(
                  fontSize: 9,
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.85)
                      : isCurrentMonth
                          ? Theme.of(context).hintColor
                          : Theme.of(context).disabledColor,
                ),
              ),
            // Event dot
            if (showCrescent && !isSelected)
              Container(
                margin: const EdgeInsets.only(top: 1),
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColor.secondary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─── Events Section ───────────────────────────────────────────────────────

  Widget _buildEventsSection(BuildContext context) {
    List<MapEntry<String, Map<String, dynamic>>> currentMonthEvents =
        events.entries.where((e) {
      DateTime date = DateTime.parse(e.key);
      return date.month == currentDate.month && date.year == currentDate.year;
    }).toList()
          ..sort((a, b) => a.key.compareTo(b.key));

    List<MapEntry<String, Map<String, dynamic>>> holidayEntries =
        currentMonthEvents
            .where((e) => (e.value['holidays'] as List).isNotEmpty)
            .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 12),
            child: Text(
              'Upcoming Events'.tr,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ),
          if (holidayEntries.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text('No events this month'.tr,
                    style: TextStyle(color: Theme.of(context).hintColor)),
              ),
            )
          else
            ListView.builder(
              // Use builder for better performance
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: holidayEntries.length,
              itemBuilder: (ctx, index) {
                var entry = holidayEntries[index];
                DateTime date = DateTime.parse(entry.key);
                var hijriDate = entry.value['hijriDate'] as String;
                var hijriMonth = entry.value['hijriMonth'] as String;
                var holidays = List<String>.from(entry.value['holidays']);

                return Column(
                  children: holidays
                      .map((e) => _buildEventItem(
                          context, date, e, hijriDate, hijriMonth))
                      .toList(),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEventItem(
    BuildContext context,
    DateTime date,
    String event,
    String hijriDate,
    String hijriMonth,
  ) {
    final String dayStr = date.day.toString().padLeft(2, '0');
    final String monthAbbr =
        monthNames[date.month - 1].substring(0, 3).toUpperCase();

    return Container(
      margin:
          const EdgeInsets.only(bottom: 12), // Consistent spacing between cards
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16), // Rounded as per image
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        // Taaki left green bar aur content hamesha same height ke rahein
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Left Date Badge ---
            Container(
              width: 75, // Device-wise consistent width
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppColor.secondary.withOpacity(0.08), // Light green tint
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    monthAbbr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.secondary,
                    ),
                  ),
                  Text(
                    dayStr,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColor.secondary,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),

            // --- Right Event Details ---
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      event,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$hijriDate • $hijriMonth',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).hintColor.withOpacity(0.7),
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

  // ─── Navigation Helpers ───────────────────────────────────────────────────

  void _previousMonth() {
    setState(
        () => currentDate = DateTime(currentDate.year, currentDate.month - 1));
    fetchHolidays(currentDate.year, currentDate.month);
  }

  void _nextMonth() {
    setState(
        () => currentDate = DateTime(currentDate.year, currentDate.month + 1));
    fetchHolidays(currentDate.year, currentDate.month);
  }

  void _goToToday() {
    setState(() {
      currentDate = DateTime.now();
      selectedDate = DateTime.now();
    });
    fetchHolidays(currentDate.year, currentDate.month);
  }
}
