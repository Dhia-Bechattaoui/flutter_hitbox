import 'package:flutter/material.dart';

/// Base abstract class for all hitbox types.
///
/// A hitbox represents a collision boundary for a shape.
/// It provides methods to check if a point is inside the hitbox
/// and to get the bounding box of the hitbox.
abstract class Hitbox {
  /// The position of the hitbox in the coordinate system.
  final Offset position;

  /// Creates a hitbox at the given [position].
  const Hitbox(this.position);

  /// Checks if a point is inside this hitbox.
  ///
  /// Returns `true` if the point is inside or on the boundary of the hitbox.
  bool containsPoint(Offset point);

  /// Gets the axis-aligned bounding box (AABB) of this hitbox.
  ///
  /// Returns a [Rect] that completely contains this hitbox.
  Rect get boundingBox;

  /// Gets the center point of the hitbox.
  Offset get center => position;

  /// Checks if this hitbox intersects with another hitbox.
  ///
  /// This is a convenience method that uses [CollisionDetector].
  bool intersects(Hitbox other);

  /// Gets the area of the hitbox.
  ///
  /// Returns the area in square pixels.
  double get area;

  /// Creates a copy of this hitbox with an updated position.
  Hitbox copyWith({Offset? position});
}
