import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/body_model.dart';
import '../domain/motion.dart';
import 'exercise_painter.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/body_model.dart';
import '../domain/motion.dart';
import 'exercise_painter.dart';

abstract final class Motions {
  static final bicepCurl = Motion.between(
    name: 'Bicep curl',
    cue:
        'Pin your elbows to your sides and keep your torso still. '
        'Curl up, squeeze, then lower for a slow count of three.',
    forwardLabel: 'Curl up',
    reverseLabel: 'Lower slowly',
    start: const Pose(upperArm: 95, foreArm: 95),
    end: const Pose(upperArm: 95, foreArm: -75),
    anchor: const Anchor(Pin.ankle, Offset(150, kFootY)),
    foreground: (c, s, _) => Equipment.weight(c, s.wrist, 8),
  );

  static final tricepsPushdown = Motion.between(
    name: 'Triceps pushdown',
    cue:
        'Elbows stay glued to your ribs. Only the forearms move – '
        'press down until the arms are straight, then return with control.',
    forwardLabel: 'Press down',
    reverseLabel: 'Return slowly',
    start: const Pose(torso: 272, upperArm: 95, foreArm: -20),
    end: const Pose(torso: 272, upperArm: 95, foreArm: 90),
    anchor: const Anchor(Pin.ankle, Offset(110, kFootY)),
    backdrop: (c, s, _) {
      final pulley = Offset(s.elbow.dx + 16, 26);
      Equipment.frame(
        c,
        Offset(pulley.dx + 52, kGround),
        Offset(pulley.dx + 52, 26),
      );
      Equipment.frame(c, Offset(pulley.dx + 52, 26), pulley);
      Equipment.pulley(c, pulley);
    },
    foreground: (c, s, _) {
      Equipment.cable(c, Offset(s.elbow.dx + 16, 26), s.wrist);
      Equipment.handle(c, s.wrist, half: 6);
    },
  );

  static final shoulderPress = Motion.between(
    name: 'Shoulder press',
    cue:
        'Brace your core, press straight overhead until your arms lock out, '
        'then lower to shoulder height.',
    forwardLabel: 'Press overhead',
    reverseLabel: 'Lower to shoulders',
    start: const Pose(hand: Offset(8, 0)),
    end: const Pose(hand: Offset(0, -60)),
    anchor: const Anchor(Pin.ankle, Offset(140, kFootY)),
    foreground: (c, s, _) => Equipment.weight(c, s.wrist, 11),
  );

  static final benchPress = Motion.between(
    name: 'Bench press',
    cue:
        'Feet flat, shoulder blades pinched. Lower the bar to your mid-chest '
        'with control, then drive it straight back up.',
    forwardLabel: 'Lower to chest',
    reverseLabel: 'Press up',
    start: const Pose(torso: 180, thigh: 350, shin: 80, hand: Offset(0, -58)),
    end: const Pose(torso: 180, thigh: 350, shin: 80, hand: Offset(22, -20)),
    anchor: const Anchor(Pin.hip, Offset(150, 203)),
    backdrop: (c, s, _) {
      final top = s.hip.dy + 12;
      Equipment.pad(
        c,
        Offset(s.hip.dx - 92, top + 4),
        Offset(s.hip.dx + 48, top + 4),
        10,
      );
      Equipment.frame(
        c,
        Offset(s.hip.dx - 80, top + 8),
        Offset(s.hip.dx - 80, kGround),
      );
      Equipment.frame(
        c,
        Offset(s.hip.dx + 36, top + 8),
        Offset(s.hip.dx + 36, kGround),
      );
      Equipment.frame(
        c,
        Offset(s.shoulder.dx - 40, top),
        Offset(s.shoulder.dx - 40, s.hip.dy - 74),
      );
    },
    foreground: (c, s, _) => Equipment.weight(c, s.wrist, 12),
  );

  static final inclinePress = Motion.between(
    name: 'Incline press',
    cue:
        'Back flat against the pad. Lower the bar to your upper chest, '
        'then press up and slightly back over your shoulders.',
    forwardLabel: 'Lower to upper chest',
    reverseLabel: 'Press up',
    start: const Pose(torso: 225, thigh: -5, shin: 85, hand: Offset(14, -58)),
    end: const Pose(torso: 225, thigh: -5, shin: 85, hand: Offset(24, -4)),
    anchor: const Anchor(Pin.hip, Offset(130, 199)),
    backdrop: (c, s, _) {
      const lift = Offset(-8.5, 8.5);
      final backTop = s.shoulder + (s.shoulder - s.hip) * 0.55;
      Equipment.pad(c, s.hip + lift, backTop + lift, 10);
      Equipment.pad(c, s.hip.translate(-16, 15), s.hip.translate(34, 15), 8);
      Equipment.frame(c, backTop + lift, Offset(backTop.dx + lift.dx, kGround));
      Equipment.frame(
        c,
        s.hip.translate(34, 19),
        Offset(s.hip.dx + 34, kGround),
      );
    },
    foreground: (c, s, _) => Equipment.weight(c, s.wrist, 10),
  );

