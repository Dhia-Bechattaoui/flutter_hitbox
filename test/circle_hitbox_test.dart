import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hitbox/flutter_hitbox.dart';

void main() {
  group('CircleHitbox', () {
    test('should create circle hitbox with position and radius', () {
      final hitbox = CircleHitbox(const Offset(10, 20), 5);
      expect(hitbox.position, const Offset(10, 20));
      expect(hitbox.radius, 5);
    });

    test('should contain point inside circle', () {
      final hitbox = CircleHitbox(const Offset(0, 0), 10);
      expect(hitbox.containsPoint(const Offset(0, 0)), isTrue);
      expect(hitbox.containsPoint(const Offset(5, 0)), isTrue);
      expect(hitbox.containsPoint(const Offset(0, 5)), isTrue);
      expect(hitbox.containsPoint(const Offset(10, 0)), isTrue);
    });

    test('should not contain point outside circle', () {
      final hitbox = CircleHitbox(const Offset(0, 0), 10);
      expect(hitbox.containsPoint(const Offset(11, 0)), isFalse);
      expect(hitbox.containsPoint(const Offset(0, 11)), isFalse);
      expect(hitbox.containsPoint(const Offset(10, 10)), isFalse);
    });

    test('should calculate correct bounding box', () {
      final hitbox = CircleHitbox(const Offset(10, 20), 5);
      final bounds = hitbox.boundingBox;
      expect(bounds.left, 5);
      expect(bounds.top, 15);
      expect(bounds.right, 15);
      expect(bounds.bottom, 25);
    });

    test('should calculate correct area', () {
      final hitbox = CircleHitbox(const Offset(0, 0), 10);
      expect(hitbox.area, closeTo(math.pi * 100, 0.01));
    });

    test('should return correct center', () {
      final hitbox = CircleHitbox(const Offset(10, 20), 5);
      expect(hitbox.center, const Offset(10, 20));
    });

    test('should create copy with updated position', () {
      final original = CircleHitbox(const Offset(10, 20), 5);
      final copy = original.copyWith(position: const Offset(30, 40));
      expect(copy.position, const Offset(30, 40));
      expect(copy.radius, 5);
    });

    test('should create copy with updated radius', () {
      final original = CircleHitbox(const Offset(10, 20), 5);
      final copy = original.copyWith(radius: 10);
      expect(copy.position, const Offset(10, 20));
      expect(copy.radius, 10);
    });

    test('should detect collision with another circle', () {
      final circle1 = CircleHitbox(const Offset(0, 0), 10);
      final circle2 = CircleHitbox(const Offset(15, 0), 10);
      expect(circle1.intersects(circle2), isTrue);

      final circle3 = CircleHitbox(const Offset(25, 0), 10);
      expect(circle1.intersects(circle3), isFalse);
    });
  });
}
