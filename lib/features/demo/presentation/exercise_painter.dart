import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/body_model.dart';
import '../domain/motion.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/body_model.dart';
import '../domain/motion.dart';

class ExercisePainter extends CustomPainter {
  ExercisePainter({required this.motion, required this.animation})
    : super(repaint: animation);

  final Motion motion;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / kStageW, size.height / kStageH);
    canvas
      ..save()
      ..translate(
        (size.width - kStageW * scale) / 2,
        (size.height - kStageH * scale) / 2,
      )
      ..scale(scale);

    final t = animation.value;
    final rawNear = Skeleton.fromPose(motion.poseAt(t));
    final rawFar = motion.cyclic
        ? Skeleton.fromPose(motion.poseAt((t + 0.5) % 1))
        : null;

    final shift = motion.anchor.shiftFor(rawNear, rawFar);
    final near = rawNear.shifted(shift);
    final far = rawFar?.shifted(shift);

    Equipment.floor(canvas);
    motion.backdrop?.call(canvas, near, t);
    if (far != null) FigureRenderer.draw(canvas, far, nearSide: false);
    FigureRenderer.draw(canvas, near);
    motion.foreground?.call(canvas, near, t);

    canvas.restore();
  }

  @override
  bool shouldRepaint(ExercisePainter oldDelegate) =>
      oldDelegate.motion != motion;
}

abstract final class FigureRenderer {
  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;

  static void _polyline(Canvas canvas, List<Offset> points, Paint paint) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, paint);
  }

  static void draw(Canvas canvas, Skeleton s, {bool nearSide = true}) {
    final alpha = nearSide ? 1.0 : 0.4;
    final clothes = AppColors.accent.withValues(alpha: alpha);
    final skin = AppColors.skin.withValues(alpha: alpha);
    final shoe = Colors.white.withValues(alpha: alpha * 0.85);

    // Leg and shoe
    _polyline(canvas, [s.hip, s.knee, s.ankle], _stroke(clothes, 10));
    canvas.drawLine(s.heel, s.toe, _stroke(shoe, 6));

    // Torso and head belong to the near side only
    if (nearSide) {
      canvas.drawLine(s.hip, s.shoulder, _stroke(clothes, 14));
      canvas.drawCircle(s.head, Body.headRadius, Paint()..color = skin);
    }

    // Arm and hand
    _polyline(canvas, [s.shoulder, s.elbow, s.wrist], _stroke(skin, 8));
    canvas.drawCircle(s.wrist, 4.5, Paint()..color = skin);
  }
}

abstract final class Equipment {
  static Paint _line(Color color, double width) => Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static void floor(Canvas c) => c.drawLine(
    const Offset(0, kGround),
    const Offset(kStageW, kGround),
    _line(Colors.white24, 2),
  );

  static void frame(Canvas c, Offset a, Offset b) =>
      c.drawLine(a, b, _line(AppColors.metal, 4));

  static void pad(Canvas c, Offset a, Offset b, double thickness) =>
      c.drawLine(a, b, _line(AppColors.cushion, thickness));

  static void cable(Canvas c, Offset a, Offset b) =>
      c.drawLine(a, b, _line(Colors.white38, 1.5));

  static void handle(Canvas c, Offset center, {double half = 12}) => c.drawLine(
    center.translate(-half, 0),
    center.translate(half, 0),
    _line(Colors.white70, 4),
  );

  static void pulley(Canvas c, Offset p) {
    c.drawCircle(p, 6, Paint()..color = AppColors.metal);
    c.drawCircle(p, 6, _line(Colors.white54, 1.5));
  }

  static void roller(Canvas c, Offset p) {
    c.drawCircle(p, 6, Paint()..color = AppColors.cushion);
    c.drawCircle(p, 6, _line(AppColors.metal, 2));
  }

  /// Weight plate seen from the side.
  static void weight(Canvas c, Offset center, double radius) {
    c.drawCircle(center, radius, Paint()..color = const Color(0xFF232B22));
    c.drawCircle(center, radius, _line(AppColors.accent, 3));
    c.drawCircle(center, radius * 0.3, Paint()..color = AppColors.accent);
  }
}
