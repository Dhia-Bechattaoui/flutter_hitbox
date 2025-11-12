import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../hitbox.dart';
import '../collision/collision_detector.dart';

/// A hitbox representing a polygon.
///
/// The polygon is defined by a list of vertices relative to [position].
class PolygonHitbox extends Hitbox {
  /// The vertices of the polygon relative to the origin.
  ///
  /// These are stored as offsets from (0, 0), and the actual position
  /// is determined by adding [position] to each vertex.
  final List<Offset> vertices;

  /// Creates a polygon hitbox.
  ///
  /// [position] is the origin/offset for the polygon.
  /// [vertices] must contain at least 3 points.
  PolygonHitbox(super.position, List<Offset> vertices)
    : vertices = List<Offset>.unmodifiable(vertices) {
    if (vertices.length < 3) {
      throw ArgumentError('Polygon must have at least 3 vertices');
    }
  }

  /// Gets the vertices in world coordinates.
  List<Offset> get worldVertices {
    return vertices
        .map((v) => Offset(v.dx + position.dx, v.dy + position.dy))
        .toList();
  }

  @override
  bool containsPoint(Offset point) {
    // Ray casting algorithm for point-in-polygon test
    final worldVerts = worldVertices;
    final x = point.dx;
    final y = point.dy;
    bool inside = false;

    for (int i = 0, j = worldVerts.length - 1; i < worldVerts.length; j = i++) {
      final xi = worldVerts[i].dx;
      final yi = worldVerts[i].dy;
      final xj = worldVerts[j].dx;
      final yj = worldVerts[j].dy;

      final intersect =
          ((yi > y) != (yj > y)) && (x < (xj - xi) * (y - yi) / (yj - yi) + xi);
      if (intersect) {
        inside = !inside;
      }
    }

    return inside;
  }

  @override
  Rect get boundingBox {
    if (vertices.isEmpty) {
      return Rect.fromLTWH(position.dx, position.dy, 0, 0);
    }

    final worldVerts = worldVertices;
    double minX = worldVerts[0].dx;
    double maxX = worldVerts[0].dx;
    double minY = worldVerts[0].dy;
    double maxY = worldVerts[0].dy;

    for (final vertex in worldVerts) {
      minX = math.min(minX, vertex.dx);
      maxX = math.max(maxX, vertex.dx);
      minY = math.min(minY, vertex.dy);
      maxY = math.max(maxY, vertex.dy);
    }

    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  @override
  Offset get center {
    if (vertices.isEmpty) {
      return position;
    }

    final worldVerts = worldVertices;
    double sumX = 0;
    double sumY = 0;

    for (final vertex in worldVerts) {
      sumX += vertex.dx;
      sumY += vertex.dy;
    }

    return Offset(sumX / worldVerts.length, sumY / worldVerts.length);
  }

  @override
  double get area {
    if (vertices.length < 3) {
      return 0;
    }

    final worldVerts = worldVertices;
    double area = 0;

    for (int i = 0; i < worldVerts.length; i++) {
      final j = (i + 1) % worldVerts.length;
      area += worldVerts[i].dx * worldVerts[j].dy;
      area -= worldVerts[j].dx * worldVerts[i].dy;
    }

    return (area / 2).abs();
  }

  @override
  bool intersects(Hitbox other) {
    return CollisionDetector.checkCollision(this, other);
  }

  @override
  PolygonHitbox copyWith({Offset? position, List<Offset>? vertices}) {
    return PolygonHitbox(position ?? this.position, vertices ?? this.vertices);
  }

  @override
  String toString() =>
      'PolygonHitbox(position: $position, vertices: ${vertices.length})';
}
