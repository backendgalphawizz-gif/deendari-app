/// Schedule (date range + daily time window) helpers.
///
/// All `now` values passed to the functions in this file are treated as an
/// **IST (+05:30) wall-clock** value: only the year / month / day / hour /
/// minute / second fields are read, never the timezone of the [DateTime].
/// Use [toIstWallClock] to convert a real instant to that convention.
library;

/// IST offset used by the server.
const Duration kIstOffset = Duration(hours: 5, minutes: 30);

/// Converts an instant to a [DateTime] whose fields hold the IST wall-clock
/// (independent of the phone's timezone).
DateTime toIstWallClock(DateTime instant) => instant.toUtc().add(kIstOffset);

/// One schedule slot: on EVERY day from [startDate] to [endDate] (inclusive)
/// show the item between [startTime] (inclusive) and [endTime] (exclusive).
class ScheduleSlot {
  final String startDate; // yyyy-MM-dd
  final String endDate; // yyyy-MM-dd
  final String? startTime; // HH:mm (null = all day)
  final String? endTime; // HH:mm (null = all day)

  const ScheduleSlot({
    required this.startDate,
    required this.endDate,
    this.startTime,
    this.endTime,
  });

  factory ScheduleSlot.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic v) {
      if (v == null) return null;
      final s = v.toString().trim();
      if (s.isEmpty || s.toLowerCase() == 'null') return null;
      return s;
    }

    return ScheduleSlot(
      startDate: clean(json['start_date']) ?? '',
      endDate: clean(json['end_date']) ?? '',
      startTime: clean(json['start_time']),
      endTime: clean(json['end_time']),
    );
  }

  @override
  String toString() =>
      'ScheduleSlot($startDate..$endDate ${startTime ?? '-'}-${endTime ?? '-'})';
}

/// Null-safe parser. Returns an empty list for null or a bad shape, and skips
/// entries that are malformed (not a map, or without valid dates).
List<ScheduleSlot> parseSchedules(dynamic raw) {
  if (raw is! List) return const [];
  final result = <ScheduleSlot>[];
  for (final item in raw) {
    if (item is! Map) continue;
    try {
      final slot = ScheduleSlot.fromJson(Map<String, dynamic>.from(item));
      if (_parseDay(slot.startDate) == null ||
          _parseDay(slot.endDate) == null) {
        continue;
      }
      result.add(slot);
    } catch (_) {
      // ignore malformed slot
    }
  }
  return result;
}

/// True when the item is visible at [now] (IST wall-clock).
/// An empty [slots] list means "no restriction" -> true.
bool isScheduleActive(List<ScheduleSlot> slots, DateTime now) {
  if (slots.isEmpty) return true;
  final n = _normalize(now);
  final today = DateTime.utc(n.year, n.month, n.day);
  final yesterday = today.subtract(const Duration(days: 1));

  for (final slot in slots) {
    final range = _range(slot);
    if (range == null) continue;
    // Check today's window and the overnight window that began yesterday.
    for (final day in [today, yesterday]) {
      if (!_inRange(day, range)) continue;
      final w = _window(slot, day);
      if (!n.isBefore(w.start) && n.isBefore(w.end)) return true;
    }
  }
  return false;
}

/// The next moment (IST wall-clock) at which visibility could flip: the next
/// slot start or the end of the current slot. Null when nothing is left.
DateTime? nextScheduleChange(List<ScheduleSlot> slots, DateTime now) {
  final n = _normalize(now);
  final today = DateTime.utc(n.year, n.month, n.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final tomorrow = today.add(const Duration(days: 1));

  DateTime? best;
  void consider(DateTime c) {
    if (!c.isAfter(n)) return;
    if (best == null || c.isBefore(best!)) best = c;
  }

  for (final slot in slots) {
    final range = _range(slot);
    if (range == null) continue;

    final days = <DateTime>[];
    if (tomorrow.isBefore(range.$1)) {
      days.add(range.$1); // slot starts in the future
    } else {
      for (final d in [yesterday, today, tomorrow]) {
        if (_inRange(d, range)) days.add(d);
      }
    }
    for (final d in days) {
      final w = _window(slot, d);
      consider(w.start);
      consider(w.end);
    }
  }
  return best;
}

// ── internals ───────────────────────────────────────────────────────────────

DateTime _normalize(DateTime t) =>
    DateTime.utc(t.year, t.month, t.day, t.hour, t.minute, t.second);

DateTime? _parseDay(String s) {
  final m = RegExp(r'^\s*(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(s);
  if (m == null) return null;
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
  return DateTime.utc(y, mo, d);
}

/// Minutes since midnight, or null when missing / unparsable.
int? _parseMinutes(String? s) {
  if (s == null) return null;
  final m = RegExp(r'^\s*(\d{1,2}):(\d{2})').firstMatch(s);
  if (m == null) return null;
  final h = int.parse(m.group(1)!);
  final min = int.parse(m.group(2)!);
  if (h > 24 || min > 59) return null;
  return h * 60 + min;
}

(DateTime, DateTime)? _range(ScheduleSlot slot) {
  final s = _parseDay(slot.startDate);
  final e = _parseDay(slot.endDate);
  if (s == null || e == null) return null;
  return (s, e);
}

bool _inRange(DateTime day, (DateTime, DateTime) range) =>
    !day.isBefore(range.$1) && !day.isAfter(range.$2);

/// Window that starts on [day] (may end on the next day for overnight slots).
({DateTime start, DateTime end}) _window(ScheduleSlot slot, DateTime day) {
  final s = _parseMinutes(slot.startTime) ?? 0;
  var e = _parseMinutes(slot.endTime) ?? 1440;
  if (e <= s) e += 1440; // overnight (or full 24h when start == end)
  return (
    start: day.add(Duration(minutes: s)),
    end: day.add(Duration(minutes: e)),
  );
}
