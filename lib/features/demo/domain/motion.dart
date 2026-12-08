import 'package:flutter/material.dart';

import 'body_model.dart';

typedef SceneLayer = void Function(Canvas canvas, Skeleton body, double t);

class Motion {
  Motion({
    required this.name,
    required this.cue,
    required this.poseAt,
    required this.anchor,
    this.forwardLabel = '',
    this.reverseLabel = '',
    this.duration = const Duration(milliseconds: 2400),
    this.cyclic = false,
    this.isHold = false,
    this.backdrop,
    this.foreground,
  });

  /// Smooth movement between two poses (most lifts).
  factory Motion.between({
    required String name,
    required String cue,
    required String forwardLabel,
    required String reverseLabel,
    required Pose start,
    required Pose end,
    required Anchor anchor,
    Duration duration = const Duration(milliseconds: 2400),
    SceneLayer? backdrop,
    SceneLayer? foreground,
  }) {
    return Motion(
      name: name,
      cue: cue,
      forwardLabel: forwardLabel,
      reverseLabel: reverseLabel,
      poseAt: (t) => Pose.lerp(start, end, t),
      anchor: anchor,
      duration: duration,
      backdrop: backdrop,
      foreground: foreground,
    );
  }

  final String name;
  final String cue;
  final String forwardLabel;
  final String reverseLabel;
  final Pose Function(double t) poseAt;
  final Anchor anchor;
  final Duration duration;

  /// Loops forever with the far limbs half a cycle behind (running).
  final bool cyclic;

  /// Static hold (plank), no playback controls.
  final bool isHold;

  final SceneLayer? backdrop;
  final SceneLayer? foreground;
}