  static final latPulldown = Motion.between(
    name: 'Lat pulldown',
    cue:
        'Lean back slightly, lead with your elbows and pull the bar to your '
        'upper chest. Control it all the way back up.',
    forwardLabel: 'Pull bar to upper chest',
    reverseLabel: 'Return with control',
    start: const Pose(torso: 260, thigh: -5, shin: 90, hand: Offset(22, -56)),
    end: const Pose(torso: 260, thigh: -5, shin: 90, hand: Offset(20, 8)),
    anchor: const Anchor(Pin.hip, Offset(120, 198.7)),
    backdrop: (c, s, _) {
      final h = s.hip;
      final pulley = Offset(h.dx + 11, 24);
      Equipment.pad(c, h.translate(-24, 11), h.translate(16, 11), 8);
      Equipment.pad(c, h.translate(-13, -8), s.shoulder.translate(-13, 0), 8);
      Equipment.frame(c, h.translate(-4, 15), Offset(h.dx - 4, kGround));
      Equipment.frame(c, Offset(h.dx + 70, kGround), Offset(h.dx + 70, 24));
      Equipment.frame(c, Offset(h.dx + 70, 24), pulley);
      Equipment.frame(
        c,
        Offset(h.dx + 70, h.dy - 36),
        Offset(h.dx + 44, h.dy - 15),
      );
      Equipment.pad(
        c,
        Offset(h.dx + 28, h.dy - 15),
        Offset(h.dx + 46, h.dy - 15),
        8,
      );
      Equipment.pulley(c, pulley);
    },
    foreground: (c, s, _) {
      Equipment.cable(c, Offset(s.hip.dx + 11, 24), s.wrist);
      Equipment.handle(c, s.wrist, half: 16);
    },
  );

