import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../hitbox.dart';
import '../collision/collision_detector.dart';

/// A hitbox representing a circle.
///
/// The circle is defined by its center [position] and [radius].
class CircleHitbox extends Hitbox {
  /// The radius of the circle.
  final double radius;

  /// Creates a circular hitbox.
  ///
  /// [position] is the center of the circle.
  /// [radius] must be positive.
  const CircleHitbox(super.position, this.radius);

  @override
  bool containsPoint(Offset point) {
    final dx = point.dx - position.dx;
    final dy = point.dy - position.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    return distance <= radius;
  }

  @override
  Rect get boundingBox {
    return Rect.fromCircle(center: position, radius: radius);
  }

  @override
  double get area => math.pi * radius * radius;

  @override
  bool intersects(Hitbox other) {
    return CollisionDetector.checkCollision(this, other);
  }

  @override
  CircleHitbox copyWith({Offset? position, double? radius}) {
    return CircleHitbox(position ?? this.position, radius ?? this.radius);
  }

  @override
  String toString() => 'CircleHitbox(center: $position, radius: $radius)';
}
