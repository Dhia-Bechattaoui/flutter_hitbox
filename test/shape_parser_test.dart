import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hitbox/flutter_hitbox.dart';

void main() {
  group('ShapeParser', () {
    group('fromCircle', () {
      test('should create circle hitbox', () {
        final hitbox = ShapeParser.fromCircle(const Offset(10, 20), 5);
        expect(hitbox, isA<CircleHitbox>());
        expect(hitbox.position, const Offset(10, 20));
        // ignore: unnecessary_cast
        expect((hitbox as CircleHitbox).radius, 5);
      });
    });

    group('fromRectangle', () {
      test('should create rectangle hitbox', () {
        final hitbox = ShapeParser.fromRectangle(const Offset(10, 20), 30, 40);
        expect(hitbox, isA<RectangleHitbox>());
        expect(hitbox.position, const Offset(10, 20));
        // ignore: unnecessary_cast
        expect((hitbox as RectangleHitbox).size, const Size(30, 40));
      });
    });

    group('fromSquare', () {
      test('should create square rectangle hitbox', () {
        final hitbox = ShapeParser.fromSquare(const Offset(10, 20), 30);
        expect(hitbox, isA<RectangleHitbox>());
        // ignore: unnecessary_cast
        expect((hitbox as RectangleHitbox).size, const Size(30, 30));
      });
    });

    group('fromRect', () {
      test('should create rectangle hitbox from rect', () {
        final rect = const Rect.fromLTWH(10, 20, 30, 40);
        final hitbox = ShapeParser.fromRect(rect);
        expect(hitbox, isA<RectangleHitbox>());
        expect(hitbox.position, const Offset(10, 20));
        // ignore: unnecessary_cast
        expect((hitbox as RectangleHitbox).size, const Size(30, 40));
      });
    });

    group('fromPolygon', () {
      test('should create polygon hitbox', () {
        final vertices = [
          const Offset(0, 0),
          const Offset(10, 0),
          const Offset(10, 10),
          const Offset(0, 10),
        ];
        final hitbox = ShapeParser.fromPolygon(const Offset(5, 5), vertices);
        expect(hitbox, isA<PolygonHitbox>());
        expect(hitbox.position, const Offset(5, 5));
        // ignore: unnecessary_cast
        expect((hitbox as PolygonHitbox).vertices.length, 4);
      });
    });

    group('fromPoints', () {
      test('should create polygon hitbox from points', () {
        final points = [
          const Offset(0, 0),
          const Offset(10, 0),
          const Offset(10, 10),
          const Offset(0, 10),
        ];
        final hitbox = ShapeParser.fromPoints(points);
        expect(hitbox, isA<PolygonHitbox>());
        expect(hitbox.position, Offset.zero);
      });

      test('should throw error for empty points', () {
        expect(() => ShapeParser.fromPoints([]), throwsArgumentError);
      });
    });

    group('fromPath', () {
      test('should create path hitbox', () {
        final path = Path()..addRect(const Rect.fromLTWH(0, 0, 10, 10));
        final hitbox = ShapeParser.fromPath(const Offset(5, 5), path);
        expect(hitbox, isA<PathHitbox>());
        expect(hitbox.position, const Offset(5, 5));
      });
    });

    group('fromArrow', () {
      test('should create arrow polygon hitbox', () {
        final hitbox = ShapeParser.fromArrow(
          position: const Offset(0, 0),
          length: 100,
          width: 10,
          headLength: 20,
          headWidth: 30,
          direction: 0,
        );
        expect(hitbox, isA<PolygonHitbox>());
        // ignore: unnecessary_cast
        expect((hitbox as PolygonHitbox).vertices.length, 5);
      });

      test('should create arrow with different direction', () {
        final hitbox = ShapeParser.fromArrow(
          position: const Offset(0, 0),
          length: 100,
          direction: 1.5708, // 90 degrees
        );
        expect(hitbox, isA<PolygonHitbox>());
      });
    });
  });
}
