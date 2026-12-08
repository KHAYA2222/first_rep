import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/body_model.dart';
import '../domain/exercise.dart';
import '../domain/motion.dart';
import 'exercise_painter.dart';

Future<void> showExerciseDemo(BuildContext context, Exercise exercise) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.background,
    builder: (_) => ExerciseDemoSheet(exercise: exercise),
  );
}

class ExerciseDemoSheet extends StatefulWidget {
  const ExerciseDemoSheet({super.key, required this.exercise});

  final Exercise exercise;

  @override
  State<ExerciseDemoSheet> createState() => _ExerciseDemoSheetState();
}

class _ExerciseDemoSheetState extends State<ExerciseDemoSheet>
    with SingleTickerProviderStateMixin {
  late final Motion _motion = widget.exercise.motion;
  late final AnimationController _controller;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _motion.duration);
    // Cyclic motions (running) stay linear so the stride loops smoothly.
    _progress = _motion.cyclic
        ? _controller
        : CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
    if (!_motion.isHold) _play();
  }

  void _play() => _controller.repeat(reverse: !_motion.cyclic);

  void _togglePlayback() {
    setState(() {
      _controller.isAnimating ? _controller.stop() : _play();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _motion.name.toUpperCase(),
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: kStageW / kStageH,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(18),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: CustomPaint(
                  size: Size.infinite,
                  painter: ExercisePainter(
                    motion: _motion,
                    animation: _progress,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (!_motion.isHold) ...[
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: _togglePlayback,
                  icon: Icon(
                    _controller.isAnimating ? Icons.pause : Icons.play_arrow,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final label = _controller.status == AnimationStatus.reverse
                        ? _motion.reverseLabel
                        : _motion.forwardLabel;
                    return Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _motion.cue,
            style: const TextStyle(color: Colors.white70, height: 1.4),
          ),
        ],
      ),
    );
  }
}