  static final seatedRow = Motion.between(
    name: 'Seated row',
    cue:
        'Sit tall, reach forward, then drive your elbows back and squeeze '
        'your shoulder blades together at the belly.',
    forwardLabel: 'Pull handle to belly',
    reverseLabel: 'Reach forward',
    start: const Pose(torso: 288, thigh: -20, shin: 40, hand: Offset(56, 8)),
    end: const Pose(torso: 262, thigh: -20, shin: 40, hand: Offset(8, 30)),
    anchor: const Anchor(Pin.hip, Offset(105, 205)),
    backdrop: (c, s, _) {
      final h = s.hip;
      final pulley = Offset(h.dx + 128, h.dy - 42);
      final platformY = s.toe.dy + 6;
      Equipment.pad(c, h.translate(-18, 11), h.translate(14, 11), 8);
      Equipment.frame(c, h.translate(-2, 15), Offset(h.dx - 2, kGround));
      Equipment.pad(
        c,
        Offset(s.ankle.dx - 14, platformY),
        Offset(s.ankle.dx + 40, platformY),
        6,
      );
      Equipment.frame(
        c,
        Offset(s.ankle.dx + 20, platformY),
        Offset(s.ankle.dx + 20, platformY - 46),
      );
      Equipment.frame(
        c,
        Offset(s.ankle.dx + 40, platformY),
        Offset(s.ankle.dx + 40, kGround),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(h.dx + 140, h.dy - 110, h.dx + 156, kGround),
          const Radius.circular(3),
        ),
        Paint()..color = AppColors.cushion,
      );
      Equipment.cable(c, pulley, Offset(h.dx + 140, pulley.dy));
      Equipment.pulley(c, pulley);
    },
    foreground: (c, s, _) {
      Equipment.cable(c, Offset(s.hip.dx + 128, s.hip.dy - 42), s.wrist);
      Equipment.handle(c, s.wrist, half: 7);
    },
  );

  static final bentOverRow = Motion.between(
    name: 'Bent-over row',
    cue:
        'Hinge at the hips, flat back, bar over mid-foot. Row to your lower '
        'ribs, squeeze, and lower with control.',
    forwardLabel: 'Row to lower ribs',
    reverseLabel: 'Lower with control',
    start: const Pose(torso: 315, thigh: 55, shin: 100, hand: Offset(-18, 52)),
    end: const Pose(torso: 315, thigh: 55, shin: 100, hand: Offset(-18, 26)),
    anchor: const Anchor(Pin.ankle, Offset(130, kFootY)),
    foreground: (c, s, _) => Equipment.weight(c, s.wrist, 11),
  );

  static final squat = Motion.between(
    name: 'Squat',
    cue:
        'Chest up, knees tracking over your toes. Sit hips back and down '
        'until thighs are parallel, then drive through your heels.',
    forwardLabel: 'Sit back and down',
    reverseLabel: 'Drive up',
    start: const Pose(torso: 275, upperArm: 100, foreArm: 270),
    end: const Pose(
      torso: 305,
      thigh: 8,
      shin: 105,
      upperArm: 100,
      foreArm: 270,
    ),
    anchor: const Anchor(Pin.ankle, Offset(140, kFootY)),
    foreground: (c, s, _) => Equipment.weight(c, s.wrist, 13),
  );

  static final legCurl = Motion.between(
    name: 'Leg curl',
    cue:
        'Hips pressed into the pad. Curl your heels towards your glutes, '
        'pause, and lower slowly without letting the weight drop.',
    forwardLabel: 'Curl heels to glutes',
    reverseLabel: 'Lower slowly',
    start: const Pose(
      torso: 180,
      thigh: 0,
      shin: 0,
      foot: 90,
      upperArm: 100,
      foreArm: 170,
    ),
    end: const Pose(
      torso: 180,
      thigh: 0,
      shin: -95,
      foot: -5,
      upperArm: 100,
      foreArm: 170,
    ),
    anchor: const Anchor(Pin.hip, Offset(170, 195)),
    backdrop: (c, s, _) {
      final padY = s.hip.dy + 14;
      Equipment.pad(
        c,
        Offset(s.hip.dx - 88, padY),
        Offset(s.hip.dx + 48, padY),
        10,
      );
      Equipment.frame(
        c,
        Offset(s.hip.dx - 70, padY),
        Offset(s.hip.dx - 70, kGround),
      );
      Equipment.frame(
        c,
        Offset(s.hip.dx + 36, padY),
        Offset(s.hip.dx + 36, kGround),
      );
    },
    foreground: (c, s, _) => Equipment.roller(c, s.ankle),
  );

  static final calfRaise = Motion.between(
    name: 'Calf raise',
    cue:
        'Stand tall with straight knees. Rise as high as you can onto the '
        'balls of your feet, pause, then lower your heels slowly.',
    forwardLabel: 'Rise onto toes',
    reverseLabel: 'Lower heels slowly',
    start: const Pose(upperArm: 92, foreArm: 92, foot: 0),
    end: const Pose(upperArm: 92, foreArm: 92, foot: 42),
    anchor: const Anchor(Pin.toe, Offset(162, kFootY)),
  );

  static final plank = Motion(
    name: 'Plank',
    cue:
        'Elbows under shoulders, body in one straight line from head to '
        'heels. Squeeze glutes and abs, breathe steadily.',
    forwardLabel: 'Hold 30–60 seconds',
    poseAt: (_) => const Pose(
      torso: 189,
      thigh: 9,
      shin: 9,
      foot: 80,
      upperArm: 90,
      foreArm: 180,
    ),
    anchor: const Anchor(Pin.wrist, Offset(55, 236)),
    isHold: true,
    backdrop: (c, s, _) =>
        Equipment.pad(c, const Offset(30, 238), const Offset(260, 238), 4),
  );

  static final jog = Motion(
    name: 'Treadmill jog',
    cue:
        'Stay tall with a slight forward lean, land under your hips, '
        'and swing your arms from the shoulders at a steady rhythm.',
    forwardLabel: 'Steady jogging rhythm',
    poseAt: _jogPose,
    anchor: const Anchor(Pin.lowestFoot, Offset(140, kFootY)),
    duration: const Duration(milliseconds: 800),
    cyclic: true,
    backdrop: (c, s, t) {
      final belt = RRect.fromRectAndRadius(
        const Rect.fromLTWH(20, kGround, 250, 10),
        const Radius.circular(5),
      );
      c.drawRRect(belt, Paint()..color = AppColors.cushion);
      final shift = (t * 170) % 34;
      final tick = Paint()
        ..color = Colors.white30
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var k = 0; k < 9; k++) {
        final x = 24 + k * 34 - shift;
        if (x < 24 || x > 262) continue;
        c.drawLine(Offset(x, kGround + 5), Offset(x + 12, kGround + 5), tick);
      }
      Equipment.frame(c, const Offset(256, kGround), const Offset(256, 120));
      c.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(236, 92, 40, 24),
          const Radius.circular(6),
        ),
        Paint()..color = AppColors.cushion,
      );
    },
  );

  /// One full stride cycle.
  static Pose _jogPose(double t) {
    final p = 2 * math.pi * t;
    final thigh = 90 - 38 * math.sin(p);
    final kneeFlexion = 35 + 30 * math.cos(p - 0.4);
    final shin = thigh + kneeFlexion;
    final upperArm = 90 + 32 * math.sin(p);
    return Pose(
      torso: 280,
      thigh: thigh,
      shin: shin,
      foot: shin - 90,
      upperArm: upperArm,
      foreArm: upperArm - 85,
    );
  }
}
