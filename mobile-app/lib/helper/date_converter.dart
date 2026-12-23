import 'package:intl/intl.dart';

class DateConverter {
  static String formatDate(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd hh:mm:ss').format(dateTime);
  }

  static String estimatedDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy').format(dateTime);
  }

  static String dateTimeStringToDateOnly(String dateTime) {
    return DateFormat('dd MMM yyyy')
        .format(DateFormat('yyyy-MM-dd HH:mm:ss').parse(dateTime));
  }

  static DateTime dateTimeStringToDate(String dateTime) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').parse(dateTime);
  }

  static DateTime convertStringToDatetime(String dateTime) {
    return DateFormat("yyyy-MM-ddTHH:mm:ss.SSS").parse(dateTime);
  }

  static DateTime isoStringToLocalDate(String dateTime) {
    return DateFormat('yyyy-MM-ddTHH:mm:ss.SSS').parse(dateTime);
  }

  static String isoStringToLocalDateOnly(String dateTime) {
    return DateFormat('dd MMM yyyy').format(isoStringToLocalDate(dateTime));
  }

  static String isoStringToLocalAMPM(String dateTime) {
    return DateFormat('a').format(isoStringToLocalDate(dateTime));
  }

  static String localDateToIsoString(DateTime dateTime) {
    return DateFormat('yyyy-MM-ddTHH:mm:ss.SSS').format(dateTime);
  }

  static String formatPrayerTime(String time24, bool is24Hour) {
    try {
      final dateTime = DateFormat("HH:mm").parse(time24);
      return is24Hour
          ? DateFormat("HH:mm").format(dateTime)
          : DateFormat("hh:mm a").format(dateTime);
    } catch (e) {
      return time24;
    }
  }

  static String formatPrayerTime1(String time24, bool is12Hour) {
    try {
      final dateTime = DateFormat("HH:mm").parse(time24);
      return is12Hour
          ? DateFormat("HH:mm a").format(dateTime)
          : DateFormat("hh:mm a").format(dateTime);
    } catch (e) {
      return time24;
    }
  }

  /// Parses API prayer times like "4:15 AM" or "16:15" onto a base date for comparison.
  static DateTime parsePrayerTimeOnBaseDate(String time, {DateTime? baseDate}) {
    final trimmed = time.trim();
    if (trimmed.isEmpty) {
      throw FormatException('Empty prayer time');
    }

    final base = baseDate ?? DateTime(2000, 1, 1);

    for (final pattern in ['h:mm a', 'hh:mm a', 'H:mm a']) {
      try {
        final parsed = DateFormat(pattern).parse(trimmed);
        return DateTime(
            base.year, base.month, base.day, parsed.hour, parsed.minute);
      } catch (_) {}
    }

    final normalized = trimmed.contains(':') && !trimmed.toUpperCase().contains('M')
        ? (trimmed.split(':').length == 2 ? '$trimmed:00' : trimmed)
        : trimmed;

    for (final pattern in ['HH:mm:ss', 'H:mm:ss', 'HH:mm', 'H:mm']) {
      try {
        final parsed = DateFormat(pattern).parse(normalized);
        return DateTime(
            base.year, base.month, base.day, parsed.hour, parsed.minute);
      } catch (_) {}
    }

    throw FormatException('Invalid prayer time: $time');
  }
}
