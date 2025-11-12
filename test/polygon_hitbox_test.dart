import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hitbox/flutter_hitbox.dart';

void main() {
  group('PolygonHitbox', () {
    test('should create polygon hitbox with vertices', () {
      final vertices = [
        const Offset(0, 0),
        const Offset(10, 0),
        const Offset(10, 10),
        const Offset(0, 10),
      ];
      final hitbox = PolygonHitbox(const Offset(0, 0), vertices);
      expect(hitbox.vertices.length, 4);
    });

    test('should throw error for less than 3 vertices', () {
      expect(
        () => PolygonHitbox(const Offset(0, 0), [
          const Offset(0, 0),
          const Offset(10, 0),
        ]),
        throwsArgumentError,
      );
    });

    test('should contain point inside polygon', () {
      final vertices = [
        const Offset(0, 0),
        const Offset(10, 0),
        const Offset(10, 10),
        const Offset(0, 10),
      ];
      final hitbox = PolygonHitbox(const Offset(0, 0), vertices);
      expect(hitbox.containsPoint(const Offset(5, 5)), isTrue);
      expect(hitbox.containsPoint(const Offset(1, 1)), isTrue);
    });

    test('should not contain point outside polygon', () {
      final vertices = [
        const Offset(0, 0),
        const Offset(10, 0),
        const Offset(10, 10),
        const Offset(0, 10),
      ];
      final hitbox = PolygonHitbox(const Offset(0, 0), vertices);
      expect(hitbox.containsPoint(const Offset(15, 15)), isFalse);
      expect(hitbox.containsPoint(const Offset(-5, -5)), isFalse);
    });

    test('should calculate correct bounding box', () {
      final vertices = [
        const Offset(0, 0),
        const Offset(10, 0),
        const Offset(10, 10),
        const Offset(0, 10),
      ];
      final hitbox = PolygonHitbox(const Offset(5, 5), vertices);
      final bounds = hitbox.boundingBox;
      expect(bounds.left, 5);
      expect(bounds.top, 5);
      expect(bounds.right, 15);
      expect(bounds.bottom, 15);
    });

    test('should calculate correct center', () {
      final vertices = [
        const Offset(0, 0),
        const Offset(10, 0),
        const Offset(10, 10),
        const Offset(0, 10),
      ];
      final hitbox = PolygonHitbox(const Offset(0, 0), vertices);
      expect(hitbox.center, const Offset(5, 5));
    });

    test('should calculate correct area for square', () {
      final vertices = [
        const Offset(0, 0),
        const Offset(10, 0),
        const Offset(10, 10),
        const Offset(0, 10),
      ];
      final hitbox = PolygonHitbox(const Offset(0, 0), vertices);
      expect(hitbox.area, closeTo(100, 0.01));
    });

    test('should create copy with updated position', () {
      final vertices = [
        const Offset(0, 0),
        const Offset(10, 0),
        const Offset(10, 10),
        const Offset(0, 10),
      ];
      final original = PolygonHitbox(const Offset(0, 0), vertices);
      final copy = original.copyWith(position: const Offset(20, 20));
      expect(copy.position, const Offset(20, 20));
      expect(copy.vertices.length, 4);
    });

    test('should detect collision with another polygon', () {
      final vertices1 = [
        const Offset(0, 0),
        const Offset(10, 0),
        const Offset(10, 10),
        const Offset(0, 10),
      ];
      final vertices2 = [
        const Offset(5, 5),
        const Offset(15, 5),
        const Offset(15, 15),
        const Offset(5, 15),
      ];
      final poly1 = PolygonHitbox(const Offset(0, 0), vertices1);
      final poly2 = PolygonHitbox(const Offset(0, 0), vertices2);
      expect(poly1.intersects(poly2), isTrue);
    });
  });
}
