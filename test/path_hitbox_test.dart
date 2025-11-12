import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hitbox/flutter_hitbox.dart';

void main() {
  group('PathHitbox', () {
    test('should create path hitbox', () {
      final path = Path()..addRect(const Rect.fromLTWH(0, 0, 10, 10));
      final hitbox = PathHitbox(const Offset(0, 0), path);
      expect(hitbox.path, isNotNull);
      expect(hitbox.position, const Offset(0, 0));
    });

    test('should contain point inside path', () {
      final path = Path()..addRect(const Rect.fromLTWH(0, 0, 10, 10));
      final hitbox = PathHitbox(const Offset(0, 0), path);
      expect(hitbox.containsPoint(const Offset(5, 5)), isTrue);
    });

    test('should not contain point outside path', () {
      final path = Path()..addRect(const Rect.fromLTWH(0, 0, 10, 10));
      final hitbox = PathHitbox(const Offset(0, 0), path);
      expect(hitbox.containsPoint(const Offset(15, 15)), isFalse);
    });

    test('should calculate correct bounding box', () {
      final path = Path()..addRect(const Rect.fromLTWH(0, 0, 10, 10));
      final hitbox = PathHitbox(const Offset(5, 5), path);
      final bounds = hitbox.boundingBox;
      expect(bounds.left, 5);
      expect(bounds.top, 5);
      expect(bounds.right, 15);
      expect(bounds.bottom, 15);
    });

    test('should calculate correct center', () {
      final path = Path()..addRect(const Rect.fromLTWH(0, 0, 10, 10));
      final hitbox = PathHitbox(const Offset(5, 5), path);
      expect(hitbox.center, const Offset(10, 10));
    });

    test('should create copy with updated position', () {
      final path = Path()..addRect(const Rect.fromLTWH(0, 0, 10, 10));
      final original = PathHitbox(const Offset(0, 0), path);
      final copy = original.copyWith(position: const Offset(20, 20));
      expect(copy.position, const Offset(20, 20));
    });
  });
}
