import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../hitbox.dart';
import '../shapes/circle_hitbox.dart';
import '../shapes/rectangle_hitbox.dart';
import '../shapes/polygon_hitbox.dart';
import '../shapes/path_hitbox.dart';

/// A utility class for detecting collisions between different types of hitboxes.
class CollisionDetector {
  /// Private constructor to prevent instantiation.
  CollisionDetector._();

  /// Checks if two hitboxes are colliding.
  ///
  /// Returns `true` if the hitboxes intersect or overlap.
  static bool checkCollision(Hitbox a, Hitbox b) {
    // Fast AABB check first
    if (!_aabbCollision(a.boundingBox, b.boundingBox)) {
      return false;
    }

    // Specific collision detection based on types
    if (a is CircleHitbox && b is CircleHitbox) {
      return _circleCircleCollision(a, b);
    } else if (a is CircleHitbox && b is RectangleHitbox) {
      return _circleRectangleCollision(a, b);
    } else if (a is RectangleHitbox && b is CircleHitbox) {
      return _circleRectangleCollision(b, a);
    } else if (a is RectangleHitbox && b is RectangleHitbox) {
      return _rectangleRectangleCollision(a, b);
    } else if (a is CircleHitbox && b is PolygonHitbox) {
      return _circlePolygonCollision(a, b);
    } else if (a is PolygonHitbox && b is CircleHitbox) {
      return _circlePolygonCollision(b, a);
    } else if (a is RectangleHitbox && b is PolygonHitbox) {
      return _rectanglePolygonCollision(a, b);
    } else if (a is PolygonHitbox && b is RectangleHitbox) {
      return _rectanglePolygonCollision(b, a);
    } else if (a is PolygonHitbox && b is PolygonHitbox) {
      return _polygonPolygonCollision(a, b);
    } else if (a is PathHitbox || b is PathHitbox) {
      return _pathCollision(a, b);
    }

    // Fallback: use point sampling
    return _genericCollision(a, b);
  }

  /// Fast axis-aligned bounding box collision check.
  static bool _aabbCollision(Rect a, Rect b) {
    return a.left < b.right &&
        a.right > b.left &&
        a.top < b.bottom &&
        a.bottom > b.top;
  }

  /// Circle vs Circle collision detection.
  static bool _circleCircleCollision(CircleHitbox a, CircleHitbox b) {
    final dx = a.position.dx - b.position.dx;
    final dy = a.position.dy - b.position.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    return distance <= (a.radius + b.radius);
  }

  /// Circle vs Rectangle collision detection.
  static bool _circleRectangleCollision(
    CircleHitbox circle,
    RectangleHitbox rectangle,
  ) {
    final rect = rectangle.rect;
    final circleCenter = circle.position;

    // Find the closest point on the rectangle to the circle center
    final closestX = math.max(rect.left, math.min(circleCenter.dx, rect.right));
    final closestY = math.max(rect.top, math.min(circleCenter.dy, rect.bottom));

    // Calculate distance from circle center to closest point
    final dx = circleCenter.dx - closestX;
    final dy = circleCenter.dy - closestY;
    final distanceSquared = dx * dx + dy * dy;

    return distanceSquared < (circle.radius * circle.radius);
  }

  /// Rectangle vs Rectangle collision detection.
  static bool _rectangleRectangleCollision(
    RectangleHitbox a,
    RectangleHitbox b,
  ) {
    return _aabbCollision(a.rect, b.rect);
  }

  /// Circle vs Polygon collision detection.
  static bool _circlePolygonCollision(
    CircleHitbox circle,
    PolygonHitbox polygon,
  ) {
    final circleCenter = circle.position;
    final vertices = polygon.worldVertices;

    // Check if circle center is inside polygon
    if (polygon.containsPoint(circleCenter)) {
      return true;
    }

    // Check if any edge of polygon intersects with circle
    for (int i = 0; i < vertices.length; i++) {
      final j = (i + 1) % vertices.length;
      if (_lineCircleCollision(
        vertices[i],
        vertices[j],
        circleCenter,
        circle.radius,
      )) {
        return true;
      }
    }

    // Check if any vertex is inside circle
    for (final vertex in vertices) {
      final dx = vertex.dx - circleCenter.dx;
      final dy = vertex.dy - circleCenter.dy;
      if (dx * dx + dy * dy < circle.radius * circle.radius) {
        return true;
      }
    }

    return false;
  }

  /// Rectangle vs Polygon collision detection.
  static bool _rectanglePolygonCollision(
    RectangleHitbox rectangle,
    PolygonHitbox polygon,
  ) {
    final rect = rectangle.rect;
    final vertices = polygon.worldVertices;

    // Check if any polygon vertex is inside rectangle
    for (final vertex in vertices) {
      if (rect.contains(vertex)) {
        return true;
      }
    }

    // Check if any rectangle corner is inside polygon
    final corners = [
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ];
    for (final corner in corners) {
      if (polygon.containsPoint(corner)) {
        return true;
      }
    }

    // Check for edge intersections
    final rectEdges = [
      [rect.topLeft, rect.topRight],
      [rect.topRight, rect.bottomRight],
      [rect.bottomRight, rect.bottomLeft],
      [rect.bottomLeft, rect.topLeft],
    ];

    for (final rectEdge in rectEdges) {
      for (int i = 0; i < vertices.length; i++) {
        final j = (i + 1) % vertices.length;
        if (_lineLineCollision(
          rectEdge[0],
          rectEdge[1],
          vertices[i],
          vertices[j],
        )) {
          return true;
        }
      }
    }

    return false;
  }

