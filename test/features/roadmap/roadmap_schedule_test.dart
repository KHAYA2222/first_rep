import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:first_rep/features/roadmap/data/program.dart';
import 'package:first_rep/features/roadmap/data/roadmap_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'schedules workouts from the chosen start and preserves weekday order',
    () {
      final schedule = RoadmapSchedule(
        startDate: DateTime(2026, 1, 6),
        weeks: 2,
        weekdays: const [1, 2, 4, 6],
      );
      final dates = schedule.workoutDates();
      expect(dates[0]['TUE'], DateTime(2026, 1, 6));
      expect(dates[0]['MON'], DateTime(2026, 1, 12));
      expect(dates[1]['TUE'], DateTime(2026, 1, 13));
      expect(dates[1]['MON'], DateTime(2026, 1, 19));
    },
  );

  test(
    'pauses through an inclusive break and resumes each planned weekday',
    () {
      final schedule = RoadmapSchedule(
        startDate: DateTime(2026, 1, 5),
        weeks: 2,
        weekdays: const [1, 2, 4, 6],
        breakStart: DateTime(2026, 1, 6),
        breakEnd: DateTime(2026, 1, 10),
      );
      final dates = schedule.workoutDates();
      expect(dates[0]['MON'], DateTime(2026, 1, 5));
      expect(dates[0]['TUE'], DateTime(2026, 1, 13));
      expect(dates[0]['THU'], DateTime(2026, 1, 15));
      expect(dates[0]['SAT'], DateTime(2026, 1, 17));
      expect(dates[1]['MON'], DateTime(2026, 1, 19));
    },
  );

  test('supports customized weekdays across a year boundary', () {
    final schedule = RoadmapSchedule(
      startDate: DateTime(2026, 12, 31),
      weeks: 1,
      weekdays: const [7, 3, 5, 1],
      breakStart: DateTime(2027, 1, 1),
      breakEnd: DateTime(2027, 1, 2),
    );
    final dates = schedule.workoutDates().single;
    expect(dates['THU'], DateTime(2027, 1, 8));
    expect(dates['MON'], DateTime(2027, 1, 10));
    expect(dates['SAT'], DateTime(2027, 1, 11));
    expect(dates['TUE'], DateTime(2027, 1, 13));
  });

  test('scales original phase proportions to the program length', () {
    expect(Phase.ofWeek(1, totalWeeks: 24), Phase.foundation);
    expect(Phase.ofWeek(4, totalWeeks: 24), Phase.foundation);
    expect(Phase.ofWeek(5, totalWeeks: 24), Phase.building);
    expect(Phase.ofWeek(12, totalWeeks: 24), Phase.building);
    expect(Phase.ofWeek(13, totalWeeks: 24), Phase.development);
    expect(Phase.ofWeek(1, totalWeeks: 1), Phase.foundation);
  });

  test('rejects invalid stored schedules', () {
    expect(
      () => RoadmapSchedule.fromData({
        'startDate': Timestamp.fromDate(DateTime(2026)),
        'weeks': 12,
        'weekdays': [1, 1, 4, 6],
        'revision': 'new',
      }),
      throwsFormatException,
    );
  });

  test('stores calendar dates independently of the device time zone', () {
    final schedule = RoadmapSchedule(
      startDate: DateTime(2026, 12, 31),
      weeks: 2,
      weekdays: const [1, 2, 4, 6],
      breakStart: DateTime(2027, 1, 1),
      breakEnd: DateTime(2027, 1, 3),
    );
    final data = schedule.toData('revision');
    expect(
      (data['startDate'] as Timestamp).toDate().toUtc(),
      DateTime.utc(2026, 12, 31),
    );
    final restored = RoadmapSchedule.fromData(data);
    expect(restored.startDate, DateTime(2026, 12, 31));
    expect(restored.breakStart, DateTime(2027, 1, 1));
    expect(restored.breakEnd, DateTime(2027, 1, 3));
  });
}
