import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hitbox/flutter_hitbox.dart';

void main() {
  group('RectangleHitbox', () {
    test('should create rectangle hitbox with position and size', () {
      final hitbox = RectangleHitbox(const Offset(10, 20), const Size(30, 40));
      expect(hitbox.position, const Offset(10, 20));
      expect(hitbox.size, const Size(30, 40));
    });

    test('should create rectangle hitbox from rect', () {
      final rect = const Rect.fromLTWH(10, 20, 30, 40);
      final hitbox = RectangleHitbox.fromRect(rect);
      expect(hitbox.position, const Offset(10, 20));
      expect(hitbox.size, const Size(30, 40));
    });

    test('should contain point inside rectangle', () {
      final hitbox = RectangleHitbox(const Offset(0, 0), const Size(10, 10));
      expect(hitbox.containsPoint(const Offset(5, 5)), isTrue);
      expect(hitbox.containsPoint(const Offset(0, 0)), isTrue);
      // Rect.contains is exclusive on right and bottom edges
      expect(hitbox.containsPoint(const Offset(9.9, 9.9)), isTrue);
    });

    test('should not contain point outside rectangle', () {
      final hitbox = RectangleHitbox(const Offset(0, 0), const Size(10, 10));
      expect(hitbox.containsPoint(const Offset(11, 5)), isFalse);
      expect(hitbox.containsPoint(const Offset(5, 11)), isFalse);
      expect(hitbox.containsPoint(const Offset(-1, 5)), isFalse);
    });

    test('should calculate correct bounding box', () {
      final hitbox = RectangleHitbox(const Offset(10, 20), const Size(30, 40));
      final bounds = hitbox.boundingBox;
      expect(bounds.left, 10);
      expect(bounds.top, 20);
      expect(bounds.right, 40);
      expect(bounds.bottom, 60);
    });

    test('should calculate correct center', () {
      final hitbox = RectangleHitbox(const Offset(0, 0), const Size(10, 10));
      expect(hitbox.center, const Offset(5, 5));
    });

    test('should calculate correct area', () {
      final hitbox = RectangleHitbox(const Offset(0, 0), const Size(10, 20));
      expect(hitbox.area, 200);
    });

    test('should create copy with updated position', () {
      final original = RectangleHitbox(
        const Offset(10, 20),
        const Size(30, 40),
      );
      final copy = original.copyWith(position: const Offset(50, 60));
      expect(copy.position, const Offset(50, 60));
      expect(copy.size, const Size(30, 40));
    });

    test('should create copy with updated size', () {
      final original = RectangleHitbox(
        const Offset(10, 20),
        const Size(30, 40),
      );
      final copy = original.copyWith(size: const Size(50, 60));
      expect(copy.position, const Offset(10, 20));
      expect(copy.size, const Size(50, 60));
    });

    test('should detect collision with another rectangle', () {
      final rect1 = RectangleHitbox(const Offset(0, 0), const Size(10, 10));
      final rect2 = RectangleHitbox(const Offset(5, 5), const Size(10, 10));
      expect(rect1.intersects(rect2), isTrue);

      final rect3 = RectangleHitbox(const Offset(20, 20), const Size(10, 10));
      expect(rect1.intersects(rect3), isFalse);
    });
  });
}
