import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../demo/presentation/exercise_demo_sheet.dart';
import '../data/program.dart';

class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.progress,
    required this.completed,
    required this.total,
    required this.weeks,
  });

  final double progress;
  final int completed;
  final int total;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.heroCard,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$weeks WEEK CHALLENGE',
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Build a leaner.\nStronger you.',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Strength • Stamina • Consistency',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('YOUR OVERALL PROGRESS'),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: Colors.white12,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$completed of $total activities completed',
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.accent, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class WeekCard extends StatelessWidget {
  const WeekCard({
    super.key,
    required this.week,
    required this.totalWeeks,
    required this.workouts,
    this.dates,
    required this.isDone,
    required this.onToggle,
  });

  final int week;
  final int totalWeeks;
  final List<Workout> workouts;
  final Map<String, DateTime>? dates;
  final bool Function(Workout) isDone;
  final void Function(Workout, bool) onToggle;

  @override
  Widget build(BuildContext context) {
    final phase = Phase.ofWeek(week, totalWeeks: totalWeeks);
    final doneCount = workouts.where(isDone).length;
    final isLocked = doneCount == workouts.length;
    final orderedWorkouts = [...workouts];
    if (dates != null) {
      orderedWorkouts.sort((a, b) => dates![a.day]!.compareTo(dates![b.day]!));
    }
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLocked
              ? AppColors.accent.withValues(alpha: 0.35)
              : Colors.white10,
        ),
      ),
      child: isLocked
          ? ListTile(
              shape: shape,
              leading: CircleAvatar(
                backgroundColor: AppColors.accent.withValues(alpha: 0.12),
                child: const Icon(
                  Icons.lock,
                  size: 18,
                  color: AppColors.accent,
                ),
              ),
              title: Text(
                'Week $week',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${phase.label} • Completed and locked',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white54,
                ),
              ),
              trailing: const Icon(
                Icons.check_circle,
                color: AppColors.accent,
              ),
            )
          : ExpansionTile(
              initiallyExpanded: week == 1,
              shape: shape,
              collapsedShape: shape,
              leading: CircleAvatar(
                backgroundColor: AppColors.accent.withValues(alpha: 0.12),
                child: Text(
                  '$week',
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                'Week $week',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${phase.label} • $doneCount/${workouts.length} completed',
                style: const TextStyle(fontSize: 11, color: Colors.white54),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        phase.description,
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final workout in orderedWorkouts)
                        WorkoutTile(
                          workout: workout,
                          phase: phase,
                          date: dates?[workout.day],
                          done: isDone(workout),
                          onChanged: (value) =>
                              onToggle(workout, value),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class WorkoutTile extends StatelessWidget {
  const WorkoutTile({
    super.key,
    required this.workout,
    required this.phase,
    this.date,
    required this.done,
    required this.onChanged,
  });

  final Workout workout;
  final Phase phase;
  final DateTime? date;
  final bool done;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    // Material (not a coloured Container) so tap effects stay visible.
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.tile,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              value: done,
              activeColor: AppColors.accent,
              checkColor: Colors.black,
              controlAffinity: ListTileControlAffinity.trailing,
              secondary: Icon(workout.icon, color: AppColors.accent),
              title: Text(
                '${date == null ? workout.day : MaterialLocalizations.of(context).formatMediumDate(date!)} • ${workout.title}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                phase.intensity,
                style: const TextStyle(fontSize: 11, color: Colors.white54),
              ),
              onChanged: (value) => onChanged(value ?? false),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final exercise in workout.exercises)
                    ActionChip(
                      avatar: const Icon(
                        Icons.play_circle_outline,
                        size: 18,
                        color: AppColors.accent,
                      ),
                      label: Text(
                        exercise.name,
                        style: const TextStyle(fontSize: 11),
                      ),
                      side: const BorderSide(color: Colors.white12),
                      backgroundColor: Colors.transparent,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => showExerciseDemo(context, exercise),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HolidayCard extends StatelessWidget {
  const HolidayCard({super.key, this.breakStart, this.breakEnd});

  final DateTime? breakStart;
  final DateTime? breakEnd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.holidayCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.directions_run, color: AppColors.accent),
              SizedBox(width: 10),
              Text(
                'GYM BREAK ROUTINE',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            breakStart == null
                ? 'Add an optional break in your schedule.'
                : '${MaterialLocalizations.of(context).formatMediumDate(breakStart!)} - ${MaterialLocalizations.of(context).formatMediumDate(breakEnd!)}',
            style: const TextStyle(color: AppColors.accent),
          ),
          const SizedBox(height: 8),
          const Text(
            'Jogging • Push-ups • Squats • Planks',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          const Text(
            'Stay active while the gym is closed. '
            'Rest when needed and resume strength training afterwards.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