  /// Polygon vs Polygon collision detection using SAT (Separating Axis Theorem).
  static bool _polygonPolygonCollision(PolygonHitbox a, PolygonHitbox b) {
    final verticesA = a.worldVertices;
    final verticesB = b.worldVertices;

    // Check all edges of polygon A
    for (int i = 0; i < verticesA.length; i++) {
      final j = (i + 1) % verticesA.length;
      final edge = Offset(
        verticesA[j].dx - verticesA[i].dx,
        verticesA[j].dy - verticesA[i].dy,
      );
      final normal = Offset(-edge.dy, edge.dx);

      if (!_overlapOnAxis(verticesA, verticesB, normal)) {
        return false;
      }
    }

    // Check all edges of polygon B
    for (int i = 0; i < verticesB.length; i++) {
      final j = (i + 1) % verticesB.length;
      final edge = Offset(
        verticesB[j].dx - verticesB[i].dx,
        verticesB[j].dy - verticesB[i].dy,
      );
      final normal = Offset(-edge.dy, edge.dx);

      if (!_overlapOnAxis(verticesA, verticesB, normal)) {
        return false;
      }
    }

    return true;
  }

  /// Checks if two polygons overlap on a given axis (SAT helper).
  static bool _overlapOnAxis(
    List<Offset> verticesA,
    List<Offset> verticesB,
    Offset axis,
  ) {
    double minA = double.infinity;
    double maxA = -double.infinity;
    double minB = double.infinity;
    double maxB = -double.infinity;

    // Project vertices of polygon A
    for (final vertex in verticesA) {
      final projection = vertex.dx * axis.dx + vertex.dy * axis.dy;
      minA = math.min(minA, projection);
      maxA = math.max(maxA, projection);
    }

    // Project vertices of polygon B
    for (final vertex in verticesB) {
      final projection = vertex.dx * axis.dx + vertex.dy * axis.dy;
      minB = math.min(minB, projection);
      maxB = math.max(maxB, projection);
    }

    return !(maxA < minB || maxB < minA);
  }

  /// Path collision detection (converts paths to polygons).
  static bool _pathCollision(Hitbox a, Hitbox b) {
    PolygonHitbox? polyA;
    PolygonHitbox? polyB;

    if (a is PathHitbox) {
      polyA = PolygonHitbox(a.position, a.polygon);
    } else if (a is PolygonHitbox) {
      polyA = a;
    }

    if (b is PathHitbox) {
      polyB = PolygonHitbox(b.position, b.polygon);
    } else if (b is PolygonHitbox) {
      polyB = b;
    }

    if (polyA != null && polyB != null) {
      return _polygonPolygonCollision(polyA, polyB);
    }

    // Fallback to generic collision
    return _genericCollision(a, b);
  }

  /// Generic collision detection using point sampling.
  static bool _genericCollision(Hitbox a, Hitbox b) {
    // Sample points from hitbox A and check if any are in hitbox B
    final boundsA = a.boundingBox;
    const sampleCount = 20;

    for (int i = 0; i < sampleCount; i++) {
      for (int j = 0; j < sampleCount; j++) {
        final x = boundsA.left + (boundsA.width * i / sampleCount);
        final y = boundsA.top + (boundsA.height * j / sampleCount);
        final point = Offset(x, y);

        if (a.containsPoint(point) && b.containsPoint(point)) {
          return true;
        }
      }
    }

    // Also check points from hitbox B
    final boundsB = b.boundingBox;
    for (int i = 0; i < sampleCount; i++) {
      for (int j = 0; j < sampleCount; j++) {
        final x = boundsB.left + (boundsB.width * i / sampleCount);
        final y = boundsB.top + (boundsB.height * j / sampleCount);
        final point = Offset(x, y);

        if (a.containsPoint(point) && b.containsPoint(point)) {
          return true;
        }
      }
    }

    return false;
  }

  /// Checks if a line segment intersects with a circle.
  static bool _lineCircleCollision(
    Offset lineStart,
    Offset lineEnd,
    Offset circleCenter,
    double radius,
  ) {
    final dx = lineEnd.dx - lineStart.dx;
    final dy = lineEnd.dy - lineStart.dy;
    final fx = lineStart.dx - circleCenter.dx;
    final fy = lineStart.dy - circleCenter.dy;

    final a = dx * dx + dy * dy;
    final b = 2 * (fx * dx + fy * dy);
    final c = fx * fx + fy * fy - radius * radius;

    final discriminant = b * b - 4 * a * c;
    if (discriminant < 0) {
      return false;
    }

    final t1 = (-b - math.sqrt(discriminant)) / (2 * a);
    final t2 = (-b + math.sqrt(discriminant)) / (2 * a);

    return (t1 >= 0 && t1 <= 1) || (t2 >= 0 && t2 <= 1) || (t1 < 0 && t2 > 1);
  }

  /// Checks if two line segments intersect.
  static bool _lineLineCollision(Offset a1, Offset a2, Offset b1, Offset b2) {
    final denom =
        (b2.dy - b1.dy) * (a2.dx - a1.dx) - (b2.dx - b1.dx) * (a2.dy - a1.dy);
    if (denom == 0) {
      return false; // Lines are parallel
    }

    final ua =
        ((b2.dx - b1.dx) * (a1.dy - b1.dy) -
            (b2.dy - b1.dy) * (a1.dx - b1.dx)) /
        denom;
    final ub =
        ((a2.dx - a1.dx) * (a1.dy - b1.dy) -
            (a2.dy - a1.dy) * (a1.dx - b1.dx)) /
        denom;

    return ua >= 0 && ua <= 1 && ub >= 0 && ub <= 1;
  }
}
