import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../shapes/circle_hitbox.dart';
import '../shapes/rectangle_hitbox.dart';
import '../shapes/polygon_hitbox.dart';
import '../shapes/path_hitbox.dart';

/// A utility class for parsing various shape representations into hitboxes.
class ShapeParser {
  /// Private constructor to prevent instantiation.
  ShapeParser._();

  /// Creates a hitbox from a circle definition.
  ///
  /// [center] is the center point of the circle.
  /// [radius] is the radius of the circle.
  static CircleHitbox fromCircle(Offset center, double radius) {
    return CircleHitbox(center, radius);
  }

  /// Creates a hitbox from a rectangle definition.
  ///
  /// [position] is the top-left corner.
  /// [width] and [height] define the size.
  static RectangleHitbox fromRectangle(
    Offset position,
    double width,
    double height,
  ) {
    return RectangleHitbox(position, Size(width, height));
  }

  /// Creates a hitbox from a square definition.
  ///
  /// [position] is the top-left corner.
  /// [size] is the side length.
  static RectangleHitbox fromSquare(Offset position, double size) {
    return RectangleHitbox(position, Size(size, size));
  }

  /// Creates a hitbox from a [Rect].
  static RectangleHitbox fromRect(Rect rect) {
    return RectangleHitbox.fromRect(rect);
  }

  /// Creates a hitbox from a polygon definition.
  ///
  /// [position] is the origin/offset for the polygon.
  /// [vertices] is a list of vertices relative to the origin.
  static PolygonHitbox fromPolygon(Offset position, List<Offset> vertices) {
    return PolygonHitbox(position, vertices);
  }

  /// Creates a polygon hitbox from a list of points (assumes position at origin).
  static PolygonHitbox fromPoints(List<Offset> points) {
    if (points.isEmpty) {
      throw ArgumentError('Points list cannot be empty');
    }
    return PolygonHitbox(Offset.zero, points);
  }

  /// Creates a hitbox from a Flutter [Path].
  ///
  /// [position] is the origin/offset for the path.
  /// [path] is the Flutter Path object.
  /// [sampleDensity] controls how many points to sample from the path.
  static PathHitbox fromPath(
    Offset position,
    Path path, {
    int sampleDensity = 100,
  }) {
    return PathHitbox(position, path, sampleDensity: sampleDensity);
  }

  /// Creates a hitbox from a path string (SVG-like path data).
  ///
  /// This is a convenience method that parses common path commands.
  /// Note: This is a simplified parser and may not support all SVG path commands.
  static PathHitbox fromPathString(
    Offset position,
    String pathString, {
    int sampleDensity = 100,
  }) {
    final path = _parsePathString(pathString);
    return PathHitbox(position, path, sampleDensity: sampleDensity);
  }

  /// Creates an arrow-shaped hitbox.
  ///
  /// [position] is the base of the arrow.
  /// [length] is the length of the arrow.
  /// [width] is the width of the arrow shaft.
  /// [headLength] is the length of the arrowhead.
  /// [headWidth] is the width of the arrowhead.
  /// [direction] is the angle in radians (0 = right, π/2 = down).
  static PolygonHitbox fromArrow({
    required Offset position,
    required double length,
    double width = 10,
    double headLength = 20,
    double headWidth = 30,
    double direction = 0,
  }) {
    final cosDir = math.cos(direction);
    final sinDir = math.sin(direction);

    // Arrow shaft
    final shaftEnd = Offset(
      position.dx + (length - headLength) * cosDir,
      position.dy + (length - headLength) * sinDir,
    );

    // Perpendicular vector for width
    final perpX = -sinDir * width / 2;
    final perpY = cosDir * width / 2;

    // Arrow vertices
    final vertices = [
      Offset(position.dx + perpX, position.dy + perpY), // Top of base
      Offset(position.dx - perpX, position.dy - perpY), // Bottom of base
      Offset(shaftEnd.dx - perpX, shaftEnd.dy - perpY), // Bottom of shaft
      Offset(
        position.dx + length * cosDir,
        position.dy + length * sinDir,
      ), // Arrow tip
      Offset(shaftEnd.dx + perpX, shaftEnd.dy + perpY), // Top of shaft
    ];

    return PolygonHitbox(Offset.zero, vertices);
  }

  /// Parses a simple path string into a Flutter Path.
  ///
  /// Supports basic commands: M (move), L (line), C (cubic bezier), Q (quadratic bezier), Z (close).
  static Path _parsePathString(String pathString) {
    final path = Path();
    final commands = pathString.trim().split(RegExp(r'[,\s]+'));
    double? currentX, currentY;
    double? startX, startY;

    for (int i = 0; i < commands.length; i++) {
      final cmd = commands[i];
      if (cmd.isEmpty) continue;

      final command = cmd[0];
      final values = cmd
          .substring(1)
          .split(',')
          .where((v) => v.isNotEmpty)
          .map(double.parse)
          .toList();

      switch (command.toUpperCase()) {
        case 'M': // Move to
          if (values.length >= 2) {
            currentX = values[0];
            currentY = values[1];
            startX = currentX;
            startY = currentY;
            path.moveTo(currentX, currentY);
          }
          break;
        case 'L': // Line to
          if (values.length >= 2 && currentX != null && currentY != null) {
            currentX = values[0];
            currentY = values[1];
            path.lineTo(currentX, currentY);
          }
          break;
        case 'C': // Cubic bezier
          if (values.length >= 6 && currentX != null && currentY != null) {
            path.cubicTo(
              values[0],
              values[1],
              values[2],
              values[3],
              values[4],
              values[5],
            );
            currentX = values[4];
            currentY = values[5];
          }
          break;
        case 'Q': // Quadratic bezier
          if (values.length >= 4 && currentX != null && currentY != null) {
            path.quadraticBezierTo(values[0], values[1], values[2], values[3]);
            currentX = values[2];
            currentY = values[3];
          }
          break;
        case 'Z': // Close path
          if (startX != null && startY != null) {
            path.close();
            currentX = startX;
            currentY = startY;
          }
          break;
      }
    }

    return path;
  }
}
