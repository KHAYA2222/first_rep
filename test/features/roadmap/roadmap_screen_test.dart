import 'dart:async';

import 'package:first_rep/core/theme/app_theme.dart';
import 'package:first_rep/features/roadmap/data/program.dart';
import 'package:first_rep/features/roadmap/data/progress_repository.dart';
import 'package:first_rep/features/roadmap/data/roadmap_schedule.dart';
import 'package:first_rep/features/roadmap/presentation/roadmap_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeProgressRepository implements ProgressRepository {
  final schedules = StreamController<RoadmapSchedule>();
  RoadmapSchedule? saved;
  Set<String> completed = {'1-MON'};

  @override
  Stream<RoadmapSchedule> watchSchedule() => schedules.stream;

  @override
  Stream<Set<String>> watchCompleted(String? revision) =>
      Stream.value(revision == null ? completed : <String>{});

  @override
  Future<void> saveSchedule(RoadmapSchedule schedule) async {
    saved = schedule;
    schedules.add(
      RoadmapSchedule(
        startDate: schedule.startDate,
        weeks: schedule.weeks,
        weekdays: schedule.weekdays,
        breakStart: schedule.breakStart,
        breakEnd: schedule.breakEnd,
        revision: 'new',
      ),
    );
  }

  @override
  Future<void> setCompleted(
    String id,
    bool completed,
    String? revision,
  ) async {}
}

void main() {
  testWidgets('rejects invalid lengths and duplicate workout weekdays', (
    tester,
  ) async {
    final repository = FakeProgressRepository();
    addTearDown(repository.schedules.close);
    repository.schedules.add(RoadmapSchedule.initial());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: RoadmapScreen(repository: repository, onSignOut: () async {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set your schedule'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '53');
    await tester.tap(find.text('Save schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a number from 1 to 52.'), findsOneWidget);
    expect(repository.saved, isNull);

    await tester.enterText(find.byType(TextFormField), '12');
    final firstDay = find.byType(DropdownButtonFormField<int>).first;
    await tester.ensureVisible(firstDay);
    await tester.tap(firstDay);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tuesday').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a different weekday.'), findsWidgets);
    expect(repository.saved, isNull);
  });

  testWidgets('confirms changes before saving and resets visible progress', (
    tester,
  ) async {
    final repository = FakeProgressRepository();
    addTearDown(repository.schedules.close);
    repository.schedules.add(RoadmapSchedule.initial());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: RoadmapScreen(repository: repository, onSignOut: () async {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 of 48 activities completed'), findsOneWidget);

    await tester.tap(find.text('Set your schedule'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '8');
    await tester.tap(find.text('Save schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Reset progress?'), findsOneWidget);
    expect(repository.saved, isNull);
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(repository.saved, isNull);
    expect(find.text('1 of 48 activities completed'), findsOneWidget);

    await tester.tap(find.text('Set your schedule'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '8');
    await tester.tap(find.text('Save schedule'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset and save'));
    await tester.pumpAndSettle();
    expect(repository.saved?.weeks, 8);
    expect(find.text('0 of 32 activities completed'), findsOneWidget);
  });

  testWidgets('completed weeks are compact and cannot be reopened', (
    tester,
  ) async {
    final repository = FakeProgressRepository()
      ..completed = {
        for (final workout in Program.workouts) '1-${workout.day}',
      };
    addTearDown(repository.schedules.close);
    repository.schedules.add(RoadmapSchedule.initial());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: RoadmapScreen(repository: repository, onSignOut: () async {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Week 1'), 300);
    await tester.pumpAndSettle();

    expect(find.textContaining('Completed and locked'), findsOneWidget);
    expect(find.byIcon(Icons.lock), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);

    await tester.tap(find.text('Week 1'));
    await tester.pumpAndSettle();

    expect(find.byType(CheckboxListTile), findsNothing);
  });
}
