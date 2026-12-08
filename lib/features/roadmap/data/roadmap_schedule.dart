import 'package:cloud_firestore/cloud_firestore.dart';

import 'program.dart';

class RoadmapSchedule {
  const RoadmapSchedule({
    required this.startDate,
    required this.weeks,
    required this.weekdays,
    this.breakStart,
    this.breakEnd,
    this.revision,
  });

  final DateTime? startDate;
  final int weeks;
  final List<int> weekdays;
  final DateTime? breakStart;
  final DateTime? breakEnd;
  final String? revision;

  factory RoadmapSchedule.initial() => const RoadmapSchedule(
    startDate: null,
    weeks: Program.totalWeeks,
    weekdays: [
      DateTime.monday,
      DateTime.tuesday,
      DateTime.thursday,
      DateTime.saturday,
    ],
  );

  factory RoadmapSchedule.fromData(Map<String, dynamic> data) {
    final start = data['startDate'];
    final weeks = data['weeks'];
    final weekdays = data['weekdays'];
    final breakStart = data['breakStart'];
    final breakEnd = data['breakEnd'];
    final revision = data['revision'];
    if (start is! Timestamp ||
        weeks is! int ||
        weeks < 1 ||
        weeks > 52 ||
        weekdays is! List ||
        weekdays.length != Program.workouts.length ||
        weekdays.any((day) => day is! int || day < 1 || day > 7) ||
        weekdays.toSet().length != weekdays.length ||
        (breakStart != null && breakStart is! Timestamp) ||
        (breakEnd != null && breakEnd is! Timestamp) ||
        (breakStart == null) != (breakEnd == null) ||
        revision is! String ||
        revision.isEmpty) {
      throw const FormatException('Invalid roadmap schedule.');
    }
    final startDate = dateOnly(start.toDate().toUtc());
    final firstBreakDay = (breakStart as Timestamp?)?.toDate().toUtc();
    final lastBreakDay = (breakEnd as Timestamp?)?.toDate().toUtc();
    if (firstBreakDay != null &&
        lastBreakDay != null &&
        dateOnly(lastBreakDay).isBefore(dateOnly(firstBreakDay))) {
      throw const FormatException('Invalid roadmap break dates.');
    }
    return RoadmapSchedule(
      startDate: startDate,
      weeks: weeks,
      weekdays: List<int>.from(weekdays),
      breakStart: firstBreakDay == null ? null : dateOnly(firstBreakDay),
      breakEnd: lastBreakDay == null ? null : dateOnly(lastBreakDay),
      revision: revision,
    );
  }

  Map<String, Object?> toData(String newRevision) => {
    'startDate': Timestamp.fromDate(_asUtcDate(startDate!)),
    'weeks': weeks,
    'weekdays': weekdays,
    'breakStart': breakStart == null
        ? null
        : Timestamp.fromDate(_asUtcDate(breakStart!)),
    'breakEnd': breakEnd == null
        ? null
        : Timestamp.fromDate(_asUtcDate(breakEnd!)),
    'revision': newRevision,
  };

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime _asUtcDate(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  List<Map<String, DateTime>> workoutDates() {
    if (startDate == null) return [];
    final order = List<int>.generate(weekdays.length, (index) => index)
      ..sort(
        (a, b) => ((weekdays[a] - startDate!.weekday) % 7).compareTo(
          (weekdays[b] - startDate!.weekday) % 7,
        ),
      );
    var cursor = dateOnly(startDate!);
    final result = <Map<String, DateTime>>[];
    for (var week = 0; week < weeks; week++) {
      final dates = <String, DateTime>{};
      for (final index in order) {
        while (cursor.weekday != weekdays[index] || _isBreak(cursor)) {
          cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
        }
        dates[Program.workouts[index].day] = cursor;
        cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
      }
      result.add(dates);
    }
    return result;
  }

  bool _isBreak(DateTime date) =>
      breakStart != null &&
      !date.isBefore(breakStart!) &&
      !date.isAfter(breakEnd!);
}
