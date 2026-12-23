import 'package:deenverse/util/schedule_helper.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime t(int month, int day, [int hour = 0, int minute = 0]) =>
    DateTime(2026, month, day, hour, minute);

ScheduleSlot slot(String sd, String ed, [String? st, String? et]) =>
    ScheduleSlot(startDate: sd, endDate: ed, startTime: st, endTime: et);

void main() {
  group('single slot 2026-12-10..20 08:00-09:00', () {
    final slots = [slot('2026-12-10', '2026-12-20', '08:00', '09:00')];

    test('visible rules', () {
      expect(isScheduleActive(slots, t(12, 10, 8, 30)), isTrue);
      expect(isScheduleActive(slots, t(12, 10, 9, 0)), isFalse);
      expect(isScheduleActive(slots, t(12, 10, 7, 59)), isFalse);
      expect(isScheduleActive(slots, t(12, 9, 8, 30)), isFalse);
      expect(isScheduleActive(slots, t(12, 21, 8, 30)), isFalse);
      expect(isScheduleActive(slots, t(12, 15, 8, 30)), isTrue);
    });

    test('start is inclusive', () {
      expect(isScheduleActive(slots, t(12, 10, 8, 0)), isTrue);
    });
  });

  group('multiple slots', () {
    final slots = [
      slot('2026-12-10', '2026-12-10'),
      slot('2026-12-12', '2026-12-13'),
      slot('2026-12-15', '2026-12-25', '09:00', '10:00'),
    ];

    test('visible rules', () {
      expect(isScheduleActive(slots, t(12, 11, 12)), isFalse);
      expect(isScheduleActive(slots, t(12, 12, 12)), isTrue);
      expect(isScheduleActive(slots, t(12, 16, 9, 30)), isTrue);
      expect(isScheduleActive(slots, t(12, 16, 11)), isFalse);
    });

    test('all-day slot does not leak into the next day', () {
      expect(isScheduleActive(slots, t(12, 10, 23, 59)), isTrue);
      expect(isScheduleActive(slots, t(12, 11, 0, 0)), isFalse);
    });
  });

  group('overnight 2026-12-15..25 22:00-02:00', () {
    final slots = [slot('2026-12-15', '2026-12-25', '22:00', '02:00')];

    test('visible rules', () {
      expect(isScheduleActive(slots, t(12, 15, 23)), isTrue);
      expect(isScheduleActive(slots, t(12, 16, 1)), isTrue);
      expect(isScheduleActive(slots, t(12, 16, 3)), isFalse);
      expect(isScheduleActive(slots, t(12, 26, 1)), isTrue);
      expect(isScheduleActive(slots, t(12, 26, 3)), isFalse);
    });

    test('not active before first start (day before range)', () {
      expect(isScheduleActive(slots, t(12, 15, 1)), isFalse);
    });
  });

  group('empty / null schedules', () {
    test('always visible', () {
      expect(isScheduleActive(const [], t(1, 1)), isTrue);
      expect(isScheduleActive(parseSchedules(null), t(5, 5, 5)), isTrue);
      expect(isScheduleActive(parseSchedules([]), t(5, 5, 5)), isTrue);
    });
  });

  group('banners A, B, C', () {
    final a = [slot('2026-12-10', '2026-12-20', '08:00', '09:00')];
    final b = [slot('2026-12-10', '2026-12-20', '09:00', '10:00')];
    final c = [slot('2026-12-10', '2026-12-20', '09:00', '10:00')];
    final all = {'A': a, 'B': b, 'C': c};

    List<String> visible(DateTime now) => all.entries
        .where((e) => isScheduleActive(e.value, now))
        .map((e) => e.key)
        .toList();

    test('08:30 only A', () => expect(visible(t(12, 12, 8, 30)), ['A']));
    test('09:30 only B and C',
        () => expect(visible(t(12, 12, 9, 30)), ['B', 'C']));
  });

  group('parseSchedules', () {
    test('null and bad shapes give empty list', () {
      expect(parseSchedules(null), isEmpty);
      expect(parseSchedules('abc'), isEmpty);
      expect(parseSchedules({'a': 1}), isEmpty);
      expect(parseSchedules(42), isEmpty);
    });

    test('skips malformed entries and keeps valid ones', () {
      final slots = parseSchedules([
        null,
        'x',
        {'start_date': 'bad', 'end_date': '2026-12-20'},
        {'start_date': '2026-12-10'},
        {
          'start_date': '2026-12-10',
          'end_date': '2026-12-20',
          'start_time': '08:00',
          'end_time': '09:00',
        },
        {
          'start_date': '2026-12-10',
          'end_date': '2026-12-20',
          'start_time': null,
          'end_time': null,
        },
      ]);
      expect(slots.length, 2);
      expect(slots[0].startTime, '08:00');
      expect(slots[1].startTime, isNull);
      expect(slots[1].endTime, isNull);
    });

    test('accepts HH:mm:ss times', () {
      final slots = parseSchedules([
        {
          'start_date': '2026-12-10',
          'end_date': '2026-12-10',
          'start_time': '08:00:00',
          'end_time': '09:00:00',
        }
      ]);
      expect(isScheduleActive(slots, t(12, 10, 8, 30)), isTrue);
      expect(isScheduleActive(slots, t(12, 10, 9, 0)), isFalse);
    });
  });

  group('nextScheduleChange', () {
    final slots = [slot('2026-12-10', '2026-12-20', '08:00', '09:00')];
    // Results are IST wall-clock values stored as UTC DateTimes.
    DateTime u(int m, int d, [int h = 0, int mi = 0]) =>
        DateTime.utc(2026, m, d, h, mi);

    test('before the range -> first start', () {
      expect(nextScheduleChange(slots, u(12, 1, 12)), u(12, 10, 8, 0));
    });

    test('inside a slot -> slot end', () {
      expect(nextScheduleChange(slots, u(12, 12, 8, 30)), u(12, 12, 9, 0));
    });

    test('between slots -> next day start', () {
      expect(nextScheduleChange(slots, u(12, 12, 9, 30)), u(12, 13, 8, 0));
    });

    test('after the last slot -> null', () {
      expect(nextScheduleChange(slots, u(12, 20, 9, 0)), isNull);
      expect(nextScheduleChange(slots, u(12, 25, 9, 0)), isNull);
    });

    test('overnight: end falls on the next day', () {
      final o = [slot('2026-12-15', '2026-12-25', '22:00', '02:00')];
      expect(nextScheduleChange(o, u(12, 16, 1)), u(12, 16, 2, 0));
      expect(nextScheduleChange(o, u(12, 26, 1)), u(12, 26, 2, 0));
      expect(nextScheduleChange(o, u(12, 26, 3)), isNull);
    });

    test('empty slots -> null', () {
      expect(nextScheduleChange(const [], u(12, 1)), isNull);
    });
  });

  group('toIstWallClock', () {
    test('converts UTC instant to IST fields', () {
      final ist = toIstWallClock(DateTime.utc(2026, 12, 10, 3, 0));
      expect(ist.hour, 8);
      expect(ist.minute, 30);
      expect(ist.day, 10);
    });

    test('crosses midnight', () {
      final ist = toIstWallClock(DateTime.parse('2026-12-10T20:00:00Z'));
      expect(ist.day, 11);
      expect(ist.hour, 1);
      expect(ist.minute, 30);
    });
  });
}
