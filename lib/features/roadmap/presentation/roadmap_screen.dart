import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../data/program.dart';
import '../data/progress_repository.dart';
import '../data/roadmap_schedule.dart';
import 'roadmap_widgets.dart';
import 'schedule_dialog.dart';

class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({super.key, required this.onSignOut, this.repository});

  final Future<void> Function() onSignOut;
  final ProgressRepository? repository;

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  late final _repository = widget.repository ?? ProgressRepository();
  late final Stream<RoadmapSchedule> _scheduleStream = _repository
      .watchSchedule();
  Stream<Set<String>>? _completedStream;
  String? _completedRevision;
  bool _signingOut = false;
  bool _savingSchedule = false;

  static String _id(int week, Workout w) => '$week-${w.day}';

  Future<void> _toggle(String id, bool done, String? revision) async {
    try {
      await _repository.setCompleted(id, done, revision);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not save progress.')));
    }
  }

  Future<void> _editSchedule(RoadmapSchedule current) async {
    final schedule = await showDialog<RoadmapSchedule>(
      context: context,
      builder: (context) => ScheduleDialog(schedule: current),
    );
    if (schedule == null || !mounted) return;
    final unchanged =
        current.startDate == schedule.startDate &&
        current.weeks == schedule.weeks &&
        current.breakStart == schedule.breakStart &&
        current.breakEnd == schedule.breakEnd &&
        List.generate(
          current.weekdays.length,
          (index) => index,
        ).every((index) => current.weekdays[index] == schedule.weekdays[index]);
    if (unchanged) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
          'Saving this schedule starts a new roadmap and resets your completed workouts.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset and save'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _savingSchedule = true);
    try {
      await _repository.saveSchedule(schedule);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          const SnackBar(content: Text('Could not save your schedule.')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingSchedule = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MY FITNESS JOURNEY',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 15,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: _signingOut
                ? null
                : () async {
                    setState(() => _signingOut = true);
                    try {
                      await widget.onSignOut();
                    } catch (_) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Could not sign out. Please try again.'),
                        ),
                      );
                    } finally {
                      if (mounted) setState(() => _signingOut = false);
                    }
                  },
          ),
        ],
      ),
      body: StreamBuilder<RoadmapSchedule>(
        stream: _scheduleStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load your roadmap.'));
          }
          final schedule = snapshot.data;
          if (schedule == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_completedStream == null ||
              _completedRevision != schedule.revision) {
            _completedRevision = schedule.revision;
            _completedStream = _repository.watchCompleted(schedule.revision);
          }
          return StreamBuilder<Set<String>>(
            key: ValueKey(schedule.revision),
            stream: _completedStream,
            builder: (context, progressSnapshot) {
              if (progressSnapshot.hasError) {
                return const Center(
                  child: Text('Unable to load your progress.'),
                );
              }
              final completed = progressSnapshot.data;
              if (completed == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return _content(completed, schedule);
            },
          );
        },
      ),
    );
  }

  Widget _content(Set<String> completed, RoadmapSchedule schedule) {
    final workouts = Program.workouts;
    final total = schedule.weeks * workouts.length;
    final dates = schedule.workoutDates();
    final localizations = MaterialLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        HeroCard(
          progress: completed.length / total,
          completed: completed.length,
          total: total,
          weeks: schedule.weeks,
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _savingSchedule ? null : () => _editSchedule(schedule),
          icon: const Icon(Icons.calendar_month),
          label: Text(
            schedule.startDate == null
                ? 'Set your schedule'
                : 'Schedule starts ${localizations.formatMediumDate(schedule.startDate!)}',
          ),
        ),
        const SizedBox(height: 25),
        Row(
          children: [
            StatCard(
              value: '${schedule.weeks}',
              label: 'Weeks',
              icon: Icons.calendar_month,
            ),
            const SizedBox(width: 10),
            StatCard(
              value: '${workouts.length}',
              label: 'Days / week',
              icon: Icons.fitness_center,
            ),
            const SizedBox(width: 10),
            StatCard(
              value: '${7 - workouts.length}',
              label: 'Rest days',
              icon: Icons.bedtime,
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Text(
          'YOUR ROADMAP',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Complete each activity and keep moving forward.',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 18),
        for (var week = 1; week <= schedule.weeks; week++)
          WeekCard(
            key: ValueKey(week),
            week: week,
            totalWeeks: schedule.weeks,
            workouts: workouts,
            dates: dates.isEmpty ? null : dates[week - 1],
            isDone: (w) => completed.contains(_id(week, w)),
            onToggle: (w, done) =>
                _toggle(_id(week, w), done, schedule.revision),
          ),
        const SizedBox(height: 15),
        HolidayCard(
          breakStart: schedule.breakStart,
          breakEnd: schedule.breakEnd,
        ),
        const SizedBox(height: 25),
        const Center(
          child: Text(
            'CONSISTENCY OVER PERFECTION.',
            style: TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}
