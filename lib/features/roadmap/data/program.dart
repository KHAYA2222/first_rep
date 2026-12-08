import 'package:flutter/material.dart';

import '../../demo/domain/exercise.dart';
import '../../demo/presentation/motion_library.dart';

enum Phase {
  foundation(
    'FOUNDATION',
    'Learn movements and establish consistency.',
    'Light weights • 2 sets',
  ),
  building(
    'BUILDING',
    'Build strength and improve endurance.',
    'Moderate weights • 3 sets',
  ),
  development(
    'DEVELOPMENT',
    'Increase resistance and develop fitness.',
    'Progressive weights • 3 sets',
  );

  const Phase(this.label, this.description, this.intensity);

  final String label;
  final String description;
  final String intensity;

  static Phase ofWeek(int week, {int totalWeeks = Program.totalWeeks}) {
    final scaledWeek = ((week - 1) * Program.totalWeeks ~/ totalWeeks) + 1;
    if (scaledWeek <= 2) return foundation;
    if (scaledWeek <= 6) return building;
    return development;
  }
}

class Workout {
  Workout({
    required this.day,
    required this.title,
    required this.icon,
    required this.exercises,
  });

  final String day;
  final String title;
  final IconData icon;
  final List<Exercise> exercises;
}

abstract final class Program {
  static const totalWeeks = 12;

  static final List<Workout> workouts = [
    Workout(
      day: 'MON',
      title: 'Upper Body',
      icon: Icons.fitness_center,
      exercises: [
        Exercise('Bench press', Motions.benchPress),
        Exercise('Lat pulldown', Motions.latPulldown),
        Exercise('Seated row', Motions.seatedRow),
        Exercise('Shoulder press', Motions.shoulderPress),
      ],
    ),
    Workout(
      day: 'TUE',
      title: 'Lower Body + Core',
      icon: Icons.directions_run,
      exercises: [
        Exercise('Squat', Motions.squat),
        Exercise('Leg curl', Motions.legCurl),
        Exercise('Calf raise', Motions.calfRaise),
        Exercise('Plank', Motions.plank),
      ],
    ),
    Workout(
      day: 'THU',
      title: 'Stamina & Cardio',
      icon: Icons.monitor_heart,
      exercises: [Exercise('Treadmill jog', Motions.jog)],
    ),
    Workout(
      day: 'SAT',
      title: 'Full Body',
      icon: Icons.sports_gymnastics,
      exercises: [
        Exercise('Incline press', Motions.inclinePress),
        Exercise('Bent-over row', Motions.bentOverRow),
        Exercise('Squat', Motions.squat),
        Exercise('Bicep curl', Motions.bicepCurl),
        Exercise('Triceps pushdown', Motions.tricepsPushdown),
      ],
    ),
  ];
}
