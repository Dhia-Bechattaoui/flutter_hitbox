import 'package:flutter/material.dart';
import '../hitbox.dart';
import '../collision/collision_detector.dart';

/// A hitbox representing a custom path (e.g., from Path API).
///
/// This hitbox can handle complex shapes like arrows, curves, etc.
/// It converts the path to a polygon for collision detection.
class PathHitbox extends Hitbox {
  /// The path that defines the shape.
  final Path path;

  /// The sampling density for converting path to polygon.
  ///
  /// Higher values provide more accurate collision detection but use more memory.
  final int sampleDensity;

  /// Cached polygon representation of the path.
  List<Offset>? _cachedPolygon;

  /// Creates a path hitbox.
  ///
  /// [position] is the origin/offset for the path.
  /// [path] is the Flutter Path object.
  /// [sampleDensity] controls how many points to sample from the path (default: 100).
  PathHitbox(super.position, this.path, {this.sampleDensity = 100});

  /// Gets the polygon representation of the path.
  List<Offset> get polygon {
    _cachedPolygon ??= _pathToPolygon();
    return _cachedPolygon!;
  }

  /// Converts the path to a list of polygon vertices.
  List<Offset> _pathToPolygon() {
    final metrics = path.computeMetrics();
    final points = <Offset>[];

    for (final metric in metrics) {
      final length = metric.length;
      final step = length / sampleDensity;

      for (int i = 0; i <= sampleDensity; i++) {
        final distance = i * step;
        if (distance > length) break;

        final tangent = metric.getTangentForOffset(distance);
        if (tangent != null) {
          points.add(tangent.position);
        }
      }
    }

    // Remove duplicate points
    final uniquePoints = <Offset>[];
    for (final point in points) {
      if (uniquePoints.isEmpty ||
          (uniquePoints.last.dx - point.dx).abs() > 0.1 ||
          (uniquePoints.last.dy - point.dy).abs() > 0.1) {
        uniquePoints.add(point);
      }
    }

    return uniquePoints;
  }

  @override
  bool containsPoint(Offset point) {
    // Convert point to path-relative coordinates
    final relativePoint = Offset(
      point.dx - position.dx,
      point.dy - position.dy,
    );
    return path.contains(relativePoint);
  }

  @override
  Rect get boundingBox {
    final bounds = path.getBounds();
    return Rect.fromLTWH(
      bounds.left + position.dx,
      bounds.top + position.dy,
      bounds.width,
      bounds.height,
    );
  }

  @override
  Offset get center {
    final bounds = boundingBox;
    return Offset(
      bounds.left + bounds.width / 2,
      bounds.top + bounds.height / 2,
    );
  }

  @override
  double get area {
    // Approximate area using polygon method
    final poly = polygon;
    if (poly.length < 3) {
      return 0;
    }

    double area = 0;
    for (int i = 0; i < poly.length; i++) {
      final j = (i + 1) % poly.length;
      area += poly[i].dx * poly[j].dy;
      area -= poly[j].dx * poly[i].dy;
    }

    return (area / 2).abs();
  }

  @override
  bool intersects(Hitbox other) {
    return CollisionDetector.checkCollision(this, other);
  }

  @override
  PathHitbox copyWith({Offset? position, Path? path, int? sampleDensity}) {
    final newHitbox = PathHitbox(
      position ?? this.position,
      path ?? this.path,
      sampleDensity: sampleDensity ?? this.sampleDensity,
    );
    // Copy cached polygon if path hasn't changed
    if (path == null && _cachedPolygon != null) {
      newHitbox._cachedPolygon = List<Offset>.from(_cachedPolygon!);
    }
    return newHitbox;
  }

  @override
  String toString() => 'PathHitbox(position: $position, path: $path)';
}
