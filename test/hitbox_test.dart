import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hitbox/flutter_hitbox.dart';

void main() {
  group('Hitbox base class', () {
    test('should have position property', () {
      final hitbox = CircleHitbox(const Offset(10, 20), 5);
      expect(hitbox.position, const Offset(10, 20));
    });
  });
}
