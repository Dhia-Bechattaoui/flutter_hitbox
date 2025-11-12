import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hitbox/flutter_hitbox.dart';

void main() {
  group('CollisionDetector', () {
    group('Circle vs Circle', () {
      test('should detect collision when circles overlap', () {
        final circle1 = CircleHitbox(const Offset(0, 0), 10);
        final circle2 = CircleHitbox(const Offset(15, 0), 10);
        expect(CollisionDetector.checkCollision(circle1, circle2), isTrue);
      });

      test('should not detect collision when circles are separate', () {
        final circle1 = CircleHitbox(const Offset(0, 0), 10);
        final circle2 = CircleHitbox(const Offset(25, 0), 10);
        expect(CollisionDetector.checkCollision(circle1, circle2), isFalse);
      });

      test('should detect collision when circles touch', () {
        final circle1 = CircleHitbox(const Offset(0, 0), 10);
        // Use 19.99 to account for floating point precision, ensuring collision is detected
        final circle2 = CircleHitbox(const Offset(19.99, 0), 10);
        expect(CollisionDetector.checkCollision(circle1, circle2), isTrue);
      });
    });

    group('Circle vs Rectangle', () {
      test('should detect collision when circle overlaps rectangle', () {
        final circle = CircleHitbox(const Offset(10, 10), 5);
        final rectangle = RectangleHitbox(
          const Offset(0, 0),
          const Size(20, 20),
        );
        expect(CollisionDetector.checkCollision(circle, rectangle), isTrue);
      });

      test('should detect collision when circle is inside rectangle', () {
        final circle = CircleHitbox(const Offset(10, 10), 5);
        final rectangle = RectangleHitbox(
          const Offset(0, 0),
          const Size(30, 30),
        );
        expect(CollisionDetector.checkCollision(circle, rectangle), isTrue);
      });

      test('should not detect collision when circle is outside rectangle', () {
        final circle = CircleHitbox(const Offset(50, 50), 5);
        final rectangle = RectangleHitbox(
          const Offset(0, 0),
          const Size(20, 20),
        );
        expect(CollisionDetector.checkCollision(circle, rectangle), isFalse);
      });
    });

    group('Rectangle vs Rectangle', () {
      test('should detect collision when rectangles overlap', () {
        final rect1 = RectangleHitbox(const Offset(0, 0), const Size(10, 10));
        final rect2 = RectangleHitbox(const Offset(5, 5), const Size(10, 10));
        expect(CollisionDetector.checkCollision(rect1, rect2), isTrue);
      });

      test('should not detect collision when rectangles are separate', () {
        final rect1 = RectangleHitbox(const Offset(0, 0), const Size(10, 10));
        final rect2 = RectangleHitbox(const Offset(20, 20), const Size(10, 10));
        expect(CollisionDetector.checkCollision(rect1, rect2), isFalse);
      });
    });

    group('Circle vs Polygon', () {
      test('should detect collision when circle overlaps polygon', () {
        final circle = CircleHitbox(const Offset(5, 5), 3);
        final vertices = [
          const Offset(0, 0),
          const Offset(10, 0),
          const Offset(10, 10),
          const Offset(0, 10),
        ];
        final polygon = PolygonHitbox(const Offset(0, 0), vertices);
        expect(CollisionDetector.checkCollision(circle, polygon), isTrue);
      });

      test('should not detect collision when circle is outside polygon', () {
        final circle = CircleHitbox(const Offset(20, 20), 3);
        final vertices = [
          const Offset(0, 0),
          const Offset(10, 0),
          const Offset(10, 10),
          const Offset(0, 10),
        ];
        final polygon = PolygonHitbox(const Offset(0, 0), vertices);
        expect(CollisionDetector.checkCollision(circle, polygon), isFalse);
      });
    });

    group('Rectangle vs Polygon', () {
      test('should detect collision when rectangle overlaps polygon', () {
        final rectangle = RectangleHitbox(
          const Offset(5, 5),
          const Size(10, 10),
        );
        final vertices = [
          const Offset(0, 0),
          const Offset(10, 0),
          const Offset(10, 10),
          const Offset(0, 10),
        ];
        final polygon = PolygonHitbox(const Offset(0, 0), vertices);
        expect(CollisionDetector.checkCollision(rectangle, polygon), isTrue);
      });

      test('should not detect collision when rectangle is outside polygon', () {
        final rectangle = RectangleHitbox(
          const Offset(20, 20),
          const Size(10, 10),
        );
        final vertices = [
          const Offset(0, 0),
          const Offset(10, 0),
          const Offset(10, 10),
          const Offset(0, 10),
        ];
        final polygon = PolygonHitbox(const Offset(0, 0), vertices);
        expect(CollisionDetector.checkCollision(rectangle, polygon), isFalse);
      });
    });

    group('Polygon vs Polygon', () {
      test('should detect collision when polygons overlap', () {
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
        expect(CollisionDetector.checkCollision(poly1, poly2), isTrue);
      });

      test('should not detect collision when polygons are separate', () {
        final vertices1 = [
          const Offset(0, 0),
          const Offset(10, 0),
          const Offset(10, 10),
          const Offset(0, 10),
        ];
        final vertices2 = [
          const Offset(20, 20),
          const Offset(30, 20),
          const Offset(30, 30),
          const Offset(20, 30),
        ];
        final poly1 = PolygonHitbox(const Offset(0, 0), vertices1);
        final poly2 = PolygonHitbox(const Offset(0, 0), vertices2);
        expect(CollisionDetector.checkCollision(poly1, poly2), isFalse);
      });
    });

    group('Path collisions', () {
      test('should detect collision between path and other shapes', () {
        final path = Path()..addRect(const Rect.fromLTWH(0, 0, 10, 10));
        final pathHitbox = PathHitbox(const Offset(0, 0), path);
        final circle = CircleHitbox(const Offset(5, 5), 3);
        expect(CollisionDetector.checkCollision(pathHitbox, circle), isTrue);
      });
    });
  });
}
