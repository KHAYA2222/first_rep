import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

const double kStageW = 300;
const double kStageH = 260;
const double kGround = 240;
const double kFootY = 237; // ankle / toe height with a foot flat on the floor

abstract final class Body {
  static const torso = 60.0;
  static const neck = 18.0;
  static const upperArm = 32.0;
  static const foreArm = 30.0;
  static const thigh = 42.0;
  static const shin = 42.0;
  static const foot = 14.0;
  static const headRadius = 12.0;
}

Offset _dir(double degrees) {
  final r = degrees * math.pi / 180;
  return Offset(math.cos(r), math.sin(r));
}

/// Angles in degrees: 0 = right, 90 = down, 180 = left, 270 = up.
class Pose {
  const Pose({
    this.torso = 270,
    this.thigh = 90,
    this.shin = 90,
    this.foot = 0,
    this.upperArm = 90,
    this.foreArm = 90,
    this.hand,
    this.bend = 1,
  });

  final double torso;
  final double thigh;
  final double shin;
  final double foot;
  final double upperArm;
  final double foreArm;

  /// Hand target relative to the shoulder (inverse kinematics).
  final Offset? hand;

  /// Which way the elbow bends (+1 or -1) when [hand] is used.
  final double bend;

  static Pose lerp(Pose a, Pose b, double t) {
    double mix(double x, double y) => x + (y - x) * t;
    final ha = a.hand;
    final hb = b.hand;
    return Pose(
      torso: mix(a.torso, b.torso),
      thigh: mix(a.thigh, b.thigh),
      shin: mix(a.shin, b.shin),
      foot: mix(a.foot, b.foot),
      upperArm: mix(a.upperArm, b.upperArm),
      foreArm: mix(a.foreArm, b.foreArm),
      hand: (ha != null && hb != null) ? Offset.lerp(ha, hb, t) : null,
      bend: a.bend,
    );
  }
}

class Skeleton {
  const Skeleton({
    required this.hip,
    required this.shoulder,
    required this.head,
    required this.elbow,
    required this.wrist,
    required this.knee,
    required this.ankle,
    required this.toe,
  });

  final Offset hip;
  final Offset shoulder;
  final Offset head;
  final Offset elbow;
  final Offset wrist;
  final Offset knee;
  final Offset ankle;
  final Offset toe;

  Offset get heel => ankle - (toe - ankle) * (4 / Body.foot);

  /// Forward kinematics with the hip at the origin.
  factory Skeleton.fromPose(Pose pose) {
    final torsoDir = _dir(pose.torso);
    final shoulder = torsoDir * Body.torso;
    final head = shoulder + torsoDir * Body.neck;
    final knee = _dir(pose.thigh) * Body.thigh;
    final ankle = knee + _dir(pose.shin) * Body.shin;
    final toe = ankle + _dir(pose.foot) * Body.foot;

    var upperAngle = pose.upperArm;
    var foreAngle = pose.foreArm;
    final hand = pose.hand;
    if (hand != null) {
      final solved = _solveArm(hand, pose.bend);
      upperAngle = solved.$1;
      foreAngle = solved.$2;
    }
    final elbow = shoulder + _dir(upperAngle) * Body.upperArm;
    final wrist = elbow + _dir(foreAngle) * Body.foreArm;

    return Skeleton(
      hip: Offset.zero,
      shoulder: shoulder,
      head: head,
      elbow: elbow,
      wrist: wrist,
      knee: knee,
      ankle: ankle,
      toe: toe,
    );
  }

  Skeleton shifted(Offset d) => Skeleton(
    hip: hip + d,
    shoulder: shoulder + d,
    head: head + d,
    elbow: elbow + d,
    wrist: wrist + d,
    knee: knee + d,
    ankle: ankle + d,
    toe: toe + d,
  );
}

/// Two-bone inverse kinematics. Returns (upperArm°, foreArm°).
(double, double) _solveArm(Offset target, double bend) {
  const upper = Body.upperArm;
  const fore = Body.foreArm;
  final reach = target.distance
      .clamp((upper - fore).abs() + 0.01, upper + fore - 0.01)
      .toDouble();
  final base = math.atan2(target.dy, target.dx);
  final cosShoulder =
      ((upper * upper + reach * reach - fore * fore) / (2 * upper * reach))
          .clamp(-1.0, 1.0)
          .toDouble();
  final upperAngle = base + bend * math.acos(cosShoulder);
  final elbow = Offset(math.cos(upperAngle), math.sin(upperAngle)) * upper;
  final foreAngle = math.atan2(target.dy - elbow.dy, target.dx - elbow.dx);
  return (upperAngle * 180 / math.pi, foreAngle * 180 / math.pi);
}

/// Which joint is pinned to the scene.
enum Pin { hip, ankle, toe, wrist, lowestFoot }

class Anchor {
  const Anchor(this.pin, this.point);

  final Pin pin;
  final Offset point;

  Offset shiftFor(Skeleton near, [Skeleton? far]) {
    return switch (pin) {
      Pin.hip => point - near.hip,
      Pin.ankle => point - near.ankle,
      Pin.toe => point - near.toe,
      Pin.wrist => point - near.wrist,
      Pin.lowestFoot => Offset(
        point.dx - near.hip.dx,
        point.dy - math.max(near.ankle.dy, far?.ankle.dy ?? near.ankle.dy),
      ),
    };
  }
}
