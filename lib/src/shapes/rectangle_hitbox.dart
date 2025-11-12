import 'package:flutter/material.dart';
import '../hitbox.dart';
import '../collision/collision_detector.dart';

/// A hitbox representing a rectangle.
///
/// The rectangle is defined by its [position] (top-left corner) and [size].
class RectangleHitbox extends Hitbox {
  /// The size of the rectangle.
  final Size size;

  /// Creates a rectangular hitbox.
  ///
  /// [position] is the top-left corner of the rectangle.
  /// [size] must have positive width and height.
  const RectangleHitbox(super.position, this.size);

  /// Creates a rectangular hitbox from a [Rect].
  factory RectangleHitbox.fromRect(Rect rect) {
    return RectangleHitbox(rect.topLeft, rect.size);
  }

  /// Gets the rectangle as a [Rect].
  Rect get rect =>
      Rect.fromLTWH(position.dx, position.dy, size.width, size.height);

  @override
  bool containsPoint(Offset point) {
    return rect.contains(point);
  }

  @override
  Rect get boundingBox => rect;

  @override
  Offset get center =>
      Offset(position.dx + size.width / 2, position.dy + size.height / 2);

  @override
  double get area => size.width * size.height;

  @override
  bool intersects(Hitbox other) {
    return CollisionDetector.checkCollision(this, other);
  }

  @override
  RectangleHitbox copyWith({Offset? position, Size? size}) {
    return RectangleHitbox(position ?? this.position, size ?? this.size);
  }

  @override
  String toString() => 'RectangleHitbox(position: $position, size: $size)';
}
